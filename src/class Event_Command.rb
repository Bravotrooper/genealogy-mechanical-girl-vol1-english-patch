#-----------------------------------------------------
# Event_Command
# イベントコマンドを実行するクラス
#-----------------------------------------------------
class Event_Command
  # 公開インスタンス変数
  attr_accessor :start
  attr_reader   :end
  attr_reader   :event_id
  attr_reader   :page_id
  attr_reader   :command
  attr_accessor :val
  # オブジェクト生成
  def initialize(map_id, event_id, page_id, command, val = nil, events)
    # val は配列
    @map_id = map_id
    @event_id = event_id
    @page_id = page_id
    @events = events
    @command = command
    @wait_duration = 0
    @start = false
    @end = false
    @val = val
    @input_enable = true
  end
  # コマンド名の参照
  def command_name
    @command
  end
  # 実行
  def run
    method(@command).call
  end
  # 開始成功処理
  def success_run
    @start = true
  end
  # 終了処理
  def finish
    @input_enable = true
    @end = true
  end
  # 入力を要するコマンドリスト
  def need_input_command
    return [:message, :choice]
  end
  # 入力を要するコマンドか？
  def need_input?
    need_input_command.each{|command|
      return true if @command == command
    }
    return false
  end
  # 起動中に入力を不許可にしうるコマンドリスト
  def unable_input_command
    return [:change_hoe,
      :fadeout,
      :fadein,
      :wait,
      :flash,
      :move_event,
      :shake,
      :scroll,
      :reset_scroll,
      :char_effect
    ]
  end
  # 条件分岐
  def branch_command
    return [
      :choice,
      :branch_switch,
      :branch_variable,
      :branch_hla,
      :branch_time,
      :branch_script,
      :battle_start
    ]
  end
  # 起動中の入力の許可状態
  def enable_input_in_running?
    return true if !@start
    return @input_enable if unable_input_command.include?(@command)
    return true
  end
  # 実行状態のリセット
  def reset_stat
    @start = false
    @end = false
  end
  # イベントページの設定
  def page=(eventpage)
    @page = eventpage
  end
  # デバッグ
  def debug
    p "event is running!"
    success_run
    finish
  end
  # --------------------------------------------------
  # メッセージ系
  # --------------------------------------------------
  # 文章の表示
  # val[0]:メッセージウィンドウに表示する文字
  def message
    if @page.windows[:message].can_add_message? && !@start && !SceneManager.scene.action_mes_setup?
      # 表情変更
      unless @val[5].nil?
        @val[5] = @val[5].to_i
        unless @val[5] == 0
          @events.each{|event| event.set_direction = @val[5].to_i if event.id == @val[6]}
        end
      end
      # メッセージセット
      @page.windows[:message].active
      @page.windows[:message].uprise_event_ids = [@map_id, @event_id, @page_id]
      @page.windows[:message].interpreter = self
      case @val[3]
      when 0 then side = :bottom
      when 1 then side = :middle
      when 2 then side = :top
      else
        side = :bottom
      end
      case @val[4]
      when 0 then type = :message
      when 1 then type = :log
      when 2 then type = :clear
      else
        type = :message
      end
      @page.windows[:message].add_message(@val[0], @val[1], @val[2], side, type)
      success_run
    end
  end
  # 選択肢の表示
  # val[0]:メッセージウィンドウに表示する名前
  # val[1]:メッセージウィンドウに表示する文字
  # val[2~x]:選択肢に表示する文字
  # val[x+2 ~ 2x+2]:スキップするイベント数
  def choice
    if @page.windows[:message].can_add_message? && !@start
      @page.windows[:message].active
      @page.windows[:message].uprise_event_ids = [@map_id, @event_id, @page_id]
      @page.windows[:message].interpreter = self
      @val[2] = nil if @val[2] == ""
      @page.windows[:message].add_message(@val[1], @val[0], @val[-1])
      @page.windows[:choices].add_choices(self, @page)
      @page.windows[:choices].deactive
      success_run
    end
  end
  # 選択肢を短く
  def choice_short
    @page.windows[:choices].background_change(0)
    success_run
    finish
  end
  # 選択肢を長く
  def choice_long
    @page.windows[:choices].background_change(1)
    success_run
    finish
  end
  # メッセージウィンドウの開閉
  # val[0]:開く／閉じる (true,false)
  def mes_window
    if @start && !SceneManager.scene.action_mes_setup?
      finish
    end
    if !@start
      if @val[0]
        SceneManager.scene.mes_open_trg
      else
        SceneManager.scene.mes_close_trg
      end
      success_run
    end
  end
  # イベントの起動条件
  # val[0]:スイッチ１
  # val[1]:スイッチ１のON/OFF
  # val[2]:スイッチ２
  # val[3]:スイッチ２のON/OFF
  # val[4]:スイッチ３
  # val[5]:スイッチ３のON/OFF
  def requirement
    @page.prohibition(@val[0], @val[1], @val[2], @val[3], @val[4], @val[5])
    success_run
    finish
  end
  # 数値入力の処理
  # アイテム選択の処理
  # 文章のスクロール表示
  # --------------------------------------------------
  # ゲーム進行系
  # --------------------------------------------------
  # スイッチの操作
  # val[0]:スイッチの番号(Integer)
  # val[1]:スイッチの状態(Integer)...(0 or 1)
  def switch
    index = @val[0].to_i
    boolean = @val[1].to_i
    case boolean
    when 0
      $game_switches[index] = false
    when 1
      $game_switches[index] = true
    end
    success_run
    finish
  end
  # セルフスイッチの操作
  # val[0]:スイッチの番号(Integer)
  # val[1]:スイッチの状態(Integer)...(0 or 1)
  def self_switch
    case @val[1]
    when 0 ; bool = false
    when 1 ; bool = true
    end
    case @val[0]
    when 0
      @page.header.self_switch[:a] = bool
    when 1
      @page.header.self_switch[:b] = bool
    when 2
      @page.header.self_switch[:c] = bool
    when 3
      @page.header.self_switch[:d] = bool
    end
    $game_self_switches[$player.map_id.to_i] = [] unless $game_self_switches[$player.map_id.to_i].instance_of?(Array)
    $game_self_switches[$player.map_id.to_i][@page.header.id] = @page.header.self_switch
    success_run
    finish
  end
  # 変数の操作
  # val[0]:変数番号(Integer)
  # val[1]:モード(Integer)...0:代入 1:加算 2:減算 3:乗算 4:除算 5:剰余
  # val[2]:値(Integer)
  def variable
    index = @val[0].to_i
    $game_variables[index] = 0 if $game_variables[index].nil?
    case @val[1].to_i
    when 0
      $game_variables[index] = @val[2].to_i
    when 1
      $game_variables[index] += @val[2].to_i
    when 2
      $game_variables[index] -= @val[2].to_i
    when 3
      $game_variables[index] = $game_variables[index] * @val[2].to_i
    when 4
      $game_variables[index] = $game_variables[index] / @val[2].to_i
    when 5
      $game_variables[index] = $game_variables[index] % @val[2].to_i
    end
    success_run
    finish
  end
  # ウェイト
  # val[0]: ウェイトのフレーム数
  def wait
    if @start
      @wait_duration -= 1
      if @wait_duration <= 0
        @input_enable = true
        finish
      end
    end
    if !@start
      @wait_duration = val[0].to_i
      @input_enable = false
      success_run
    end
  end
  # --------------------------------------------------
  # フロー制御系
  # --------------------------------------------------
  # スイッチによる条件分岐
  # val[0]: スイッチ番号
  # val[1]: イベント数(ＯＮ時)
  # val[2]: イベント数(ＯＦＦ時)
  def branch_switch
    bool = $game_switches[@val[0]].nil? ? false : $game_switches[@val[0]]
    if bool
      start = @page.index + 1
      fin = @page.index + @val[1]
    else
      start = @page.index + @val[1] + 1
      fin = @page.index + @val[1] + @val[2]
    end
    jump = @val[1] + @val[2] + @page.index + 1
    @page.add_skip_label(start, fin, jump, bool)
    success_run
    finish
  end
  # 変数による条件分岐
  # val[0]: 変数番号
  # val[1]: 参照番号
  # val[2]: 比較（0:より大きい,1:と一致,2:より小さい）
  # val[3]: イベント数(一致時)
  # val[4]: イベント数(不一致時)
  def branch_variable
    $game_variables[@val[0].to_i] = 0 if $game_variables[@val[0].to_i].nil?
    case @val[2].to_i
    when 0 ; bool = @val[1].to_i < $game_variables[@val[0].to_i] ? true : false
    when 1 ; bool = @val[1].to_i == $game_variables[@val[0].to_i] ? true : false
    when 2 ; bool = @val[1].to_i > $game_variables[@val[0].to_i] ? true : false
    end
    if bool
      start = @page.index + 1
      fin = @page.index + @val[3]
    else
      start = @page.index + @val[3] + 1
      fin = @page.index + @val[3] + @val[4]
    end
    jump = @val[3] + @val[4] + @page.index + 1
    @page.add_skip_label(start, fin, jump, bool)
    success_run
    finish
  end
  # HLAによる条件分岐
  # val[0]: 敵ID
  # val[1]: イベント数(ＯＮ時)
  # val[2]: イベント数(ＯＦＦ時)
  def branch_hla
    unless Data_Enemy.hla(@val[0].to_i)[:h] == Data_Enemy.hla(@val[0].to_i)[:l] && Data_Enemy.hla(@val[0].to_i)[:l] == Data_Enemy.hla(@val[0].to_i)[:a]
      enemy_hla = Data_Enemy.hla(@val[0].to_i).max { |a, b| a[1] <=> b[1] }
      case enemy_hla[0]
      when :h
        bool = 1.0 <= $player.hla_gradec && $player.hla_gradec <= 2.0 ? true : false
      when :l
        unless $player.hla_val[:h] == $player.hla_val[:l] && $player.hla_val[:l] == $player.hla_val[:a]
          bool = -1.05 <= $player.hla_gradec && $player.hla_gradec <= 0.2 ? true : false
        else
          bool = false
        end
      when :a
        bool = $player.hla_gradec <= -1.3 ? true : false
      end
    else
      bool = true
    end
    if bool
      start = @page.index + 1
      fin = @page.index + @val[1]
    else
      start = @page.index + @val[1] + 1
      fin = @page.index + @val[1] + @val[2]
    end
    jump = @val[1] + @val[2] + @page.index + 1
    @page.add_skip_label(start, fin, jump, bool)
    success_run
    finish
  end
  # 昼夜による条件分岐
  # val[0]: スイッチ番号
  # val[1]: イベント数(ＯＮ時)
  # val[2]: イベント数(ＯＦＦ時)
  def branch_time
    case val[0].to_i
    when 0 ; bool = $system.time_for_map[SceneManager.scene.root_id] == :day
    when 1 ; bool = $system.time_for_map[SceneManager.scene.root_id] == :night
    end
    if bool
      start = @page.index + 1
      fin = @page.index + @val[1]
    else
      start = @page.index + @val[1] + 1
      fin = @page.index + @val[1] + @val[2]
    end
    jump = @val[1] + @val[2] + @page.index + 1
    @page.add_skip_label(start, fin, jump, bool)
    success_run
    finish
  end
  # スクリプトによる条件分岐
  # val[0]: スクリプト
  # val[1]: イベント数(ＯＮ時)
  # val[2]: イベント数(ＯＦＦ時)
  def branch_script
    bool = eval(@val[0])
    if bool
      start = @page.index + 1
      fin = @page.index + @val[1]
    else
      start = @page.index + @val[1] + 1
      fin = @page.index + @val[1] + @val[2]
    end
    jump = @val[1] + @val[2] + @page.index + 1
    @page.add_skip_label(start, fin, jump, bool)
    success_run
    finish
  end
  # ループ
  # ループの中断
  # イベント処理の中断
  # コモンイベント
  # ラベル
  # ラベルジャンプ
  # 注釈
  # --------------------------------------------------
  # パーティ系
  # --------------------------------------------------
  # 所持金の増減
  # アイテムの拾得
  # val[0]:アイテムID
  # val[1]:個数
  def get_item
    $player.give_item(@val[0].to_i,@val[1].to_i)
    success_run
    finish
  end
  # アイテムの消費
  # val[0]:アイテムID
  def use_item
    $player.consume_item(@val[0].to_i,@val[1].to_i)
    success_run
    finish
  end
  # プラグインの拾得
  # val[0]:プラグインID
  # val[1]:個数
  def get_plugin
    $player.give_plugin(@val[0].to_i, @val[1].to_i)
    success_run
    finish
  end
  # メンバーの入れ替え
  # --------------------------------------------------
  # アクター操作系
  # --------------------------------------------------
  # スキルの習得
  # val[0]:スキルID
  def get_skill
    $player.learn_skill(@val[0].to_i)
    success_run
    finish
  end
  # ミッションの変更
  def set_mission
    $player.mission = @val[0]
    success_run
    finish
  end
  # ガイドの変更
  def set_guide
    $player.guide = @val[0]
    success_run
    finish
  end
  # サブミッションの変更
  def set_sub_mission
    $player.active_mission(@val[0].to_i)
    success_run
    finish
  end
  # サブミッションのクリア
  def clear_mission
    $game_variables[10] = 0 if $game_variables[10].nil?
    $game_variables[10] += 1
    $player.clear_sub_mission[@val[0].to_i] = true
    clear_id = []
    $player.clear_sub_mission.each_with_index{|bool, idx| clear_id << idx if bool}
    success_run
    finish
  end
  # 称号の取得
  def trophy
    $player.trophy << @val[0].to_i
    success_run
    finish
  end
  # チャプターの更新
  def current_chapter
    if @start && !SceneManager.scene.subtitle_displaying?
      finish
    end
    if !@start
      $player.chapter = @val[0].to_i
      SceneManager.scene.display_subtitle
      success_run
    end
  end
  # オートセーブ
  def auto_save
    DataManager.save_game(0)
    success_run
    finish
  end
  # マップロゴカットインの表示許可の変更
  def enable_logo_cutin
    case @val[0]
    when 0
      $system.enable_logo_cutin = true
    when 1
      $system.enable_logo_cutin = false
    end
    success_run
    finish
  end
  # マップロゴカットインの表示（強制）
  def play_logo_cutin
    SceneManager.scene.spriteset.playing_logo_cutin = true
    success_run
    finish
  end
  # 装備の変更
  # --------------------------------------------------
  # 移動系
  # --------------------------------------------------
  # 拠点帰還
  # val[0]:フェードアウト(Integer)...0:フェードなし 1:フェードあり(黒) 2: フェードあり(白)
  # val[1]:フェードアウトフレーム数(Integer)
  # 注意！: 場所移動した後はイベントがリロードされるため、これ以降のコマンドは起動しない
  # 場所移動後にもイベントを実行したいときは、接触トリガーとスイッチを併用すること
  def hub_trancepose
    $system.remind_mode = false
    # 変数36、拠点マップ位置情報IDが設定されていない場合 #
    $game_variables[36] = 0 if $game_variables[36].nil?
    #----------転送時にBGMフェードアウト----------#
    if SceneManager.scene.root_id != Data_MapPos.map_id($game_variables[36])
      Audio.fadeout_bgm(:map, 20.0) rescue nil
      Audio.fadeout_bgm(:event, 20.0) rescue nil
    end
    #--------------------------------------------#
    SceneManager.scene.perform_trancepose(
      Data_MapPos.map_id($game_variables[36]),
      Data_MapPos.x($game_variables[36]),
      Data_MapPos.y($game_variables[36]),
      Data_MapPos.dir($game_variables[36]),
      @val[0],
      @val[1]
    )
    success_run
    finish
  end
  # 場所移動
  # val[0]:移動先マップID
  # val[1]:移動先X座標
  # val[2]:移動先Y座標
  # val[3]:移動後の向き
  # val[4]:フェードアウト(Integer)...0:フェードなし 1:フェードあり(黒) 2: フェードあり(白)
  # val[5]:フェードアウトフレーム数(Integer)
  # 注意！: 場所移動した後はイベントがリロードされるため、これ以降のコマンドは起動しない
  # 場所移動後にもイベントを実行したいときは、接触トリガーとスイッチを併用すること
  def trancepose
    SceneManager.scene.perform_trancepose(
      @val[0],
      @val[1]*Const::Scale,
      @val[2]*Const::Scale,
      @val[3],
      @val[4],
      @val[5]
    )
    success_run
    finish
  end
  # イベントの位置設定
  # val[0]: 移動対象(Integer)
  # val[1]: 移動先x座標(Integer)
  # val[2]: 移動先y座標(Integer)
  # val[3]: 移動にかける時間(Integer)
  # val[4]: ウェイトの有無(Integer) ...0:なし 1:あり
  # val[5]: 移動後の向き
  # val[6]: 絶対値か？
  # val[7]: 後退するか？（プレイヤー限定）
  def move_event
    case @val[6]
    when 0 ; absolute = false
    when 1 ; absolute = true
    end
    if @val[0] == 0
      if @start
        if @val[4].to_i == 0
          finish
        elsif !SceneManager.scene.moving?
          finish
          @input_enable = true
        end
      end
      if !@start
        case @val[7]
        when 0 ; back = false
        when 1 ; back = true
        end
        SceneManager.scene.move(@val[1].to_i*Const::Scale, @val[2].to_i*Const::Scale, @val[3].to_i, @val[5].to_i, absolute, back)
        success_run
        @input_enable = false if @val[4].to_i != 0
      end
    elsif @val[0] == 1
      if @start
        if @val[4].to_i == 0
          finish
        elsif !@page.header.moving?
          finish
          @input_enable = true
        end
      end
      if !@start
        @page.header.move(@val[1].to_i*Const::Scale, @val[2].to_i*Const::Scale, @val[3].to_i, @val[5].to_i, absolute)
        success_run
        @input_enable = false if @val[4].to_i != 0
      end
    else
      if @start
        if @val[4].to_i == 0
          finish
        elsif !@events[@val[0] - 2].moving?
          finish
          @input_enable = true
        end
      end
      if !@start
        @events.each{|event|
          event.move(@val[1].to_i*Const::Scale, @val[2].to_i*Const::Scale, @val[3].to_i, @val[5].to_i, absolute) if event.id == @val[0] - 2
        }
        success_run
        @input_enable = false if @val[4].to_i != 1
      end
    end
  end
  # マップのスクロール
  # val[0]: X移動量(Integer)
  # val[1]: Y移動量(Integer)
  # val[2]: 移動にかける時間(Integer)
  def scroll
    if @start && !SceneManager.scene.spriteset.scrolling?
      finish
      @input_enable = true
    end
    if !@start && !SceneManager.scene.spriteset.scrolling?
      SceneManager.scene.spriteset.scroll(@val[0].to_i, @val[1].to_i, @val[2].to_i)
      success_run
      @input_enable = false
    end
  end
  # マップスクロールのリセット
  # val[0]: リセットにかける時間(Integer) ... 1 ~ int
  def reset_scroll
    if @start && !SceneManager.scene.spriteset.scrolling?
      finish
      @input_enable = true
    end
    if !@start && !SceneManager.scene.spriteset.scrolling?
      SceneManager.scene.spriteset.reset_scroll(@val[0].to_i)
      success_run
      @input_enable = false
    end
  end
  # 移動ルートの設定
  # --------------------------------------------------
  # キャラクター系
  # --------------------------------------------------
  # 表情の変更
  # val[0]: 移動対象(Integer)
  # val[1]: 表情番号（Integer）
  def change_face
    if @val[0] == 0
      @page.header.set_direction = @val[1]
    else
      @events.each{|event|
        event.set_direction = @val[1] if event.id == @val[0] - 1
      }
    end
    success_run
    finish
  end
  # 可視状態の変更（プレイヤー）
  # val[0]: ON/OFF（0:true,1:false）
  def player_visible
    $player.visible = @val[0]
    success_run
    finish
  end
  # サイズの変更
  def change_scale
    SceneManager.scene.player_scale = @val[0]
    success_run
    finish
  end
  # 服装の変更
  def change_costume
    $player.costume = @val[0]
    success_run
    finish
  end
  # 可視状態の変更（イベント）
  # val[0]: ON/OFF（0:true,1:false）
  # val[1]: 移動対象(Integer)
  def event_visible
    if @val[1].nil? || @val[1] == 0
      @page.header.visible = @val[0]
    else
      @events.each{|event|
        event.visible = @val[0] if event.id == @val[1] - 1
      }
    end
    success_run
    finish
  end
  # 透明度の変更
  # val[0]: 対象(Integer)
  # val[1]: 透明度（Integer）
  # val[2]: 時間(Integer）
  # val[3]: ウェイトの有無(Integer) ...0:なし 1:あり
  def event_alpha
    if @val[0] == 0
      if @start
        if @val[3].to_i == 0
          finish
        elsif !@page.header.chg_alpha?
          finish
        end
      end
      if !@start
        @page.header.alpha(@val[1],@val[2])
        success_run
      end
    elsif @val[0] == 1
      if @start
        if @val[3].to_i == 0
          finish
        elsif !SceneManager.scene.spriteset.chg_alpha?
          finish
        end
      end
      if !@start
        SceneManager.scene.spriteset.alpha(@val[1],@val[2])
        success_run
      end
    else
      if @start
        if @val[3].to_i == 0
          finish
        elsif !@events[@val[0] - 2].chg_alpha?
          finish
        end
      end
      if !@start
        @events.each{|event| event.alpha(@val[1],@val[2]) if event.id == @val[0] - 2 }
        success_run
      end
    end
  end
  # 拡大縮小の変更
  # val[0]: 対象(Integer)
  # val[1]: 大きさ(Integer) ["バスト", "股上", "全身", "直接指定"]
  # val[2]: 直接指定(Integer)
  def event_scale
    if @val[0] == 0
      @page.header.scale(@val[1], @val[2])
    elsif @val[0] == 1
      SceneManager.scene.spriteset.scale(@val[1], @val[2])
    else
      @events.each{|event|
        event.scale(@val[1], @val[2]) if event.id == @val[0] - 2
      }
    end
    success_run
    finish
  end
  # --------------------------------------------------
  # 画面効果系
  # --------------------------------------------------
  # 画面のフェードアウト
  # val[0]: フェードアウトの色(Symbol) :black/:white
  # val[1]: フェードアウトにかかるフレーム数(Integer)
  def fadeout
    if @start && VEffect.fin_fade?
      finish
    end
    if !@start && !VEffect.in_fadeout?
      case @val[0]
      when 0 then VEffect.fadeout(:black, @val[1])# 黒
      when 1 then VEffect.fadeout(:white, @val[1])# 白
      else
        VEffect.fadeout(:black, @val[1])
      end
      success_run
    end
  end
  # 画面のフェードイン
  # val[0]: フェードインにかかるフレーム数(Integer)
  def fadein
    if @start && VEffect.fin_fade?
      finish
    end
    if !@start && !VEffect.in_fadein?
      VEffect.fadein(@val[0])
      success_run
    end
  end
  # 画面の色調変更
  # val[0]: カラーモード[String]
  # val[1]: 透明度[Integer]
  # val[2]: 色調変化にかかるフレーム数[Integer]
  # val[3]: ウェイトの有無[Integer] 0:ウェイトなし 1:ウェイトあり
  def change_hoe
    if @start
      if @val[3] == 0
        finish
      elsif !VEffect.changing_hoe?
        @input_enable = true
        finish
      end
    end
    if !@start
      @input_enable = false if @val[3].to_i == 1
      VEffect.change_hoe(@val[0].to_sym, @val[1].to_i, @val[2].to_i)
      success_run
    end
  end
  # 画面のフラッシュ
  # val[0]: フラッシュの早さ(Integer)
  # val[1]: フラッシュを行う時間(Integer)
  # val[2]: ウェイトの有無(Integer) 0:なし 1:あり
  def flash
    if @start && !VEffect.flashing?
      finish
      @input_enable = true
    end
    if !@start && !VEffect.flashing?
      VEffect.flash(@val[0].to_i, @val[1].to_i)
      success_run
      @val[2].to_i == 0 ? finish : @input_enable = false
    end
  end
  # 画面のシェイク
  # val[0]: x方向強さ(Integer)
  # val[1]: y方向強さ(Integer)
  # val[2]: シェイクを行う時間(Integer)
  # val[3]: ウェイトの有無(Integer)... 0:なし 1:あり
  # val[4]: 徐々に弱くする(Integer)... 0:なし 1:あり
  def shake
    if @start && !SceneManager.scene.spriteset.shaking?
      finish
      @input_enable = true
    end
    if !@start && !SceneManager.scene.spriteset.shaking?
      SceneManager.scene.spriteset.shake(@val[0].to_i, @val[1].to_i, @val[2].to_i, val[4].to_i)
      success_run
      @val[3].to_i == 0 ? finish : @input_enable = false
    end
  end
  # 昼夜の変更
  def ticktock
    case @val[1]
    when 0
      VEffect.change_hoe(:default, 0, 0)
      $system.time_for_map[@val[0]] = :day
    when 1
      VEffect.change_hoe(:night, 153, 0) if SceneManager.outside
      $system.time_for_map[@val[0]] = :night
    end
    SceneManager.scene.spriteset.get_background.time_set
    success_run
    finish
  end
  # ミニゲーム用成功／失敗表示
  def dislay_success
    if @start && !VEffect.success_displaying?
      finish
      @input_enable = true
    end
    if !@start && !VEffect.success_displaying?
      VEffect.minigame_success(@val[0] == 0)
      success_run
      @val[1] == 0 ? @input_enable = false : finish
    end
  end
  # --------------------------------------------------
  # ピクチャ系
  # --------------------------------------------------
  # ピクチャのロード
  # val[0]: ファイル名(String)
  def load_pic
    VEffect.load_picture(@val[0])
    success_run
    finish
  end
  # ピクチャの表示
  # val[0]: 表示までのフレーム数(Integer)
  # val[1]: 透明度(Integer:0~255(255で完全に不透明))
  def display_pic
    VEffect.show_picture(val[0], val[1])
    success_run
    finish
  end
  # ピクチャの非表示
  # val[0]: 非表示までのフレーム数(Integer)
  def hide_pic
    VEffect.hide_picture(val[0])
    success_run
    finish
  end
  # ピクチャの移動
  # val[0]: 移動先X座標(Integer)
  # val[1]: 移動先Y座標(Integer)
  # val[2]: 移動にかけるフレーム数(Integer)
  def move_pic
    VEffect.move_picture(val[0], val[1], val[2])
    success_run
    finish
  end
  # ピクチャの前後変更
  # val[0]: z軸(Integer)
  def z_pic
    VEffect.z_picture(val[0])
    success_run
    finish
  end
  # ピクチャの拡縮
  # val[0]: 拡大率(float)
  def scale_pic
    VEffect.scale_picture(val[0])
    success_run
    finish
  end
