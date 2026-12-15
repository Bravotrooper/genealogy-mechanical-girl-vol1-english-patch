# ----------------------------------------------------
# module Battle
# 戦闘の処理を管理するモジュール
#-----------------------------------------------------

module BattleManager
  RELEASE_CNT_REVISE = [0, 0, 30, 60]
  RELEASE_RESULT_COUNT = 60
  COMMAND_ARY = ["right","up","down","left"]
  SET_TUTORIAL_COUNT = 60
  def self.setup(id = nil)
    $player.recovery_hp
    @turn = 0 # 経過ターン数
    @action_cnt = 0 # 消化したアクション数
    @enemy_id = id
    @scene = nil # SceneManagerとの連携、Scene_Baseの取得用
    @in_perform = false # 演出の開始
    @log_window = nil # ログウィンドウとの連携
    @message_window = nil # メッセージウィンドウとの連携
    $enemy = Enemy.new(id) # 敵オブジェクトの生成
    @position_index = 0 # 体位インデックス(データ採集...通常;0 拘束;1,武力行使...通常;0 性技;1 拘束;2)
    @break_wear = false # 衣服の状態(着衣;false 脱衣;true)
    @break_pant = false # パンツの状態(着衣;false 脱衣;true)
    @spriteset = nil # 戦闘画面へのアクセサ
    @system_sprite = {} # 戦闘システムに対応したスプライトセット
    @enemy_actions = Data_EnemyScene.scene($enemy.id)
    @system = Data_Enemy.system(id) # :mash,:hold,:cmd,:qte
    @battle_sys = @system
    @base_release_cnt = Data_Enemy.time(id) # :mash,:hold,:cmd,:qte
    @phase = :start # 進行管理用フェーズ
    # バトラーオブジェクトの生成
    @battler = {}
    @battler[:player] = Battler.new($player)
    @battler[:enemy]  = Battler.new($enemy)
    @habit_num = @battler[:player].states.count{|state| state.icon == 0 }
    @habit_num = [@habit_num,3].min
    @damage_val = 0 # 失敗時ダメージ
    @slip_val = 0 # 継続ダメージ
    @finish_flg = nil
    @win_or_lose = nil
    @finish_strike_cnt = 0
    @continuity = {}
    @action_order = []
    @target_index = 0
    @bool = true
    @release_counter = 0
    @release_command = []
    @release_num = 0
    @release_miss_count = 0
    @judge_message_flg = {:half => false, :twenty => false} #処理したダメージ判定メッセージ
    @on_simulation = false
    @break_wear_chgpos = true # 装甲破壊時の体位変更許可
    @flag_halfsp = false
    @flag_break_arm = false
    @insulted = false
    @ejection = false
    @giveup_flg = false
    @qte_q_printing = false
    @finish_force_flg = false # 確定敗北フラグ
    @set_tutorial_count = SET_TUTORIAL_COUNT
  end
  # 戦闘開始メッセージの設定
  def self.battle_start_message
    enemes = Data_EnemyMessage.start($enemy.id)
    @spriteset.enemy.expression = enemes[:face]
    @message_window.add_message(enemes[:message], $enemy.name)
    @message_window.active
    @phase = :habit
  end
  # 戦闘前敗け癖設定処理
  def self.set_habit
    if 0 < @habit_num
      VEffect.uprise_effect(:makeguse, Const::AppWidth / 2, Const::AppHeight / 2, 1, 0, 1)
      Audio.play_se(:add_habit, $game_directory + "/data/snd/se/add_habit.wav")
      @spriteset.shake(20, 0, 20, 0)
      @spriteset.uprize_haze
      case @habit_num
      when 1,2 ; @battler[:player].damage_hp(20, :normal)
      when 3 ; @battler[:player].damage_hp(40, :normal)
      end
      @message_window.add_message("The losing habit has set in,\nand his body has become sensitive...")
    end
    @phase = :init
  end
  # チュートリアルの設定
  def self.set_tutorial
    if @phase != :set_tutorial
      self.message_updating = false
      $system.already_system << @system
      $system.already_system.uniq!
      DataManager.save_system
      VEffect.load_b_picture($game_directory + "/data/img/battle/tuto" + self.force?.to_s + ".pis")
      VEffect.show_b_picture(30, 255)
      @phase = :set_tutorial
    elsif @set_tutorial_count > 0
      @set_tutorial_count -= 1
    else
      @phase = :tutorial
    end
  end
  # チュートリアル判定
  def self.on_tutorial
    return @phase == :tutorial
  end
  # チュートリアルの終了
  def self.off_tutorial
    VEffect.delete_b_picture
    self.message_updating = true
    @phase = :action
  end
  # シミュレーション判定
  def self.set_simulation
    @on_simulation = true
  end
  # シミュレーション中か？
  def self.on_simulation?
    return @on_simulation
  end
  # 武力行使判定
  def self.force?
    return @system
  end
  # モードの直接指定（回想用）
  def self.set_mode(sym)
    @system = sym
  end
  # モードへのアクセス（回想用）
  def self.get_mode
    return @system
  end
  # スプライトセットの設定
  def self.spriteset=(spriteset)
    @spriteset = spriteset
  end
  # スプライトセットへのアクセス
  def self.spriteset
    @spriteset
  end
  # 戦闘システムに関わるスプライトの設定
  def self.system_sprite(sys, spriteset)
    @system_sprite[sys] = spriteset
  end
  # 現在の体位インデックスを取得
  def self.position_index
    return @position_index
  end
  # 現在の体位データを取得
  def self.position
    return EnemyPos.enemy_pos(@enemy_id, @position_index)
  end
  # 現在の体位インデックスを変更
  def self.change_position(index = nil)
    # 立ち絵パターンの拡張用処理
    # @position_index = [[0, index].max, EnemyPos.max_position_size(@enemy_id)]
    # 状態から取得する2パターンのプログラミング
    case @position_index
    when 0
      @position_index = 1
    when 1
      @position_index = 0
    else
      @position_index = 0
    end
    # 中編以降における相手からの拘束を含めた体位の直接選択
    @position_index = index unless index.nil?
    # なんかどっかから拘束状態なのに変更かけてくるので陵辱モード中は強制でpositionを2に
    @position_index = 2 if @insulted
    @spriteset.enemy.position = @position_index
    @battler[:enemy].charge_cancel
    @action_order = [@action_order[@target_index]]
    @target_index = 0
    @phase = :judge
  end
  # 現在の衣服の状態を取得
  def self.break_wear?
    return @break_wear
  end
  # 衣服の状態を変更
  def self.break_wear
    @break_wear ? return : @break_wear = true
    # 本作における2パターンのメタプログラミング
    @spriteset.enemy.wear = 1
  end
  # 現在のパンツの状態を取得
  def self.break_pant?
    return @break_pant
  end
  # パンツの状態を変更
  def self.break_pant
    @break_pant ? return : @break_pant = true
    # 本作における2パターンのメタプログラミング
    @spriteset.enemy.pant = 1
  end
  # 強制敗北へのアクセス
  def self.finish_force_flg?
    @finish_force_flg
  end
  # あきらめるかの選択肢表示
  def self.giveup?
    @phase_stack = @phase
    @message_window.deactive
    @choices_window.clear_command_list
    @choices_window.add_command("No")
    @choices_window.add_command("Yes")
    @message_window.add_message("Give up?")
    @choices_window.visible = true
    @choices_window.active
    @phase = :giveup
  end
  # 更新
  def self.update
    self.observe_phase
    self.process_ejectioning if @ejection
  end
  # フェイズの監視
  def self.observe_phase
    case @phase
    when :start
      self.battle_start_message
    when :habit
      self.set_habit if !@log_window.busy? && !@message_window.busy?
    when :set_tutorial
      self.set_tutorial
    when :tutorial
      self.tutorial_start
    when :init
      self.input_start if !@log_window.busy? && !@message_window.busy?
    when :action
      self.action_start if !@log_window.busy? && !@message_window.busy?
    when :result
      if !@log_window.busy? && !@message_window.busy?
        unless @action_order[@target_index][1].continuity_count_down < 0
          self.action_result
        else
          @action_order[@target_index][1].delete_result
          self.judge_win_lose
        end
      end
    when :judge
      self.judge if !@log_window.busy? && !@message_window.busy?
    when :judge_message
      self.judge_message if !@log_window.busy? && !@message_window.busy?
    when :action_end
      if !@log_window.busy? && !@message_window.busy?
        self.start_release_command
      elsif @qte_q_printing
        self.start_release_command
      end
    when :turn_end
      self.turn_end if !@log_window.busy? && !@message_window.busy?
    when :ejection
      self.process_ejection
    when :defeat
      self.process_defeat if !@log_window.busy? && !@message_window.busy?
    when :victory
      self.process_victory if !@log_window.busy? && !@message_window.busy?
    when :end
      self.battle_end if !@log_window.busy? && !@message_window.busy? && !@scene.end_effect_flg
    when :release
      self.release_rest
    when :release_result
      self.release_result
    when :giveup
      self.giveup if !@log_window.busy? && !@message_window.busy?
    when :recollect
      self.goto_recollect
    end
  end
  # バトラーの取得(key = :player/:enemy)
  def self.battler
    return @battler
  end
  # HLA値の一致度を取得
  def self.hla_resemblance
    dec_p = @battler[:player].subject.hla_gradec
    dec_e = @battler[:enemy].subject.hla_gradec
    return ((dec_p - dec_e) / Math::PI).abs
  end
  # シーンの変更
  def self.scene=(scene)
    @scene = scene
  end
  # 敵IDの取得
  def self.enemy_id
    return @enemy_id
  end
  # ターン数の取得
  def self.turn
    return @turn
  end
  # フェイズの取得
  def self.phase
    return @phase
  end
  # 勝敗フラグの取得(イベント条件分岐用)
  def self.win_or_lose?
    return @win_or_lose
  end
  # 勝敗フラグのリセット(イベント条件分岐判定が終わったらnilに)
  def self.reset_win_or_lose
    @win_or_lose = nil
  end
  # ログウィンドウの設定
  def self.log_window=(window)
    @log_window = window
  end
  # ログウィンドウへのアクセス
  def self.log_window
    return @log_window
  end
  # メッセージウィンドウの設定
  def self.message_window=(window)
    @message_window = window
  end
  # メッセージウィンドウへのアクセス
  def self.message_window
    return @message_window
  end
  # メッセージウィンドウの更新状況の変更
  def self.message_updating=(bool)
    @scene.message_updating = (bool)
  end
  # メッセージウィンドウの設定
  def self.choices_window=(window)
    @choices_window = window
  end
  # 入力の開始
  def self.tutorial_start
    if Key.push?(:ok)
      Audio.play_ok
      VEffect.hide_b_picture(30)
    end
    self.off_tutorial if !VEffect.b_picture_infade? && !VEffect.b_picture_display?
  end
  # 入力の開始
  def self.input_start
    @phase = :input
    @message_window.active
    self.turn_start
  end
  # ターンの開始処理
  def self.turn_start
    @phase = :turn_start
    self.action_start
  end
  # 拘束解除処理
  def self.release_rest
    @system_sprite[@battle_sys].update
    return unless VEffect.reseted_fade?
    @system_sprite[@battle_sys].action_update
    if !@message_window.busy? #表示したら抑制
      if @battle_sys != :qte
        enemes = Data_EnemyMessage.attack($enemy.id)
        @spriteset.enemy.expression = enemes[:face]
        @message_window.add_message(enemes[:message], $enemy.name)
      end
    end
    if @release_counter <= 0 || @battler[:player].subject.hp <= 0
      @choices_window.visible = false
      @choices_window.deactive
      Audio.play_miss_release
      @system_sprite[@battle_sys].success(false)
      @success_image_count = RELEASE_RESULT_COUNT
      @phase = :release_result
    else
      case @battle_sys
      when :mash
        self.release_rest_mash
      when :hold
        self.release_rest_hold
      when :cmd
        self.release_rest_cmd
      when :qte
        self.release_rest_qte if @choices_window.visible?
      end
    end
  end
  # 拘束解除処理連打
  def self.release_rest_mash
    @system_sprite[@battle_sys].command_lightdown
    @release_counter -= 1
    @message_window.deactive
    if Key.push?(:up) || Key.push?(:down) || Key.push?(:right) || Key.push?(:left)
      @system_sprite[@battle_sys].command_input
      Audio.play_release
      @spriteset.shake(20, 0, 2, 0)
      @release_num += 1
      if @release_num >= self.make_mash_num
        Audio.play_success_release
        @system_sprite[@battle_sys].success(true)
        @success_image_count = RELEASE_RESULT_COUNT
        @phase = :release_result
      end
    end
    @battler[:player].damage_hp(@slip_val, :slip) # スリップダメージ
  end
  # 拘束解除処理連打回数を設定
  def self.make_mash_num
    case $system.game_level
    when 0 ; return 20
    when 1 ; return 12
    when 2 ; return 5
    end
  end
  # 拘束解除処理照準
  def self.release_rest_hold
    @release_counter -= 1
    if Key.push?(:ok)
      if @system_sprite[@battle_sys].target_within?
        Audio.play_success_release
        @system_sprite[@battle_sys].success(true)
        @success_image_count = RELEASE_RESULT_COUNT
        @phase = :release_result
      else
        @release_counter = 0
      end
    else
      @system_sprite[@battle_sys].moving_pointer
      @battler[:player].damage_hp(@slip_val, :slip) # スリップダメージ
    end
  end
  # 拘束解除処理コマンド
  def self.release_rest_cmd
    @release_counter -= 1
    @message_window.deactive
    if Key.push?(@release_command[@release_num].to_sym)
      if @release_num >= @release_command.size - 1
        Audio.play_success_release
        @system_sprite[@battle_sys].success(true)
        @success_image_count = RELEASE_RESULT_COUNT
        @phase = :release_result
      else
        Audio.play_release
        @release_num += 1
        @system_sprite[@battle_sys].input_command_update(@release_num)
      end
    else
      COMMAND_ARY.each{|co| @release_counter = 0 if Key.push?(co.to_sym)}
    end
    @battler[:player].damage_hp(@slip_val, :slip) # スリップダメージ
  end
  # 拘束解除処理QTE
  def self.release_rest_qte
    @release_counter -= 1
    if @choices_window.select_qte_cmd > 0
      @choices_window.visible = false
      if @answer_num == @choices_window.select_qte_cmd
        Audio.play_success_release
        @system_sprite[@battle_sys].success(true)
        @success_image_count = RELEASE_RESULT_COUNT
        @phase = :release_result
      else
        @release_counter = 0
      end
    else
      @choices_window.active
      @battler[:player].damage_hp(@slip_val, :slip) # スリップダメージ
    end
  end
  # 拘束解除コマンド入力時間の残り時間を取得
  def self.release_counter
    return @release_counter
  end
  # 拘束解除コマンドの入力回数を取得
  def self.release_number
    return @release_num
  end
  # 拘束解除コマンド入力結果
  def self.release_result
    @message_window.clear_message
    @system_sprite[@battle_sys].update
    @choices_window.set_select_qte_cmd if @battle_sys == :qte
    if @success_image_count <= 0
      #コマンド入力成否演出終了処理
      if @system_sprite[@battle_sys].success?
        # リリースコマンド入力成功
        @system_sprite[@battle_sys].co_clear
        @release_num = 0
        @release_counter = 0
        @release_command = []
        @release_miss_count = 0
        @success_image_count = RELEASE_RESULT_COUNT
        @phase = :turn_end
      else
        # リリースコマンド入力失敗
        @system_sprite[@battle_sys].co_clear
        @release_num = 0
        @release_command = []
        @release_miss_count += 1
        @battler[:player].make_action_restrict
        @message_window.active
        @phase = :judge
      end
    else
      #コマンド入力成否演出処理
      @success_image_count -= 1
      if @success_image_count >= 55
        # フェードスライドイン
        @system_sprite[@battle_sys].result_sprite_x = ((Const::AppWidth / 2 - @system_sprite[@battle_sys].success_width / 2) + RELEASE_RESULT_COUNT) / 5
        @system_sprite[@battle_sys].result_sprite_alpha = 255 / 5
      elsif 55 > @success_image_count && @success_image_count > 5
        # 中間
        @system_sprite[@battle_sys].result_sprite_x = 1
        if @system_sprite[@battle_sys].success?
          #成功時、点滅
          @system_sprite[@battle_sys].result_sprite_alpha = (@success_image_count % 10) < 5 ? -255 : 255
        else
          #失敗時、フェードアウト
          @system_sprite[@battle_sys].result_sprite_alpha = -255 / 50
        end
      elsif @success_image_count <= 5
        if @system_sprite[@battle_sys].success?
          #成功時、フェードスライドアウト
          @system_sprite[@battle_sys].result_sprite_x = ((Const::AppWidth / 2 - @system_sprite[@battle_sys].success_width / 2) + RELEASE_RESULT_COUNT) / 5
          @system_sprite[@battle_sys].result_sprite_alpha = -255 / 5
        else
          #失敗時、即時終了
          @success_image_count = 0
        end
      end
      @system_sprite[@battle_sys].result_update
    end
  end
  # コマンド入力開始
  def self.start_release_command
    case @battle_sys
    when :mash
      @system_sprite[@battle_sys].start_fade
      @phase = :release
      self.make_count_time
    when :hold
      @system_sprite[@battle_sys].start_fade
      @phase = :release
      @system_sprite[@battle_sys].target_setup
      self.make_count_time
    when :cmd
      @system_sprite[@battle_sys].start_fade
      @phase = :release
      6.times{@release_command << COMMAND_ARY[rand(4)]}
      @system_sprite[@battle_sys].create_command(@release_command)
      self.make_count_time
    when :qte
      if @message_window.message_size_full == 0
        self.make_count_time
        # 選択肢メッセージ配列の先頭を表示
        @message_window.add_message(@qte_message[0],@qte_message_name)
        @choices_window.clear_command_list
        # 正答番号配列の先頭を設定
        @answer_num = @answer_nums[0]
        @choices_window.answer_num = @answer_num
        @qte_choices[0].each{|choice|
          @choices_window.add_command(choice)
        }
        #----- 選択肢の循環処理 -----#
        # メッセージ
        done = @qte_message[0]
        @qte_message[0] = @qte_message[-1]
        @qte_message[-1] = done
        # 選択肢
        done = @qte_choices[0]
        @qte_choices[0] = @qte_choices[-1]
        @qte_choices[-1] = done
        # 正答番号
        done = @answer_nums[0]
        @answer_nums[0] = @answer_nums[-1]
        @answer_nums[-1] = done
        @qte_q_printing = true
        #--------------------------#
      elsif @message_window.finish_draw_contents?
        @qte_q_printing = false
        @message_window.deactive
        @choices_window.visible = true
        @system_sprite[@battle_sys].start_fade
        @phase = :release
      end
    end
  end
  # コマンド入力の制限時間をセット
  def self.make_count_time
    @release_counter = self.make_count_time_calc
  end
  # コマンド入力の制限時間を計算
  def self.make_count_time_calc
    return @base_release_cnt - RELEASE_CNT_REVISE[@habit_num]
  end
  # 行動の開始処理
  def self.action_start
    @phase = :action
    # エフェクト配列を回してエフェクト実行-----------------------------#
    if @enemy_actions[@action_cnt].has_key?(:command)
      @enemy_actions[@action_cnt][:command].each{|command|
        case command
        when :tutorial ; self.set_tutorial unless $system.already_system.include?(@system) # チュートリアル画像表示
        when :position1 ; @spriteset.enemy.position = 0    # パターン1
        when :position2 ; @spriteset.enemy.position = 1    # パターン2
        when :fps_stand ; @spriteset.enemy.fps = 5         # 標準FPS
        when :fps_high  ; @spriteset.enemy.fps = 3         # 倍速FPS
        when :normal
          @spriteset.enemy.stand              # 待機
          @ejection = false
        when :attack
          @spriteset.enemy.attack = 1         # 攻撃
          @ejection = false
        when :ejaculation
          @spriteset.enemy.attack = 2    # 射精
          @ejection = true
        when :expression1; @spriteset.enemy.expression = 0 # 表情1
        when :expression2; @spriteset.enemy.expression = 1 # 表情2
        when :expression3; @spriteset.enemy.expression = 2 # 表情3
        when :expression4; @spriteset.enemy.expression = 3 # 表情4
        when :put_wear; @spriteset.enemy.wear = 0          # 着衣
        when :break_wear; @spriteset.enemy.wear = 1        # 脱衣
        when :put_pants; @spriteset.enemy.pant = 0         # パンツアリ
        when :break_pants; @spriteset.enemy.pant = 1       # パンツナシ
        when :no_sperm; @spriteset.enemy.sperm = 0         # ぶっかけなし
        when :on_sperm; @spriteset.enemy.sperm = 1         # ぶっかけ
        when :fade_out; VEffect.fadeout(:black,30)         # フェードアウト
        when :fade_in; VEffect.fadein(30)                  # フェードイン
        when :white; VEffect.fadeout(:white,0)            # 白塗りつぶし（明転用）
        when :fadeout_bgm; Audio.fadeout_bgm(:enemy, 60)   # bgm停止
        when :flash; VEffect.flash(25, 20)                 # フラッシュ
        when :shake; @spriteset.shake(20, 0, 20, 0)        # シェイク
        when :uprize_haze
          Audio.play_se(:event,$game_directory + '/data/snd/se/heartbeat.wav',nil)
          @spriteset.uprize_haze          # ダメージ演出
        end
      }
    end
    # サウンド-------------------------------------------------------#
    if @enemy_actions[@action_cnt].has_key?(:sound)
      se = @enemy_actions[@action_cnt][:sound]
      if se[0] == "stop"
        Audio.stop_se
      else
        loop = se[0].start_with?("l_")
        se[0].slice!("l_") if loop
        Audio.play_se(:event,
                      $game_directory + '/data/snd/se/' + se[0] + ".wav",
                      se[1].nil? ? 100 : se[1].to_i,
                      loop
                    )
      end
    end
    # メッセージ-------------------------------------------------------#
    if @enemy_actions[@action_cnt].has_key?(:message)
      #faceが存在すれば設定
      face = nil
      if !@enemy_actions[@action_cnt][:face].nil?
        Dir.glob($game_directory + '/data/img/faces/**/*').each{|file|
          face = file if file.include?(@enemy_actions[@action_cnt][:face] + '.pis')
        }
      end
      # メッセージ追加
      @message_window.add_message(@enemy_actions[@action_cnt][:message], @enemy_actions[@action_cnt][:name], face, :bottom)
    end
    # 攻撃開始-------------------------------------------------------#
    if @enemy_actions[@action_cnt].has_key?(:attack)
      @battle_sys = @enemy_actions[@action_cnt][:attack][0].to_sym
      # 通常ダメージ
      @damage_val = @enemy_actions[@action_cnt][:attack][1].to_f
      # スリップダメージ
      @slip_val = @enemy_actions[@action_cnt][:attack][2].to_f
      # QTEの場合は選択肢関連の設定###################################
      if @battle_sys == :qte
        # 選択肢表示時のメッセージを再設定する用で変数に格納
        @qte_message = []
        @enemy_actions[@action_cnt][:attack][4].split("\x1e").each{|action|
          if action.include?("\\n")
            @qte_message << action.gsub("\\n", "\n")
          else
            @qte_message << action
          end
        }
        @qte_message_name = @enemy_actions[@action_cnt][:attack][3]
        # 選択肢表示時の選択肢群を格納
        @qte_choices = [[],[]]
        @answer_nums = []
        @enemy_actions[@action_cnt][:attack].each_with_index{|action,i|
          if i < 5
            next
          elsif i < 8
            @qte_choices[0] << action
          else
            @qte_choices[1] << action
          end
        }
        @qte_choices.each_with_index{|choices,idx|
          # 難易度NORMAL未満で難易度除外対象を除外,NORMALなら検出記号を除去
          if $system.game_level != 0
            choices.delete_if{|m| m.start_with?("R_")}
          else
            choices.each{|m| m.slice!("R_") if m.start_with?("R_")}
          end
          # 正解の選択肢番号を抽出し、検出記号を除去
          choices.each_with_index{|m,i|
            if m.start_with?("A_")
              @answer_nums[idx] = i + 1
              m.slice!("A_")
            end
          }
        }
        ###############################################################
      end
      @phase = :action_end
    end
    # ターン更新-------------------------------------------------------#
    if @enemy_actions[@action_cnt].has_key?(:turn)
      @turn += 1
      @scene.update_turn
    end
    # トドメの一撃-----------------------------------------------------#
    if @enemy_actions[@action_cnt].has_key?(:finish)
      case @enemy_actions[@action_cnt][:finish]
      when :damege
        Audio.play_damage
        @spriteset.shake(20, 0, 20, 0)
        if @finish_force_flg
          @battler[:player].damage_hp($player.mhp, :normal)
        else
          @battler[:player].damage_hp(@damage_val, :normal)
        end
        @spriteset.uprize_haze
      when :strike
        self.process_ejection
      when :end
        @ejection = false
        VEffect.change_hoe(:white,255,0)
        VEffect.change_hoe(:white, 0, 60)
      when :force #強制敗北
        @finish_flg = true
        @finish_force_flg = true
      end
    end
    # ---------------------------------------------------------------#
    @action_cnt += 1
    #アクションを最後まで処理したとき
    if @action_cnt >= @enemy_actions.size
      if @finish_flg
        # finish_flgがtrue(トドメを食らっていた)なら敗北
        @phase = :defeat
      else
        @finish_flg = false
        # finish_flgがfalse(トドメを食らっていない)なら勝利
        @phase = :victory
      end
    end
  end
  # 行動結果の処理
  def self.action_result
    @action_order[@target_index][1].apply_result unless @action_order[@target_index][1].restrict?
    @battler.each{|k, v| v.refresh_stats}
  end
  # 行動結果のクリア
  def self.action_clear_for_chgpos
    @phase = :judge
    @action_order = []
  end
  # ダメージ判定処理
  def self.judge
    if (@battler[:player].subject.hp - @damage_val) <= 0
      # 敗北確定、トドメ演出開始
      @enemy_actions.slice!(@action_cnt..-1)
      @enemy_actions = @enemy_actions + Data_EnemyScene.finish($enemy.id)
      @finish_flg = true
      @phase = :action
    else
      # 通常ダメージ
      Audio.play_damage
      @spriteset.shake(20, 0, 20, 0)
      @battler[:player].damage_hp(@damage_val, :normal)
      @spriteset.uprize_haze
      enemes = Data_EnemyMessage.miss($enemy.id)
      @spriteset.enemy.expression = enemes[:face]
      @message_window.add_message(enemes[:message], $enemy.name)
      @spriteset.enemy.attack = 1 if @battle_sys == :qte # 選択肢戦闘の攻撃モーションへ移行
      @phase = :judge_message
    end
  end
  # ダメージ判定メッセージ処理
  def self.judge_message
    # ダメージ総量によるセリフ
    if !@judge_message_flg[:half] && @battler[:player].subject.hp / @battler[:player].subject.mhp.to_f <= 0.5 && @battler[:player].subject.hp / @battler[:player].subject.mhp.to_f > 0.2
      # ORGが50%を切る
      @judge_message_flg[:half] = true
      enemes = Data_EnemyMessage.half($enemy.id)
      @spriteset.enemy.expression = enemes[:face]
      @message_window.add_message(enemes[:message], $enemy.name)
    elsif !@judge_message_flg[:twenty] && @battler[:player].subject.hp / @battler[:player].subject.mhp.to_f <= 0.2
      # ORGが20%を切る
      @judge_message_flg[:twenty] = true
      enemes = Data_EnemyMessage.twenty($enemy.id)
      @spriteset.enemy.expression = enemes[:face]
      @message_window.add_message(enemes[:message], $enemy.name)
    end
    @phase = :action_end
  end
  # 勝敗判定処理
  def self.judge_win_lose
    @phase = :judge
  end
  # 行動の終了
  def self.action_end
    @spriteset.enemy.attack_expression = 0 unless @insulted
    @action_order[@target_index][1].process_action_end unless @action_order[@target_index].nil?
    @target_index += 1
    @phase = :action_end
  end
  # ターンの終了処理
  def self.turn_end
    @phase = :init
  end
  # 射精の処理
  def self.process_ejection
    @phase = :ejection
    case @finish_strike_cnt
    when 0
      @spriteset.hidden_console = true
      VEffect.change_hoe(:white, 76, 0)
      @spriteset.enemy.finish_strike
      @ejection = true
      @finish_strike_cnt += 1
    when 1
      VEffect.change_hoe(:white, 0, 200)
      @finish_strike_cnt += 1
    when 2
      # 顔が１ループ（=アニメが２ループ）したらカウントアップ
      @finish_strike_cnt += 1 if (@spriteset.enemy.face_index >= @spriteset.enemy.seq_num * 2 - 1) || !$system.animation
    when 3
      @spriteset.enemy.sperm = 1
      @spriteset.enemy.fps = 5
      @spriteset.hidden_console = false
      @phase = :action
    end
  end
  # 射精中処理
  def self.process_ejectioning
    Audio.play_sperm if @spriteset.enemy.image_index == 2
  end
  # あきらめる処理
  def self.giveup
    case @choices_window.select_qte_cmd
    when 1
      @choices_window.visible = false
      @choices_window.clear_command_list
      @message_window.active
      @phase = @phase_stack
    when 2
      if @giveup_flg
        @choices_window.clear_command_list
        Audio.play_damage
        @spriteset.shake(20, 0, 20, 0)
        @battler[:player].damage_hp(100, :normal)
        @spriteset.uprize_haze
        @finish_flg = true
        @phase = :defeat
      else
        @choices_window.visible = false
        @message_window.active
        @giveup_flg = true
        enemes = Data_EnemyMessage.giveup($enemy.id)
        @spriteset.enemy.expression = enemes[:face]
        @message_window.add_message(enemes[:message], $enemy.name)
      end
    end
  end
  # 全滅の処理
  def self.process_defeat
    @ejection = false
    @win_or_lose = false
    @scene.lose_effect_trg
    $player.defeat_count += 1
    @phase = :end
  end
  # 勝利の処理
  def self.process_victory
    @win_or_lose = true
    @scene.win_effect_trg
    $player.victory_count += 1
    @phase = :end
  end
  # 戦闘の終了処理
  def self.battle_end
    Audio.delete_bgm(:enemy)
    # トドメ判定;finish_flgで勝敗判定
    if @finish_flg == false
      @phase = nil
      # 勝利
      if self.on_simulation?
        Audio.play_bgm_list(:title)
        $player.remove_all_state
      end
      @phase = nil
      SceneManager.return
      self.dispose
    else
      # 敗北
      @battler[:player].add_state(0) unless self.on_simulation?
      if $system.lose_scene == 1
        @phase = :recollect
        # 敗北シーンへ移行
        SceneManager.goto(Scene_Recollect, :black, @spriteset.enemy)
        self.dispose
      elsif $system.lose_scene == 2 || @finish_force_flg == true
        @phase = nil
        # 敗北シーンを再生せず終了
        self.scene_return
      elsif $system.lose_scene == 3
        # 敗北シーンを再生するかの選択肢表示
        @log_window.y = Const::AppHeight / 2 - 100
        @log_window.display_recollect
        @choices_window.z = 1100 # 無理やりsystemscreenより上に表示（ここだけでいいので）
        @choices_window.clear_command_list
        @choices_window.add_command("View")
        @choices_window.add_command("Don't View")
        @choices_window.visible = true
        @message_window.deactive
        @log_window.deactive
        @choices_window.active
        @phase = :recollect
      end
    end
  end
  # 戦闘の終了処理
  def self.goto_recollect
    if @choices_window.select_qte_cmd == 1
      # 敗北シーンへ移行
      SceneManager.goto(Scene_Recollect, :black, @spriteset.enemy)
      self.dispose
    elsif @choices_window.select_qte_cmd == 2
      # 敗北シーンを再生せず終了
      self.scene_return
    end
  end
  # 敗北シーンを再生せず終了
  def self.scene_return
    @phase = nil
    SceneManager.return
    Audio.play_bgm_list(:title) if self.on_simulation?
    self.dispose
  end
  # 開放処理
  def self.dispose
    @system_sprite.each{|k, spr| spr.dispose}
    @spriteset = nil
    @message_window = nil
    @choices_window = nil
    @log_window = nil
    @system_sprite = nil
    @battler = nil
    @system = nil
    @scene = nil
    @enemy_actions = nil
  end
  # 戦闘中か？
  def self.in_battle?
    return !@phase.nil?
  end
  # 現在のスプライトを取得
  def self.get_spriteset
    @spriteset
  end
end
