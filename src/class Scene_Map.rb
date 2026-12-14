#-----------------------------------------------------
# Scene_Map
# マップ画面を管理するシーンオブジェクト。
#-----------------------------------------------------

class Scene_Map < Scene_Base
  # 公開インスタンス変数
  attr_reader :root_id
  attr_reader :stack_root_id
  attr_reader :outside
  attr_reader :spriteset
  attr_reader :switch_list
  attr_reader :tb
  # オブジェクト生成
  def initialize(load_data)
    super()
    if load_data.is_a?(Array)
      @map_id = load_data[0]
      @load_data = load_data[1]
      @load_bgm = load_data[2]
      VEffect.load_data = @load_data[2] if @load_data
    elsif load_data.is_a?(Fixnum)
      @map_id = load_data
    end
    $player.map_id = @map_id
    @root_id = 1
    @stack_root_id = 1
    #@outside = 0
    @duration = 0
    @move_duration = [0, 0, 0]
    @encount_flg = false
    @encount_recollect_flg = false
    #@walking = false # 歩行中のフラグ
    #@walking_back = false # 後退フラグ
    clear_trancepose
    @offset_input = 0
    @display_console = true
    @tb = false
    create_background
    # create_player
    # 上部ライン---------------------------#
    @sprite_line = Sprite_Base.new(0,0)
    @sprite_line.image = Image.new(Const::AppWidth,5)
    @sprite_line.image.line(0, 3, Const::AppWidth, 3, C_WHITE)
    @sprite_line.x = -@sprite_line.scale_w
    @sprite_line.z = 110
    # メニュー-------------------------#
    @sprite_command = Sprite_Command.new(5, 8, :map)
    @sprite_command.z = 120
    # フェーズ-----------------------------#
    @sprite_phase = Sprite_Phase.new(Const::AppWidth, 0) #フェーズ
    # メッセージコマンド-------------------#
    @sprite_skipkey = Sprite_MessageMode.new(Const::AppWidth-113*Const::Scale, Const::AppHeight-112*Const::Scale, 'skip') #スキップキー
    @sprite_skipkey.alpha = 0
    @sprite_autokey = Sprite_MessageMode.new(@sprite_skipkey.x + @sprite_skipkey.scale_w, @sprite_skipkey.y, 'auto') #オートキー
    @sprite_autokey.alpha = 0
    @sprite_autokey.active if $system.auto_message
    # @sprite_logkey = Sprite_MessageMode.new(@sprite_autokey.x + @sprite_autokey.scale_w, Const::AppHeight-20, 'log') #会話ログキー
    # マップ名----------------------------#
    @sprite_mapname = Sprite_MapName.new
    @sprite_mapname.alpha = 0
    # サブタイスプライトセット-------------#
    @subtitle = Spriteset_Subtitle.new
    # 会話ログ----------------------------#
    @sprite_log = Sprite_MessageLog.new
    @sprite_log.log_text_reset
    # --- メッセージウィンドウ開閉用 --- #
    @mes_setup_sw = false
    @mes_setup_cnt = 0
    @mes_setup_phase = 0
    @action_mes_setup = false
    @switch_list = []
    load_map
    VEffect.uprise_weather(:fine)
  end
  # イベント開始時セットアップ
  def uprise_ui_setup
    @s_e_setup = true
    @ui_setup_cnt = 0
    ui_open_trg
  end
  # イベント終了時セットアップ
  def end_ui_setup
    @s_e_setup = true
    @ui_setup_cnt = 0
    ui_close_trg
  end
  # 移動状態のリセット
  def clear_trancepose
    @trancepose = {tranceposing: false, x: nil, y: nil, dir: nil}
  end
  # ウィンドウの作成
  def create_all_windows
    return if @message_window.instance_of?(Window_Message)
    super
    @message_window = Window_Message.new
    @choice_window = Window_Choices.new
    @message_window.choice_window = @choice_window
    @message_window.y = @message_window.bg_y + @message_window.bg_height
    @message_window.name_x = -@message_window.name_width
  end
  # メッセージウィンドウへのアクセス(イベント用)
  def message_window
    @message_window
  end
  # 選択ウィンドウへのアクセス(イベント用)
  def choice_window
    @choice_window
  end
  # 背景の作成
  def create_background
    @spriteset = Spriteset_Map.new(@map_id)
  end
  # プレイヤースプライトの生成
  def create_player
    @player = Sprite_Player.new($player.x, $player.y, $player.dir)
    @player.load_images
    # trancefer_sprites_co_by_pxy
  end
  # プレイヤー座標に合わせスプライトを移動
  def trancefer_sprites_co_by_pxy
    @spriteset.player = @player
    @spriteset.trancefer_sprites_co_by_pxy
  end
  # マップデータのロード
  def load_map
    if @map.instance_of?(Map)
      map_token = @map
      @map = nil
      @map = Map.new(@map_id)
      unless map_token.bgm_name == @map.bgm_name
        if $system.changeable_bgm
          Audio.delete_bgm(:map)
          Audio.play_bgm(:map, @map.bgm_name)
        end
      end
    else
      # マップデータがロードされていない場合(ゲームの開始時)
      @map = nil
      if @load_data
        ui_visible(@load_data[1][:ui][0])
        uprise_ui_setup if @load_data[1][:ui][1]
        message_visible(@load_data[1][:mes][0])
        mes_open_trg if @load_data[1][:mes][1]
        @map = Map.new(@map_id, @load_data[0])
        if @load_bgm.empty?
          Audio.play_bgm(:map, @map.bgm_name)
        else
          Audio.play_bgm(@load_bgm[0], @load_bgm[1])
        end
      else
        @map = Map.new(@map_id)
        $audio.has_special_bgm? ? Audio.delete_bgm(:event) : Audio.delete_bgm(:map)
        Audio.play_bgm(:map, @map.bgm_name)
      end
    end
    @sprite_mapname.add_message(@map.logo)
    @root_id = @map.root_id
    SceneManager.set_outside(@map_id) if @map.outside == 1
    if map_token.nil? || map_token.root_id != @map.root_id
      @spriteset.logo_cutin.images = @map.logo_cutin
    end
    # スイッチオペレータ用処理
    if $debug_mode
      $game_switches.size.times{|n|
        @switch_list[n] = @map.switch_name[n] unless @map.switch_name[n].nil?
      }
    end
    ########################
    spriteset_load_event
  end
  # イベントデータの画像データ(spriteset)との同期処理
  def spriteset_load_event
    @events = @map.events
    @events.each{|event|
      event.sx = @spriteset.ox + event.x
      event.sy = @spriteset.oy + event.y
      event.player = $player
      event.windows = {message: @message_window, choices: @choice_window}
      event.root_id = @root_id
      @spriteset.events << event
    }
  end
  # マップデータへのアクセス
  def map
    @map
  end
  # イベントデータへのアクセス
  def events
    @events
  end
  # 更新
  def update
    super
    @subtitle.update
    @events.each{|event| event.update} unless @s_e_setup # イベント起動&終了時セットアップ中は停止
    update_move if @walking == true
    goto_battle if @encount_flg
    goto_recollect if @encount_recollect_flg
    process_activate_choices
    process_trancepose
    @spriteset.update
    @spriteset.draw
    @events.each{|event| event.draw}
    @sprite_log.update
    process_enable_input # 入力受付管理
    input_key # 入力監視
  end
  # ウィンドウの更新
  def update_all_windows
    return unless @display_console
    @ui_setup_sw ? ui_open : ui_close if action_ui_setup?
    @mes_setup_sw ? mes_open : mes_close if action_mes_setup?
    # エクストライベントの表示である場合UI上部非表示
    unless VEffect.in_extra_event?
      @sprite_line.draw
      @sprite_phase.update
      @sprite_command.update
    end
    @sprite_skipkey.update
    @sprite_autokey.update
    @sprite_mapname.update
    @choice_window.update
    @message_window.update
    super
  end
  # チャプター更新処理開始
  def update_chapter
    @sprite_phase.draw_start
  end
  # サブタイトルの表示処理開始
  def display_subtitle
    @subtitle.display_start
  end
  # サブタイトルの表示処理中か？
  def subtitle_displaying?
    return @subtitle.active?
  end
  # UIの展開処理開始
  def ui_open_trg
    @ui_setup_phase = 0
    @ui_setup_sw = true
    @action_ui_setup = true
  end
  # メッセージウィンドウの展開処理開始
  def mes_open_trg
    @mes_setup_phase = 0
    @mes_setup_sw = true
    @action_mes_setup = true
  end
  # UIの展開処理
  def ui_open
    @ui_setup_cnt += Const::UISetupSpeed
    case @ui_setup_phase
    when 0
      ### line ###
      move_val = @sprite_line.x + @ui_setup_cnt
      if move_val.to_i >= 0
        @ui_setup_cnt = 1
        @ui_setup_phase += 1
        @sprite_line.x = 0
      else
        @sprite_line.x = move_val
      end
    when 1
      ### phase ###
      move_val = @sprite_phase.x - @ui_setup_cnt
      if move_val.to_i <= (Const::AppWidth - @sprite_phase.scale_w)
        @ui_setup_cnt = 1
        @ui_setup_phase += 1
        @sprite_phase.x = Const::AppWidth - @sprite_phase.scale_w
        @action_ui_setup = false
        @s_e_setup = false
        update_chapter
      else
        @sprite_phase.x = move_val
      end
    end
  end
  # メッセージウィンドウの展開処理
  def mes_open
    @message_window.variable_init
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
        @mes_setup_phase += 1
        @sprite_mapname.alpha = 255
        @sprite_skipkey.alpha = 255
        @sprite_autokey.alpha = 255
        @action_mes_setup = false
      else
        @sprite_mapname.alpha = move_val
        @sprite_skipkey.alpha = move_val
        @sprite_autokey.alpha = move_val
      end
    end
  end
  # UIの閉じる処理開始
  def ui_close_trg
    @ui_setup_phase = 1
    @ui_setup_sw = false
    @action_ui_setup = true
  end
  # UIの閉じる処理開始
  def mes_close_trg
    @mes_setup_phase = 3
    @mes_setup_sw = false
    @action_mes_setup = true
  end
  # UIの閉じる処理
  def ui_close
    @ui_setup_cnt += Const::UISetupSpeed
    case @ui_setup_phase
    when 1
      ### phase ###
      move_val = @sprite_phase.x + @ui_setup_cnt
      if move_val.to_i >= Const::AppWidth
        @ui_setup_cnt = 1
        @ui_setup_phase -= 1
        @sprite_phase.x = Const::AppWidth
      else
        @sprite_phase.x = move_val
      end
    when 0
      ### line ###
      move_val = @sprite_line.x - @ui_setup_cnt
      if move_val.to_i <= -@sprite_line.scale_w
        @ui_setup_cnt = 1
        @ui_setup_phase -= 1
        @sprite_line.x = -@sprite_line.scale_w
        @action_ui_setup = false
        @s_e_setup = false
      else
        @sprite_line.x = move_val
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
  # UIの開閉処理中か？
  def action_ui_setup?
    return @action_ui_setup
  end
  # メッセージウィンドウの開閉処理中か？
  def action_mes_setup?
    return @action_mes_setup
  end
  # ウィンドウの開閉状態を配列で返す
  def window_state
    return {:ui => [@sprite_phase.visible, @ui_setup_sw],:mes => [@message_window.visible?, @mes_setup_sw]}
  end
  # 移動の更新
  def update_move
    if @move_duration[0] == 0
      @spriteset.e_move_flg(false)
      @walking = false
      @walking_back = false
      return
    end
    @move_duration[0] -= 1
    @spriteset.event_move(@move_duration[1], @move_duration[2], move_dir, @walking_back)
  end
  # 解放処理
  def dispose
    @choice_window.dispose
    @choice_window = nil
    @message_window.dispose
    @message_window = nil
    @sprite_line.dispose
    @sprite_line = nil
    @sprite_command.dispose
    @sprite_command = nil
    @sprite_phase.dispose
    @sprite_phase = nil
    @sprite_skipkey.dispose
    @sprite_skipkey = nil
    @sprite_autokey.dispose
    @sprite_autokey = nil
    @sprite_mapname.dispose
    @sprite_mapname = nil
    @sprite_log.dispose
    @sprite_log = nil
    @map = nil
    super
    @spriteset.events_dispose
    sprite_dispose
  end
  # スプライトの解放処理
  def sprite_dispose
    @spriteset.dispose
    @spriteset = nil
  end
  # キー入力処理
  def input_key
    if !$player.menu_disabled && @spriteset.enable_input
      if Key.push?(:cancel)
        Audio.play_ok
        $shortcut_key = 0
        VEffect.pose_effect
        scene_call(Scene_Menu)
      elsif Key.push?(:save)
        Audio.play_ok
        $shortcut_key = 1
        VEffect.pose_effect
        scene_call(Scene_Menu)
      elsif Key.push?(:exit)
        Audio.play_ok
        $shortcut_key = 4
        VEffect.pose_effect
        scene_call(Scene_Menu)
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
      # コンソール表示／非表示(実際はアップデートを停止、メッセージ更新中断同期の措置)
      @display_console ^= true if Key.push?(:ui)
      # デバッグ用スイッチ管理画面表示
      if Input.key_push?(K_ESCAPE) && $debug_mode
        scene_call(Scene_SwitchOperater)
      end
    end
  end
  # 入力の受付管理
  def process_enable_input
    # 場所移動中の場合
    if @trancepose[:tranceposing]
      @offset_input = 2
      @spriteset.enable_input = false
      return
    end
    # 選択ウィンドウがアクティブである場合
    if @choice_window.busy?
      @spriteset.enable_input = false
      return
    end
    # UIセットアップ中である場合
    if action_ui_setup?
      @spriteset.enable_input = false
      return
    end
    # メッセージウィンドウセットアップ中である場合
    if action_mes_setup?
      @spriteset.enable_input = false
      return
    end
    # フェードアウト中である場合（メニューから戻ってきたとき用のフェード状態の保持がダルいので）
    if VEffect.save_data[2] > 0
      @spriteset.enable_input = false
      return
    end
    # エクストライベントの表示である場合
    if VEffect.in_extra_event?
      @spriteset.enable_input = false
      return
    end
    # 以上の条件のいずれにも当てはまらない場合
    @spriteset.enable_input = true
  end
  # メッセージウィンドウがアクティブの時に各入力を切る
  def process_activate_message
    @message_window.visible = @message_window.active?
  end
  # 選択処理が必要であるときの処理
  def process_activate_choices
    if @choice_window.busy? && @message_window.finish_draw_contents?
      @choice_window.active
    else
      @choice_window.deactive
    end
  end
  # 場所移動中の更新処理
  def process_trancepose
    return if !@trancepose[:tranceposing]
    if VEffect.fin_fade? && @tb
      @spriteset.p_move_flg(true)
      # イベント画像の解放処理
      if !@events.nil?
        @spriteset.events_dispose rescue nil
        @spriteset.events_image_init rescue nil
      end
      # プレイヤーの場所を移動
      trancepose_player
      # マップ画像の設定
      sprite_dispose
      create_background
      # trancefer_sprites_co_by_pxy
      load_map
      update
      # # ルートマップIDを参照した昼夜の設定
      # if $system.time_for_map[@root_id] == :night && SceneManager.outside
      #   VEffect.change_hoe(:night, 153, 0)
      # else
      #   VEffect.change_hoe(:default, 0, 0)
      # end
      # 天候エフェクトのリセット（晴れを設定）
      VEffect.uprise_weather(:fine)
      # マップ移動用フェードイン
      fadein_for_trancepose
      @tb = false
    elsif VEffect.reseted_fade?
      clear_trancepose
      @spriteset.p_move_flg(false)
    end
  end
  # マップ移動用フェードアウト
  def fadeout_for_trancepose(duration, mode)
    @tb = true
    @duration = duration
    case mode
    when 1
      VEffect.fadeout(:black, duration)
    when 2
      VEffect.fadeout(:white, duration)
    end
    @trancepose[:tranceposing] = true
  end
  # マップ移動用フェードイン
  def fadein_for_trancepose
    VEffect.fadein(@duration)
    @trancepose[:tranceposing] = true
    Key.unfreeze
  end
  # マップ移動中判定
  # 場所移動処理
  def perform_trancepose(map_id, x, y, dir, fadeout, duration)
    # 現在のルートマップIDをストック
    @stack_root_id = @root_id
    # 入力禁止
    @spriteset.enable_input = false
    Key.freeze
    # 座標、向きを設定
    @trancepose[:x] = x
    @trancepose[:y] = y
    @trancepose[:dir] = set_direction(dir)
    case fadeout
    when 0
      ### フェードアウト無しの場合 ###
      # イベント画像の解放処理
      if !@events.nil?
        @spriteset.events_dispose rescue nil
        @spriteset.events_image_init rescue nil
      end
      # マップIDの設定
      @map_id = map_id
      # プレイヤーの場所を移動
      trancepose_player
      # マップ画像の設定
      sprite_dispose
      create_background
      # trancefer_sprites_co_by_pxy
      load_map
      # # ルートマップIDを参照した昼夜の設定
      # if $system.time_for_map[@root_id] == :night && SceneManager.outside
      #   VEffect.change_hoe(:night, 153, 0)
      # else
      #   VEffect.change_hoe(:default, 0, 0)
      # end
      # 天候エフェクトのリセット（晴れを設定）
      # VEffect.uprise_weather(:fine)
      Key.unfreeze
    else
      ### フェードアウト有りの場合 ###
      # マップIDの設定
      @map_id = map_id
      # マップ移動用フェードインアウト
      fadeout_for_trancepose(duration, fadeout)
      # 場所移動中の更新処理の開始
      process_trancepose
    end
  end
  # プレイヤーの場所を移動
  def trancepose_player
    $player.map_id = @map_id
    # @player.force_dir = @trancepose[:dir] if !@trancepose[:dir].nil?
    # $player.dir = @player.dir
    $player.x = @trancepose[:x] if !@trancepose[:x].nil?
    $player.y = @trancepose[:y] if !@trancepose[:y].nil?
    clear_trancepose
  end
  # プレイヤーの座標を移動
  def trancepose_grid_player
    $player.map_id = @map_id
    @player.force_dir = @trancepose[:dir] if !@trancepose[:dir].nil?
    $player.dir = @player.dir
    $player.x = $player.x + @trancepose[:x] if !@trancepose[:x].nil?
    $player.y = $player.y + @trancepose[:y] if !@trancepose[:y].nil?
    clear_trancepose
  end
  def move(x, y, duration, dir, absolute = false, back = false)
    @trancepose[:dir] = set_direction(dir) unless set_direction(dir).nil?
    if duration == 0
      @trancepose[:x] = x
      @trancepose[:y] = y
      if absolute
        trancepose_player
      else
        trancepose_grid_player
      end
    else
      @spriteset.e_move_flg(true)
      @walking = true
      @walking_back = back
      @move_duration[0] = duration
      if absolute
        @move_duration[1] = ($player.x - x).to_f / duration
        @move_duration[2] = ($player.y - y).to_f / duration
      else
        @move_duration[1] = -x.to_f / duration
        @move_duration[2] = -y.to_f / duration
      end
    end
  end
  # 指定した方向を向く
  def face(dir)
    return if @image_mode == 0
    @dir = Key.invert_dir_4(@dir, dir)
  end
  # 画面遷移中か？
  def in_veffect?
    return @trancepose[:tranceposing]
  end
  # 敵との遭遇
  # 画面の遷移処理のため、別に処理
  def enemy_encount(enemy_id,rec_flg = false)
    @enemy_id = enemy_id
    end_ui_setup
    unless rec_flg
      @encount_flg = true
    else
      @encount_recollect_flg = true
    end
  end
  # 戦闘移行処理
  def goto_battle
    if !action_ui_setup?
      VEffect.start_draw_loading
      @encount_flg = false
      VEffect.clear_effect
      @sprite_log.visible = false
      SceneManager.clear
      BattleManager.setup(@enemy_id)
      scene_call(Scene_Battle)
    end
  end
  # 回想移行処理
  def goto_recollect
    if !action_ui_setup?
      VEffect.start_draw_loading
      @encount_recollect_flg = false
      VEffect.clear_effect
      @sprite_log.visible = false
      SceneManager.clear
      @sprite_log.deactive
      $log_window_flg = false
      @events.each{|event| event.duration_end}
      VEffect.create_save_data # マップでの最後のエフェクト状況を保存
      SceneManager.map_to(Scene_Recollect, :black, @enemy_id)
    end
  end
  # 戦闘終了後、イベントイメージの再定義
  def load_events_image_stacks
    @events.each{|event|
      event.set_sprite
      j = 0
      event.pages.each{|page|
        page.set_sprite
        page.set_collision(@map.page_coll_stacks[event.id][j][0], @map.page_coll_stacks[event.id][j][1], @map.page_coll_stacks[event.id][j][2])
        j += 1
      }
    }
  end
  # 画面遷移にかけるフレーム数の取得
  def transition_count
    return 10
  end
  # イベントから入力されたデータから方向を設定
  def set_direction(dir)
    case dir
    when 0 ; return 9
    when 1 ; return 1
    when 2 ; return 7
    when 3 ; return 3
    when 4 ; return nil
    when 5 ; return nil
    end
  end
  # 移動中か？
  def moving?
    return @move_duration[0] != 0
  end
  # メッセージログアクティブ状態の取得
  def sprite_log_active?
    return @sprite_log.active?
  end
  # マップBGMの再開（強制）
  def play_map_bgm
    Audio.delete_bgm(:event)
    Audio.delete_bgm(:map)
    Audio.play_bgm(:map, @map.bgm_name)
  end
  # シーン移動（マップ特殊処理）
  def scene_call(scene)
    @sprite_log.deactive
    $log_window_flg = false
    @events.each{|event| event.duration_end}
    VEffect.create_save_data # マップでの最後のエフェクト状況を保存
    SceneManager.map_to(scene)
  end
  # UI表示／非表示
  def ui_visible(bool)
    @sprite_line.visible = bool
    @sprite_command.visible = bool
    @sprite_phase.visible = bool
    @sprite_skipkey.visible = bool
    @sprite_autokey.visible = bool
    @sprite_mapname.visible = bool
    @message_window.visible = bool
    @choice_window.visible = bool
    @message_window.mes_line.visible = bool
  end
  # メッセージウィンドウ表示／非表示
  def message_visible(bool)
    @sprite_skipkey.visible = bool
    @sprite_autokey.visible = bool
    @sprite_mapname.visible = bool
    @message_window.visible = bool
    @choice_window.visible = bool
    @message_window.mes_line.visible = bool
  end
  # マップ名の表示設定
  def visible_map_name(bool)
    @sprite_mapname.visible = bool
  end
  # プレイヤー画像拡大/縮小（0で拡大、1で縮小、2で元に戻す）
  def player_scale=(num)
    case num
    when 0
      return if @player_chg_scale == :big
      @player.scale_x = @player.scale_x * 2
      @player.scale_y = @player.scale_y * 2
      @player_chg_scale = :big
    when 1
      return if @player_chg_scale == :small
      @player.scale_x = @player.scale_x * 0.25
      @player.scale_y = @player.scale_y * 0.25
      @player_chg_scale = :small
    when 2
      case @player_chg_scale
      when :small
        @player.scale_x = @player.scale_x * 4
        @player.scale_y = @player.scale_y * 4
      when :big
        @player.scale_x = @player.scale_x * 0.5
        @player.scale_y = @player.scale_y * 0.5
      end
      @player_chg_scale = nil
    end
  end
  # プレイヤー画像の拡大／縮小状態へのアクセス
  def player_scale?
    return @player_chg_scale
  end
end