# ピクチャの回転
  # val[0]: 回転の角度(Integer:-360~360)
  # val[1]: 回転完了までにかけるフレーム数(Integer)
  def angle_pic
    VEffect.rotate_picture(val[0], val[1])
    success_run
    finish
  end
  # ピクチャの色調変更
  # val[0]: Rの値
  # val[1]: Gの値
  # val[2]: Bの値
  # ピクチャの消去
  def clear_pic
    # @dp.vanish
    VEffect.delete_picture
    success_run
    finish
  end
  # アイコンの表示
  # val[0]: フキダシアイコンのID（1:ikari,2:guchagucha,3:heart,4:onpu,5:kizuki,6:hatena,7:dokuro,
  #                             8:bikkuri,9:warai,10:aseri,11:guruguru,12:ase,13:chinmoku,14:denkyu)
  # val[1]: 表示位置(Integer) (0:このイベントの上, 1:プレイヤーの上, 2:座標を直接指定 3~:イベント指定)
  # val[2]: 表示時間の長さ(Symbol: :long/:normal/:short)
  # val[3]: 直接指定時のX座標
  # val[4]: 直接指定時のY座標
  # val[5]: 左右 0:左, 1:右
  def balloon
    if @val[1] == 0 # イベントの上
      if @page.header.image.nil?
        x = @page.header.sx
        y = @page.header.sy
      else
        x = @val[5] == 0 ? (event.sx - (@page.header.sprite.scale_w / 3)) : (event.sx + (@page.header.sprite.scale_w / 3))
        y = Const::AppHeight / 4 * @page.header.sprite.scale_y
      end
    elsif @val[1] == 1 # プレイヤーの上
      x = SceneManager.scene.spriteset.player.x
      y = SceneManager.scene.spriteset.player.y - SceneManager.scene.spriteset.player.image.height
    elsif @val[1] == 2 # 座標を直接指定
      x = @val[3]
      y = @val[4]
    else
      @events.each{|event|
        if event.id == @val[1] - 3
          if event.sprite.image.nil?
            x = event.sx
            y = event.sy
          else
            x = @val[5] == 0 ? (event.sx - (event.sprite.scale_w / 3)) : (event.sx + (event.sprite.scale_w / 3))
            y = event.sy + (240 * event.sprite.scale_y)
          end
          break
        end
      }
    end
    VEffect.show_balloon(@val[0], x, y, @val[2], @val[5])
    success_run
    finish
  end
  # エフェクトの表示
  # val[0]: エフェクトＩＤ(Symbol) e.g.Sprite_MapEffect
  # val[1]: ウェイトの有無(Integer) 0:ウェイトあり 1:ウェイト無し
  # val[2]: 表示位置(Integer) 0:このイベントの上 1:プレイヤーの上 2:画面中央 3:直接指定 4~:イベント指定
  # val[3]: 直接指定時X座標
  # val[4]: 直接指定時Y座標
  # val[5]: 回数(Integer)
  def char_effect
    if !@start
      if @val[2] == 0 # このイベントの上
        height = @page.header.sprite.image.nil? ? @page.header.height : @page.header.sprite.image.height
        x = @page.header.sprite.x
        y = @page.header.sprite.y# - height
      elsif @val[2] == 1 # プレイヤーの上
        x = SceneManager.scene.spriteset.player.x
        y = SceneManager.scene.spriteset.player.y - (SceneManager.scene.spriteset.player.image.height / 2)
      elsif @val[2] == 2 # 画面中央
        x = Const::AppWidth / 2
        y = Const::AppHeight / 2
      elsif @val[2] == 3 # 画面上座標を直接指定
        x = @val[3]
        y = @val[4]
      else
        @events.each{|event|
          if event.id == @val[2] - 4
            height = event.sprite.image.nil? ? event.height : event.sprite.image.height
            x = event.sprite.x
            y = event.sprite.y
            break
          end
        }
      end
      @val[5] = 1 if @val[5].nil?
      VEffect.uprise_effect(@val[0], x, y, 1, 0, @val[5])
      success_run
      @input_enable = false
      if @val[1] == 1
        finish
      end
    elsif @start && !VEffect.in_effect?
      finish
    end
  end
  # 天候エフェクトの表示
  # val[0]: 天候エフェクトＩＤ(Symbol)
  def weather_effect
    VEffect.uprise_weather(@val[0])
    success_run
    finish
  end
  # --------------------------------------------------
  # 音楽・効果音系
  # --------------------------------------------------
  # BGMの演奏
  # val[0]: key
  def play_bgm
    $audio.play_special_bgm(@val[0])
    success_run
    finish
  end
  # マップBGMの再生(再開)
  def play_map_bgm
    SceneManager.scene.play_map_bgm
    success_run
    finish
  end
  # BGMの変更可否の設定
  def changeable_bgm
    $system.changeable_bgm = @val[0]
    success_run
    finish
  end
  # BGMのフェードアウト
  # val[0]: 時間
  def fadeout_bgm
    case @val[1]
    when 0 ; type = :map
    when 1 ; type = :event
    else ; type = :map
    end
    Audio.fadeout_bgm(type, @val[0].to_i)
    success_run
    finish
  end
  # BGMの保存
  # BGMの再開
  # SEの演奏
  # val[0]: key
  def play_se
    Audio.play_se(:event, $game_directory + '/data/snd/se/' + @val[0].to_s + ".wav", nil)
    success_run
    finish
  end
  # SEの停止
  def stop_se
    Audio.stop_se
    success_run
    finish
  end
  # MEの演奏
  # val[0]: key
  def play_me
    Audio.play_me(:me, $game_directory + '/data/snd/se/' + @val[0].to_s + ".wav")
    success_run
    finish
  end
  # MEの停止
  def stop_me
    Audio.stop_me
    success_run
    finish
  end
  # --------------------------------------------------
  # シーン制御系
  # --------------------------------------------------
  # バトルの処理
  def battle_start
    if !@start
      scene = SceneManager.scene
      if scene.instance_of?(Scene_Map) # 戦闘を開始できるシーンか？
        scene.enemy_encount(@val[0].to_i)
        success_run
      end
    else
      unless BattleManager.win_or_lose?.nil?
        bool = BattleManager.win_or_lose?
        if bool
          start = @page.index + 1
          fin = @page.index + @val[1]
        else
          start = @page.index + @val[1] + 1
          fin = @page.index + @val[1] + @val[2]
        end
        jump = @val[1] + @val[2] + @page.index + 1
        @page.add_skip_label(start, fin, jump, bool)
        BattleManager.reset_win_or_lose
        finish
      end
    end
  end
  # 回想イベの処理
  def recollect_start
    $system.encount_enemies << @val[0].to_i
    $system.encount_enemies.uniq!
    DataManager.save_system
    SceneManager.scene.enemy_encount(@val[0].to_i,true)
    success_run
    finish
  end
  # エクストライベントの開始
  def extra_start
    $system.encount_enemies << "ex%02d" % @val[0]
    $system.encount_enemies.uniq!
    DataManager.save_system
    VEffect.extra_event(@val[0])
    success_run
    finish
  end
  # エクストラ回想へ移行
  def extra_recollect
    VEffect.extra_recollect
    success_run
    finish
  end
  # エクストライベントでの表情変化
  def extra_face
    VEffect.extra_face(@val[0])
    success_run
    finish
  end
  # エクストライベントでの着脱変化
  def extra_wear
    VEffect.extra_wear(@val[0])
    success_run
    finish
  end
  # エクストライベントの終了
  def extra_event_end
    VEffect.extra_event_end
    success_run
    finish
  end
  # ショップの管理
  # メニュー画面を開く
  def menu_open
    SceneManager.map_to(Scene_Menu)
    success_run
    finish
  end
  # セーブ画面を開く
  def save_open
    $shortcut_key = 4
    SceneManager.map_to(Scene_Menu)
    success_run
    finish
  end
  # ゲームオーバー
  # タイトル画面に戻す
  def return_title
    Audio.init
    SceneManager.clear
    SceneManager.goto(Scene_Title)
    success_run
    finish
  end
  # --------------------------------------------------
  # システム設定系
  # --------------------------------------------------
  # 戦闘BGMの変更...敵設定やマップに依存するため作成不要
  # セーブ禁止の変更
  # メニュー禁止の変更
  # val[0] 禁止のON/OFF（0:true,1:false）
  def menu_disabled
    $player.menu_disabled = @val[0].nil? ? false : @val[0]
    success_run
    finish
  end
  # ウィンドウカラーの変更
  # アクターのグラフィック変更
  # 乗り物のグラフィック変更
  # タイトル画面の変更
  # val[0] タイトル画面のID
  def change_title
    $system.title_bg = @val[0]
    DataManager.save_system
    success_run
    finish
  end
  # 禁止マップの設定
  # val[0] 禁止マップのルートID
  # val[1] 状態
  def ban_map
    case @val[1]
    when 0 ; $system.ban_map << @val[0]
    when 1 ; $system.ban_map.delete(@val[0])
    end
    success_run
    finish
  end
  # 制限マップの設定
  # val[0] 制限マップのルートID
  # val[1] 状態
  def limit_map
    case @val[1]
    when 0 ; $system.limit_map << @val[0]
    when 1 ; $system.limit_map.delete(@val[0])
    end
    success_run
    finish
  end
  # --------------------------------------------------
  # ムービー系
  # --------------------------------------------------
  # ムービーの再生
  # --------------------------------------------------
  # マップ系
  # --------------------------------------------------
  # UI開閉
  # val[0]:開く／閉じる (true,false)
  def ui_open_close
    if @start && !SceneManager.scene.action_ui_setup?
      finish
    end
    if !@start
      if @val[0]
        SceneManager.scene.uprise_ui_setup
      else
        SceneManager.scene.end_ui_setup
      end
      success_run
    end
  end
  # UI表示／非表示
  # val[0]:表示／非表示 (true,false)
  def ui_display
    SceneManager.scene.ui_visible(@val[0])
    success_run
    finish
  end
  # メッセージウィンドウ表示／非表示
  # val[0]:表示／非表示 (true,false)
  def mes_display
    SceneManager.scene.message_visible(@val[0])
    success_run
    finish
  end
  # マップ名表示の変更
  # val[0]:表示／非表示 (true,false)
  def visible_map_name
    SceneManager.scene.visible_map_name(@val[0])
    success_run
    finish
  end
  # タイルセットの変更
  # 戦闘背景の変更
  # 遠景の変更
  # 指定位置の情報取得
  # --------------------------------------------------
  # その他
  # --------------------------------------------------
  # 特殊イベント
  def unique_event
    Unique_Event.uprise_event_num(@val[0])
    success_run
    finish
  end
  # 特殊イベントの終了
  def unique_event_end
    Unique_Event.event_end(@val[0])
    success_run
    finish
  end
  # 敗北エンドの開放
  def defeat_end_open
    $system.encount_enemies << @val[0]
    $system.encount_enemies.uniq!
    DataManager.save_system
    success_run
    finish
  end
  # スクリプト
  def script
    eval(@val[0])
    success_run
    finish
  end
end
