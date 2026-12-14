#-----------------------------------------------------
# class Window_Message
# メッセージを表示するウィンドウクラス。
#-----------------------------------------------------
class Window_Message < Window_Origin
  WindowHeight = 120
  NameWidth = 182
  NameHeight = 36
  NameWidthDeco = 16
  # オブジェクト生成
  def initialize
    @bg_image_message = Image.new(Const::AppWidth, WindowHeight)
    @bg_image_message.box_fill(0, 0, Const::AppWidth, WindowHeight, Const::BgColor)
    @bg_image_log = Image.new(Const::AppWidth, Const::AppHeight)
    @bg_image_log.box_fill(0, 0, Const::AppWidth, Const::AppHeight, [128, 0, 0, 0])
    # @bg_image_log.box_fill(0, Const::AppHeight, Const::AppWidth, Const::AppHeight + WindowHeight, [230, 0, 0, 0])
    super(0, Const::AppHeight - @bg_image_message.height * Const::Scale, 630, @bg_image_message.height * Const::Scale)
    variable_init
    @frame = 0 # 描画速度計算用フレーム
    @choice_window = nil # 選択ウィンドウ
    @z = 110
    @wait_frame = 0 # 自動送り時カウント用フレーム
    @uprise_event_id = nil # このメッセージウィンドウをアクティブにしたイベントのID
    create_name
    create_face
    create_input_waiter
    clear_input_buffer
    refresh
  end
  # 変数初期化
  def variable_init
    @message = ""
    @name = ""
    @size = 0 # 表示する文字数を格納
    @side = nil # 表示位置
    @type = :message # メッセージタイプ
    @wait_flg = false
  end
  # ウィンドウの背景用Imageの生成
  def create_background
    unless @bgsprite_message.instance_of?(Sprite_Base)
      # メッセージウィンドウ
      @bgsprite_message = Sprite_Base.new(x, y)
      @bgsprite_message.image = @bg_image_message
      @bgsprite_message.visible = true
      @bgsprite_message.z = @z
      # メッセージライン
      @mes_line = Sprite_Base.new(0, Const::AppHeight - bg_height)
      @mes_line.image = Image.new(630,120)
      @mes_line.image.line(0, 3, Const::AppWidth, 3, C_WHITE)
      @mes_line.x = -@mes_line.scale_w
      @mes_line.z = 120
      # ログウィンドウ
      @bgsprite_log = Sprite_Base.new(0, 0)
      @bgsprite_log.visible = false
      @bgsprite_log.image = @bg_image_log
      @bgsprite_log.z = @z
      # ネームウィンドウ
      @name_bg = Sprite_Base.new(0, Const::AppHeight - 210)
      @name_bg.image = Image.new(260, NameHeight)
      @name_bg.image.box_fill(0, 0, NameWidth, NameHeight, Const::BgColor)
      @name_bg.image.triangle_fill(NameWidth, 0, NameWidth, NameHeight, NameWidth + NameHeight, 0, Const::BgColor)
      @name_bg.image.triangle_fill(NameWidth + NameWidthDeco, NameHeight, NameWidth + NameWidthDeco * 2, NameHeight, NameWidth + NameWidthDeco + NameHeight, 0, Const::BgColor)
      @name_bg.image.triangle_fill(NameWidthDeco * 2 + NameWidth + 1, NameHeight, NameWidth + NameWidthDeco + 1 + NameHeight, 0, NameWidth + NameHeight + 1 + NameWidthDeco * 2, 0, Const::BgColor)
      @name_bg.visible = true
      @name_bg.z = @z
    else
      @bgsprite_message.z = @z
      @bgsprite_log.z = @z
      @name_bg.z = @z
    end
  end
  # 入力待機サインの作成
  def create_input_waiter
    @input_waiter = Sprite.new(616*Const::Scale,Const::AppHeight - 40,Image_Message.new(260, 80))
    @input_waiter.z = @z + 1
    @input_waiter.image.default_size = 14
    @input_waiter.image.draw_text(0, 0, "▼", nil, :mplus)
  end
  # メッセージラインへのアクセス
  def mes_line
    return @mes_line
  end
  # 顔グラフィックのX偏差
  def face_offset_x
    return 2
  end
  # 顔グラフィックのY偏差
  def face_offset_y
    return 9
  end
  # 名前表示用スプライトの作成
  def create_name
    @sprite_name.vanish if @sprite_name.instance_of?(Sprite_Base)
    @sprite_name = Sprite_Base.new(0, Const::AppHeight - 210)
    @sprite_name.image = Image_Message.new(NameWidth, NameHeight, :gotika)
    @sprite_name.z = @z + 1
  end
  # 顔グラフィック用スプライトの作成
  def create_face
    @sprite_face.vanish if @sprite_face.instance_of?(Sprite_Base)
    @sprite_face = Sprite_Base.new(@x + face_offset_x, @y + face_offset_y)
    @sprite_face.z = @z + 1
    @sprite_face.scale_x = 0.96
    @sprite_face.scale_y = 0.96
  end
  # 入力緩衝のクリア
  def clear_input_buffer
    @input_buffer = {duration: 0, buffering: false}
  end
  # ウィンドウフレームとの隙間x
  # def padding_x
  #   return 10
  # end
  # ウィンドウフレームとの隙間y
  def spacing_y
    return 6
  end
  # 文字の描画開始X座標
  def alignment_left_x
    return 50
  end
  # メッセージインタプリタの設定
  def interpreter=(interpreter)
    @interpreter = interpreter
  end
  # 選択ウィンドウの設定
  def choice_window=(window)
    @choice_window = window
    window.message_window = self
  end
  # メッセージの追加
  def add_message(str, name = "", face = nil, side = nil, type = :message)
    @wait_timing = []
    @wait_flg = false
    str = wait_timing(str) # ウェイトタイミング生成後、ウェイトメタを除いた文字列を返す
    if face.nil?
      @sprite_face.image = nil
    elsif face.instance_of?(Image)
      @sprite_face.image = face
    elsif face.instance_of?(String)
      begin
        @sprite_face.image = Image.load(face)
      rescue
        @sprite_face.image = nil
      end
    end
    if name == ""
      @sprite_name.image.clear
    elsif @name != name
      @sprite_name.image.clear
      @sprite_name.image.draw_text(alignment_left_x, spacing_y, name + "：")
    end
    @sprite_name.visible = true
    @name = name
    @size = 0
    @side = side
    @type = str == "" ? :clear : type
    @message = str
    Sprite_MessageLog.add_message(name,str)
  end
  # ウェイトタイミング生成
  def wait_timing(str)
    while str.include?('\w')
      @wait_timing << str.index('\w')
      str.slice!(@wait_timing[-1], 2)
    end
    return str
  end
  # メッセージのクリア
  def clear_message
    clear_text
    @message = ""
    @sprite_face.image.dispose if @sprite_face.image.instance_of?(Image)
    @sprite_face.image = nil
    @size = 0
    @wait_flg = false
    if @interpreter.is_a?(Scene_Recollect)
      @interpreter.load_data
    end
  end
  # メッセージを追加可能か？
  def can_add_message?
    return false if @message.nil?
    @message.empty? && @size == 0 && !@input_buffer[:buffering]
  end
  # 解放
  def dispose
    @bg_image_message.dispose
    @bg_image_log.dispose
    @bgsprite_message.image.dispose
    @bgsprite_log.image.dispose
    @font_sprite.image.dispose
    @name_bg.image.dispose
    @bgsprite_message.dispose
    @bgsprite_log.dispose
    @sprite_face.image.dispose if @sprite_face.image.instance_of?(Image)
    @sprite_face.dispose
    @sprite_name.image.dispose
    @sprite_name.dispose
    @input_waiter.image.dispose
    @bgsprite_message.vanish
    @bgsprite_log.vanish
    @name_bg.vanish
    @font_sprite.vanish
    @sprite_face.vanish
    @sprite_name.vanish
    @input_waiter.vanish
    @choice_window = nil
    @bg_image_message = nil
    @bg_image_log = nil
    @bgsprite_message = nil
    @bgsprite_log = nil
    @name_bg = nil
    @font_sprite = nil
    @sprite_face = nil
    @sprite_name = nil
    @bgsprite_message = nil
    @bgsprite_log = nil
    @input_waiter = nil
    @message = ""
  end
  # 解放されているか？
  def disposed?
    @bgsprite_message.vanished? && @bgsprite_log.vanished? && @font_sprite.vanished?
  end
  # 更新
  def update
    process_input if self.active?
    if !@message.empty?
      update_for_message
    elsif @input_buffer[:buffering]
      update_for_buffering
    end
    case @type
    when :message
      @bgsprite_message.update
      @bgsprite_message.draw
      @mes_line.draw
      @name_bg.update
      @name_bg.draw
      @sprite_face.update
      @sprite_name.draw
      @sprite_face.draw if !@sprite_face.image.nil?
    when :log
      if @message != ""
        @bgsprite_log.update
        @bgsprite_log.draw
      end
    end
    @font_sprite.update
    @font_sprite.draw
    update_input_waiter
  end
  # 拡大・縮小の更新
  def update_scale
    if @opening && !open?
      @bgsprite_message.scale_x += OC_SPEED
      @bgsprite_log.scale_x += OC_SPEED
      @bgsprite_message.scale_y += OC_SPEED
      @bgsprite_log.scale_y += OC_SPEED
      judge_scale
    elsif @closing && !close?
      @bgsprite_message.scale_x -= OC_SPEED
      @bgsprite_log.scale_x -= OC_SPEED
      @bgsprite_message.scale_y -= OC_SPEED
      @bgsprite_log.scale_y -= OC_SPEED
      judge_scale
    end
  end
  # アクティブにすると同時にアクティブにしたイベントのIDを保持（mapID,eventID,pageIDの配列）
  def uprise_event_ids=(id)
    @uprise_event_ids = id
  end
  # アクティブにしたイベントのIDへのアクセス
  def get_uprise_event_ids
    return @uprise_event_ids
  end
  def deactive
     @sprite_name.visible = false
    super
  end
  # 拡大率の判定
  def judge_scale
    if open?
      @opening = false
      @closing = false
      @bgsprite_message.scale_x = 1
      @bgsprite_log.scale_x = 1
      @bgsprite_message.scale_y = 1
      @bgsprite_log.scale_y = 1
    elsif close?
      @opening = false
      @closing = false
      @bgsprite_message.scale_x = 0
      @bgsprite_log.scale_x = 0
      @bgsprite_message.scale_y = 0
      @bgsprite_log.scale_y = 0
    end
  end
  # ウィンドウの状態更新
  def update_stat
    # @bgsprite_message.visible = @visible
    # @name_bg.visible = @visible
    # @bgsprite_log.visible = @visible
    # @font_sprite.visible = @visible
  end
  # メッセージ描画用更新
  def update_for_message
    update_frame
    @input_buffer[:buffering] = true
    @input_buffer[:duration] = 3
    self.visible = true
  end
  # メッセージ表示後の入力緩衝用更新
  def update_for_buffering
    @input_buffer[:duration] -= 1
    if @input_buffer[:duration] <= 0
      clear_input_buffer
    end
  end
  # アニメーション描画用フレームの更新
  def update_frame
    # 描画フラグ時
    if $system.message_speed == 4
      @size = @message.size
      clear_text
      draw_message
    end
    if @frame == 0 && @size != @message.size && !@wait_flg
      if !$system.auto_message && @wait_timing[0] == @size
        @wait_flg = true
        return
      end
      clear_text
      draw_message
      @size = [@size + 1, @message.size].min
    elsif @size == @message.size && $system.auto_message && !$log_window_flg && !choices_need_input? && BattleManager.phase != :release
      if @wait_frame > wait_duration
        @wait_frame = 0
        next_message
      else
        @wait_frame += 1
      end
    end
    if @frame > message_speed
      @frame = 0
    else
      @frame += 1
    end
  end
  # 選択肢ウィンドウが入力待ちか？（選択肢ウィンドウが定義されていない場合はfalseを返す）
  def choices_need_input?
    return false if @choice_window.nil?
    return @choice_window.need_input?
  end
  # 入力待機サインの更新
  def update_input_waiter
    return if @message.empty? || $system.auto_message || @size == 0
    case @side
    when :bottom
      @input_waiter.x = 616 * Const::Scale
      @input_waiter.y = Const::AppHeight - 40
    when :middle
      @input_waiter.x = Const::AppWidth - 100
      @input_waiter.y = Const::AppHeight / 2 + WindowHeight
    when :top
      @input_waiter.x = 616 * Const::Scale
      @input_waiter.y = WindowHeight
    end
    if @wait_flg || @size == @message.size
      @input_waiter.alpha = @input_waiter.alpha - 5
      @input_waiter.alpha = 255 if @input_waiter.alpha < 0
      @input_waiter.draw
    end
  end
  # 入力処理
  def process_input
    @side = :bottom if @side.nil?
    case @side
    when :bottom
      self.y = Const::AppHeight - WindowHeight * Const::Scale
    when :middle
      self.y = Const::AppHeight / 2
    when :top
      self.y = 0
    end
    if @interpreter.is_a?(Scene_Recollect) || @interpreter.is_a?(Scene_Battle)
      if Key.down?(:skip)
        if @size == @message.size
          next_message
        else
          @size = @message.size
          draw_message
        end
        return
      end
      return process_ok if Key.push?(:ok)
    else
      unless $log_window_flg
        if Key.down?(:skip)
          if @size == @message.size
            next_message if !@choice_window.need_input?
          else
            @size = @message.size
            draw_message
          end
          return
        end
        return process_ok if Key.push?(:ok)
      end
    end
  end
  # 決定ボタンの入力処理
  def process_ok
    if @size == @message.size
      next_message
    elsif @wait_flg
      @wait_timing.shift
      @wait_flg = false
    else
      if @wait_timing.empty?
        @size = @message.size
      else
        @size = @wait_timing[0] - 1
        @wait_flg = true
      end
      clear_text
      draw_message
    end
  end
  # 文字表示がすべて終了した後のメッセージ送り処理
  def next_message
    clear_message
    if @interpreter.is_a?(Event_Command)
      @interpreter.finish if @interpreter.command_name == :message
    end
  end
  # メッセージを描画
  def draw_message
    @side = :bottom if @side.nil?
    case @side
    when :bottom
      self.y = Const::AppHeight - WindowHeight * Const::Scale
    when :middle
      self.y = Const::AppHeight / 2
    when :top
      self.y = 0
    end
    if @sprite_face.image.instance_of?(Image)
      x = @sprite_face.image.width
    else
      x = 0
    end
    x += alignment_left_x
    message = @message[0..@size]
    # 文字列の末尾が\eに一致した時
    # 引数を含めてImage_Messageに送るよう@sizeを調整
    # "\C"などのメタ文字が指定された場合
    # "\\C"となり"\\"が一文字として認識される
    if message.match(/\\$/) # メタ文字直前
      draw_text(x, 0, @message[0..@size - 1]) if @size > 0
    elsif message.match(/\\\w$/) # メタ文字が認識された場合
      char = @message[[@size+1, @message.size].min .. -1]
      md = char.match(/^\[\d+\]/)
      @size += md[0].size if !md.nil?
      draw_text(x, 0, @message[0..@size])
    else
      draw_text(x, 0, @message[0..@size])
    end
  end
  # 文字の描画速度
  def message_speed
    case $system.message_speed
    when 1 then return 3
    when 2 then return 1
    when 3,4 then return 0
    else return 3
    end
  end
  # メッセージ自動送り時の待ちフレーム
  def wait_duration
    case $system.message_wait_speed
    when 1 then return 120
    when 2 then return 90
    when 3 then return 60
    when 4 then return 0
    else return 60
    end
  end
  # 文字の表示が完了しているか？
  def finish_draw_contents?
    return @size == message_size_full
  end
  def size?
    return @size
  end
  # オープン状態か？
  def open?
    @bgsprite_message.scale_x.round(ROUND_NUM) == 1 && @bgsprite_message.scale_y.round(ROUND_NUM) >= 1 && @bgsprite_log.scale_x.round(ROUND_NUM) == 1 && @bgsprite_log.scale_y.round(ROUND_NUM) >= 1
  end
  # クローズ状態か？
  def close?
    @bgsprite_message.scale_x.round(ROUND_NUM) == 0 && @bgsprite_message.scale_y.round(ROUND_NUM) == 0 && @bgsprite_log.scale_x.round(ROUND_NUM) == 0 && @bgsprite_log.scale_y.round(ROUND_NUM) == 0
  end
  # 動作中か？
  def busy?
    return !@message.empty?
  end
  # BGのxを取得
  def bg_x
    return @bgsprite_message.x
  end
  # BGのyを取得
  def bg_y
    return @bgsprite_message.y
  end
  # BGの横幅を取得
  def bg_width
    return @bgsprite_message.scale_w
  end
  # BGの縦幅を取得
  def bg_height
    return @bgsprite_message.scale_h
  end
  # nameのxを取得
  def name_x
    return @name_bg.x
  end
  # nameのyを取得
  def name_y
    return @name_bg.y
  end
  # nameの横幅を取得
  def name_width
    return @name_bg.scale_w
  end
  # nameの縦幅を取得
  def name_height
    return @name_bg.scale_h
  end
  # 起点のX座標を変更
  def x=(value)
    @x = value
    @bgsprite_message.x = @x
    @font_sprite.x = @bgsprite_message.x + spacing_x
    @sprite_face.x = @x + face_offset_x
  end
  # 起点のY座標を変更
  def y=(value)
    @y = value
    @bgsprite_message.y = @y
    @font_sprite.y = @bgsprite_message.y + spacing_y
    @sprite_face.y = @y + face_offset_y
  end
  # Z座標を変更
  def z=(value)
    @z = value
    @bgsprite_message.z = @z
    @font_sprite.z = @z
    @sprite_face.z = @z + 1
  end
  # nameのX座標を変更
  def name_x=(value)
    @name_bg.x = value
  end
  # nameのY座標を変更
  def name_y=(value)
    @name_bg.y = value
  end
  # 可視状態の変更
  def visible=(bool)
    @visible = bool
    @bgsprite_message.visible = bool
    @mes_line.visible = bool
    @name_bg.visible = bool
    @bgsprite_log.visible = bool
    @sprite_name.visible = bool
    @font_sprite.visible = bool
    @sprite_face.visible = bool
  end
  # 表示する文字の総数
  def message_size_full
    return @message.size
  end
  # リフレッシュ
  # ウィンドウプロパティを更新した時に使用
  def refresh
    super
    create_face
  end
end
