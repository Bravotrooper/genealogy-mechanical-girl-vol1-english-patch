#-----------------------------------------------------
# Scene_Recollect
# 敗北回想のシーンクラス
#-----------------------------------------------------
class Scene_Recollect < Scene_Base
  # 初期化
  # ==================================================
  # SceneManagerから初期化された場合、引数は必ずArrayになる
  # ==================================================
  # イベントや回想部屋からcallされた場合は
  # [enemy_id(Integer), position_index(Integer)]
  # の形で渡される
  # ==================================================
  def initialize(array)
    @spriteset = nil
    @on_room = BattleManager.on_simulation?
    @finish_proc_cnt = 181
    @finish_proc_start = false
    @display_console = true
    # データの整合性確認
    # Spriteset_Enemyが渡された場合(配列の全要素を確認)
    array.each{|data|
      if data.instance_of?(Spriteset_Enemy)
        @spriteset = data
        @spriteset.position = 0
        @spriteset.expression = 0
        @spriteset.attack = 0
        @spriteset.wear = 0
        @spriteset.pant = 0
        @spriteset.sperm = 0
        @spriteset.fps = 5
      end
    }
    # Spriteset_Enemyが渡されなかった場合
    if @spriteset.nil?
      id = array[0]
      array.shift
      @spriteset = Spriteset_Enemy.new(id, array)
    end
    super
    @reco_data = Data_EnemyRecollect.data(@spriteset.enemy_id)
    @reco_size = @reco_data.size
    @index = 0
  end
  # 全てのウィンドウを作成
  def create_all_windows
    super
    create_message_window   # メッセージ
    create_messagelog
  end
  # メッセージウィンドウの作成
  def create_message_window
    @action_mes_setup = true
    @mes_setup_sw = true
    @mes_setup_cnt = 0
    @mes_setup_phase = 0
    @message_window = Window_Message.new
    @message_window.y = @message_window.bg_y + @message_window.bg_height
    @message_window.name_x = -@message_window.name_width
    # メッセージコマンド-------------------#
    @sprite_skipkey = Sprite_MessageMode.new(Const::AppWidth-113*Const::Scale, Const::AppHeight-112*Const::Scale, 'skip') #スキップキー
    @sprite_autokey = Sprite_MessageMode.new(@sprite_skipkey.x + @sprite_skipkey.scale_w, @sprite_skipkey.y, 'auto') #オートキー
    @sprite_autokey.active if $system.auto_message
  end
  # 会話ログウィンドウ
  def create_messagelog
    @sprite_log = Sprite_MessageLog.new
  end
  # 終了処理
  def finish_proc
    @message_window.deactive
    mes_close_trg
    Key.freeze
    @finish_proc_start = true
    Audio.stop_se
    Audio.stop_me
    Audio.fadeout_bgm(:recollect, 180)
    VEffect.fadeout(:black,180)
  end
  # 前のsceneに戻る
  def return_scene
    VEffect.clear_effect
    Audio.delete_bgm(:recollect)
    Audio.play_bgm_list(@on_room ? :title : :map)
    Key.unfreeze
    VEffect.extra_recollect_flg_off
    SceneManager.return
  end
  # メッセージ表示
  def message_display
    @message_window.interpreter = self
    load_data
  end
  # 敗北回想読み込み
  def load_data
    if @reco_size > @index
      @message_window.active
      effect(@reco_data[@index][:command]) rescue nil
      sound(@reco_data[@index][:sound]) rescue nil
      @message_window.add_message(@reco_data[@index][:message],@reco_data[@index][:name], image_path, :bottom) rescue nil
      @index += 1
    else
      finish_proc
    end
  end
  # 顔グラフィックのアドレス
  def image_path
    Dir.glob($game_directory + '/data/img/faces/**/*').each{|file|
      return file if file.include?(@reco_data[@index][:face] + '.pis')
    } rescue nil
  end
  # アニメーション・画面効果
  def effect(command_arr)
    command_arr.each{|command|
      case command
      when :position1 ; @spriteset.position = 0          # パターン1
      when :position2 ; @spriteset.position = 1          # パターン2
      when :fps_stand ; @spriteset.fps = 5               # 標準FPS
      when :fps_high  ; @spriteset.fps = 3               # 倍速FPS
      when :fps_low   ; @spriteset.fps = 8               # 低速FPS
      when :normal ; @spriteset.stand                    # 待機
      when :attack ; @spriteset.attack = 1               # 攻撃
      when :ejaculation ; @spriteset.attack = 2          # 射精
      when :expression1; @spriteset.expression = 0       # 表情1
      when :expression2; @spriteset.expression = 1       # 表情2
      when :expression3; @spriteset.expression = 2       # 表情3
      when :expression4; @spriteset.expression = 3       # 表情4
      when :put_wear; @spriteset.wear = 0                # 着衣
      when :break_wear; @spriteset.wear = 1              # 脱衣
      when :put_pants; @spriteset.pant = 0               # パンツアリ
      when :break_pants; @spriteset.pant = 1             # パンツナシ
      when :no_sperm; @spriteset.sperm = 0               # ぶっかけなし
      when :on_sperm; @spriteset.sperm = 1               # ぶっかけ
      when :fade_out; VEffect.fadeout(:black,60)         # フェードアウト
      when :fade_in; VEffect.fadein(60)                  # フェードイン
      when :white; VEffect.fadeout(:white,0)             # 白塗りつぶし（明転用）
      when :fadeout_bgm; Audio.fadeout_bgm(:recollect, 60)   # bgm停止
      when :flash; VEffect.flash(25, 20)                 # フラッシュ
      when :haze; VEffect.uprise_effect(:haze, Const::AppWidth / 2, Const::AppHeight / 2, 1, 0, -1)                  # モヤ
      when :effect_stop; VEffect.clear_effect                   # エフェクト停止
      end
    }
  end
  # SEの再生
  def sound(se)
    return if se[0].nil?
    if se[0] == "stop"
      Audio.stop_se
      Audio.stop_me
      return
    end
    loop = se[0].start_with?("l_")
    if loop
      se[0].slice!("l_")
      Audio.play_me(:me, $game_directory + '/data/snd/se/' + se[0] + ".wav")
    else
      Audio.play_se(:event,
                    $game_directory + '/data/snd/se/' + se[0] + ".wav",
                    se[1].nil? ? 100 : se[1].to_i
                  )
    end
  end
  # ウェイト中か？
  def wait?
    super || @spriteset.initializing?
  end
  # ウィンドウの更新
  def update_all_windows
    @mes_setup_sw ? mes_open : mes_close if action_mes_setup?
    super
    if @display_console
      @sprite_skipkey.update
      @sprite_autokey.update
      @message_window.update
      @sprite_log.update
    end
    if wait?
      @wait_duration -= 1
    else
      if @finish_proc_start
        if @finish_proc_cnt <= 0
          return_scene
        else
          @finish_proc_cnt -= 1
        end
      end
    end
  end
  # 基本更新
  def update_basic
    super
    if !VEffect.draw_loading? && !Audio.bgm_list_has_key?(:recollect)
      VEffect.extra_recollect_start
      Audio.play_recollect(@spriteset.enemy_id)
    end
    update_input
    @spriteset.update
  end
  # オプション入力処理
  def update_input
    @display_console ^= true if Key.push?(:ui)
    # オートモード
    if Key.push?(:auto)
      $system.auto_message ^= true
      if $system.auto_message
        Audio.play_ok
        @sprite_autokey.active
      else
        Audio.play_cancel
        @sprite_autokey.deactive
      end
    end
    # スキップモード（動作はWindow_Messageで行う）
    if Key.down?(:skip)
      @sprite_skipkey.active unless @sprite_skipkey.active?
    else
      @sprite_skipkey.deactive if @sprite_skipkey.active?
    end
    # 会話ログ
    if Key.push?(:log)
      if @sprite_log.active?
        Audio.play_cancel
        @sprite_log.deactive
        $log_window_flg = false
      else
        Audio.play_ok
        @sprite_log.activate
        $log_window_flg = true
      end
    end
  end
  # UIの閉じる処理開始
  def mes_close_trg
    @mes_setup_sw = false
    @action_mes_setup = true
  end
  # メッセージウィンドウの展開処理
  def mes_open
    @mes_setup_cnt += Const::UISetupSpeed
    case @mes_setup_phase
    when 0
      ### message ###
      move_val = @message_window.y - @mes_setup_cnt
      if move_val.to_i <= (Const::AppHeight - @message_window.bg_height)
        @mes_setup_cnt = 1
        @mes_setup_phase += 1
        @message_window.y = Const::AppHeight - @message_window.bg_height
      else
        @message_window.y = move_val
      end
    when 1
      ### name ###
      move_val = @message_window.name_x + @mes_setup_cnt
      if move_val.to_i >= 0
        @mes_setup_cnt = 1
        @mes_setup_phase += 1
        @message_window.name_x = 0
      else
        @message_window.name_x = move_val
      end
    when 2
      ### message line ###
      move_val = @message_window.mes_line.x + @mes_setup_cnt
      if move_val.to_i >= 0
        @mes_setup_cnt = 1
        @mes_setup_phase += 1
        @message_window.mes_line.x = 0
        if @select_window
          @select_window.visible = true
          @select_window.active
        end
        @action_mes_setup = false
        message_display
      else
        @message_window.mes_line.x = move_val
      end
    end
  end
  # メッセージウィンドウの閉じる処理
  def mes_close
    @mes_setup_cnt += Const::UISetupSpeed
    case @mes_setup_phase
    when 3
      ### command ###
      move_val = @sprite_skipkey.alpha - @mes_setup_cnt
      if  move_val.to_i <= 0
        @mes_setup_cnt = 1
        @mes_setup_phase -= 1
        @sprite_skipkey.alpha = 0
        @sprite_autokey.alpha = 0
      else
        @sprite_skipkey.alpha = move_val
        @sprite_autokey.alpha = move_val
      end
    when 2
      ### message line ###
      move_val = @message_window.mes_line.x - @mes_setup_cnt
      if move_val.to_i <= -Const::AppWidth
        @mes_setup_cnt = 1
        @mes_setup_phase -= 1
        @message_window.mes_line.x = -Const::AppWidth
      else
        @message_window.mes_line.x = move_val
      end
    when 1
      ### name ###
      move_val = @message_window.name_x - @mes_setup_cnt
      if move_val.to_i <= -@message_window.name_width
        @mes_setup_cnt = 1
        @mes_setup_phase -= 1
        @message_window.name_x = -@message_window.name_width
      else
        @message_window.name_x = move_val
      end
    when 0
      ### message ###
      move_val = @message_window.y + @mes_setup_cnt
      if move_val.to_i >= Const::AppHeight
        @mes_setup_cnt = 1
        @mes_setup_phase -= 1
        @message_window.y = Const::AppHeight
        @action_mes_setup = false
      else
        @message_window.y = move_val
      end
    end
  end
  # メッセージウィンドウの開閉処理中か？
  def action_mes_setup?
    return @action_mes_setup
  end
  # 解放処理
  def dispose
    super
    if VEffect.in_extra_event?
      VEffect.extra_event_end
    else
      @spriteset.dispose
    end
    @message_window.dispose
    @sprite_skipkey.dispose
    @sprite_autokey.dispose
    @sprite_log.dispose
    # @sprite_command.dispose
    @message_window = nil
    @sprite_skipkey = nil
    @sprite_autokey = nil
    @sprite_log = nil
    # @sprite_command = nil
    @spriteset = nil
    @reco_data = nil
    @index = nil
    @finish_proc_start = false
  end
end
