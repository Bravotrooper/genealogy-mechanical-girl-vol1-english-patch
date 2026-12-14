#-----------------------------------------------------
# Scene_Battle
# バトルのシーンクラス
#-----------------------------------------------------
class Scene_Battle < Scene_Base
  attr_reader :end_effect_flg
  HeartBeatMargin = 30
  # 初期化
  def initialize(*ext)
    super
    BattleManager.scene = self
    if ext.flatten!.empty?
      @spriteset = Spriteset_Battle.new([BattleManager.enemy_id])
    else
      @spriteset = Spriteset_Battle.new(ext)
    end
    BattleManager.spriteset = @spriteset
    case BattleManager.force?
    when :mash
      BattleManager.system_sprite(:mash, Spriteset_mash.new)
    when :hold
      BattleManager.system_sprite(:hold, Spriteset_Target.new)
    when :cmd
      BattleManager.system_sprite(:cmd, Spriteset_ReleaseCommand.new)
    when :qte
      BattleManager.system_sprite(:qte, Spriteset_QTE.new)
    when :last
      BattleManager.system_sprite(:mash, Spriteset_mash.new)
      BattleManager.system_sprite(:hold, Spriteset_Target.new)
      BattleManager.system_sprite(:qte, Spriteset_QTE.new)
    end
    @heartbeat_cnt = 0
    @play_heartbeat = true
    @end_effect_flg = false
    $system.encount_enemies << $enemy.id
    $system.encount_enemies.uniq!
    DataManager.save_system
  end
  # 全てのウィンドウを作成
  def create_all_windows
    super
    create_system_screen  # 戦闘形式ウィンドウ
    create_messagelog     # 会話ログ
    create_log_window     # 戦闘ログ
    create_message_window # メッセージ
    create_choices_window # 選択肢
  end
  # 戦闘形式ウィンドウ
  def create_system_screen
    @windows[:system] = Spriteset_Systemscreen.new
  end
  # 会話ログウィンドウ
  def create_messagelog
    @sprite_log = Sprite_MessageLog.new
  end
  # ログウィンドウの作成
  def create_log_window
    @log_window = Window_BattleLog.new
    BattleManager.log_window = @log_window
  end
  # メッセージウィンドウの作成
  def create_message_window
    @action_mes_setup = true
    @mes_setup_cnt = 0
    @mes_setup_phase = 0
    @mes_setup_sw = true
    @message_window = Window_Message.new
    BattleManager.message_window = @message_window
    @message_window.y = @message_window.bg_y + @message_window.bg_height
    @message_window.name_x = -@message_window.name_width
    @message_window.interpreter = self
    @windows[:system].message_window = @message_window # システム表示中のメッセージディアクティブ用
    @message_updating = true
    # メッセージコマンド-------------------#
    @sprite_skipkey = Sprite_MessageMode.new(Const::AppWidth-113*Const::Scale, Const::AppHeight-112*Const::Scale, 'skip') #スキップキー
    @sprite_skipkey.alpha = 0
    @sprite_autokey = Sprite_MessageMode.new(@sprite_skipkey.x + @sprite_skipkey.scale_w, @sprite_skipkey.y, 'auto') #オートキー
    @sprite_autokey.alpha = 0
    @sprite_autokey.active if $system.auto_message
    # @sprite_logkey = Sprite_MessageMode.new(@sprite_autokey.x + @sprite_autokey.scale_w, Const::AppHeight-20, 'log') #会話ログキー
    # 戦闘方式名----------------------------#
    @sprite_mapname = Sprite_MapName.new
    @sprite_mapname.alpha = 0
    @sprite_mapname.add_message($game_directory + '/data/img/logo/' + BattleManager.force?.to_s + '.png')
  end
  # 選択肢ウィンドウの作成
  def create_choices_window
    @choices_window = Window_BattleChoices.new
    @choices_window.visible = false
    @choices_window.deactive
    @choices_window.message_window = @message_window
    @choices_window.z = 110
    @message_window.choice_window = @choices_window
    BattleManager.choices_window = @choices_window
  end
   # 入力の開始
  def input_start
    @windows[:command].refresh if BattleManager.force?
    @windows[:command].visible = true
    @windows[:command].active
  end
  # ターンの開始
  def turn_start
    @windows[:help].visible = false
    BattleManager.turn_start
  end
  # ターンの更新処理
  def update_turn
    @windows[:system].system_set(:turn)
    @windows[:system].display_start
  end
  # 勝利演出開始
  def win_effect_trg
    @message_window.deactive
    @end_effect_flg = true
    @end_of_win = true
    mes_close_trg
  end
  # 敗北演出開始
  def lose_effect_trg
    @message_window.deactive
    @end_effect_flg = true
    @end_of_win = false
    mes_close_trg
  end
  # 勝利処理
  def update_win
    if !action_mes_setup? && @spriteset.ui_phase? == 2
      Audio.fadeout_bgm(:enemy, 30)
      VEffect.fadeout(:black,30)
      @spriteset.ui_close_trg
    elsif !@spriteset.action_ui_setup? && @mes_setup_phase < 0
      if system_screen_end?
        @spriteset.visible = false
        VEffect.fadein(1)
        if $system.animation
          VEffect.uprise_effect(:win, Const::AppWidth / 2, Const::AppHeight / 2, 1, 0, 1)
        else
          VEffect.uprise_effect(:win_once, Const::AppWidth / 2, Const::AppHeight / 2, 1, 0, 39)
        end
        Audio.play_victory
        @windows[:system].system_set(:win)
        @windows[:system].display_start
      else
        @end_effect_flg = false
      end
    end
  end
  # 敗北処理
  def update_lose
    if !action_mes_setup? && @spriteset.ui_phase? == 2
      Audio.fadeout_bgm(:enemy, 30)
      VEffect.fadeout(:black,30)
      @spriteset.ui_close_trg
    elsif !@spriteset.action_ui_setup? && @mes_setup_phase < 0
      if system_screen_end?
        @spriteset.visible = false
        VEffect.fadein(1)
        if $system.animation
          VEffect.uprise_effect(:lose, Const::AppWidth / 2, Const::AppHeight / 2, 1, 0, 1)
        else
          VEffect.uprise_effect(:lose_once, Const::AppWidth / 2, Const::AppHeight / 2, 1, 0, 39)
        end
        Audio.play_defeat
        @windows[:system].system_set(:lose)
        @windows[:system].display_start
      else
        @end_effect_flg = false
      end
    end
  end
  # 戦闘システム画面の表示完了状態の取得
  def system_screen_end?
    return @windows[:system].screen_end
  end
  # ウェイト中か？
  def wait?
    super || @message_window.busy?
  end
  # 更新
  def update
    input_key
    if !VEffect.draw_loading? && !Audio.bgm_list_has_key?(:enemy) && BattleManager.phase == :start
      Audio.play_bgm(:enemy, Audio.play_enemy_bgm(BattleManager.enemy_id))
    end
    if @spriteset.enemy.initializing?
      @spriteset.update
    else
      if @windows[:system].screen_end && !@sprite_log.active?
        BattleManager.update
        BattleManager.giveup? if Key.push?(:giveup) && BattleManager.phase != :giveup && BattleManager.phase != :release
        @spriteset.display_console if Key.push?(:ui)
      end
      super
    end
    update_heartbeat
    @end_of_win ? update_win : update_lose if @end_effect_flg
  end
  # ウィンドウの更新
  def update_all_windows
    @windows.each{|key, window| window.update }
  end
  # 基本更新
  def update_basic
    return if @spriteset.enemy.initializing?
    @mes_setup_sw ? mes_open : mes_close if action_mes_setup? && !@spriteset.action_ui_setup?
    super
    if !@spriteset.hidden_console?
      @message_window.update if @message_updating
      @choices_window.update if @choices_window
      @log_window.update if !@message_window.busy? rescue nil
      if @message_window.visible?
        @sprite_skipkey.update
        @sprite_autokey.update
        @sprite_mapname.update
      end
    end
    @spriteset.update
    @sprite_log.update
  end
  # メッセージウィンドウの更新状況の変更
  def message_updating=(bool)
    @message_updating = (bool)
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
      else
        @message_window.mes_line.x = move_val
      end
    when 3
      ### mapname ###
      move_val = @sprite_mapname.alpha + @mes_setup_cnt
      if  move_val.to_i >= 255
        @mes_setup_cnt = 1
        @sprite_mapname.alpha = 255
        @sprite_skipkey.alpha = 255
        @sprite_autokey.alpha = 255
        @windows[:system].display_start
        @action_mes_setup = false
      else
        @sprite_mapname.alpha = move_val
        @sprite_skipkey.alpha = move_val
        @sprite_autokey.alpha = move_val
      end
    end
  end
  # メッセージウィンドウの閉じる処理
  def mes_close
    @mes_setup_cnt += Const::UISetupSpeed
    case @mes_setup_phase
    when 3
      ### mapname ###
      move_val = @sprite_mapname.alpha - @mes_setup_cnt
      if  move_val.to_i <= 0
        @mes_setup_cnt = 1
        @mes_setup_phase -= 1
        @sprite_mapname.alpha = 0
        @sprite_skipkey.alpha = 0
        @sprite_autokey.alpha = 0
      else
        @sprite_mapname.alpha = move_val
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
  # キー入力処理
  def input_key
    # メニュー展開／縮小
    if Key.push?(:cancel)
      @sprite_mapname.visible = !@spriteset.menu_sw
    end
    # スキップモード（動作はWindow_Messageで行う）
    if Key.down?(:skip)
      @sprite_skipkey.active unless @sprite_skipkey.active?
    else
      @sprite_skipkey.deactive if @sprite_skipkey.active?
    end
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
  # ダメージ量に応じた心音の再生
  def update_heartbeat
    @play_heartbeat = false if BattleManager.phase == :ejection || BattleManager.phase == :victory || BattleManager.phase == :defeat
    return unless @play_heartbeat
    if $player.hp.to_f <= $player.mhp.to_f / 2
      @heartbeat_margin = HeartBeatMargin * (1 + $player.hp.to_f / ($player.mhp.to_f - $player.mhp.to_f / 2))
      if @heartbeat_cnt == 0
        Audio.play_heartbeat
      end
      @heartbeat_cnt += 1
      @heartbeat_cnt = 0 if @heartbeat_cnt >= @heartbeat_margin
    end
  end
  # 解放処理
  def dispose
    super
    @message_window.dispose
    @log_window.dispose rescue nil
    @choices_window.dispose rescue nil
    @sprite_skipkey.dispose
    @sprite_autokey.dispose
    @sprite_log.dispose
    @sprite_mapname.dispose
    @message_window = nil
    @log_window = nil
    @choices_window = nil
    @sprite_skipkey = nil
    @sprite_autokey = nil
    @sprite_mapname = nil
    @sprite_log = nil
    @spriteset.dispose
    if BattleManager.phase != :recollect
      @spriteset.enemy_dispose
    end
    @spriteset = nil
  end
  # 画面遷移にかけるフレーム数の取得
  def transition_count
    return 60
  end
end
