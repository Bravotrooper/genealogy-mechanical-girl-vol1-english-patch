#-----------------------------------------------------
# class Window_Choices
# 選択肢の表示と処理を行うウィンドウ
#-----------------------------------------------------

class Window_Choices < Window_Selectable
  # 定数
  CHOICE_NUM = 3 # 選択肢の最大数
  BOX = [342, 67]
  # 初期化
  def initialize
    @box_xywh = [
      [0, 127, BOX[0], 127 + BOX[1]],
      [850-BOX[0], 127, 850, 127 + BOX[1]],
      [(850/2)-(BOX[0]/2), 0, (850/2)-(BOX[0]/2) + BOX[0], BOX[1]],
      # [(850/2)-(BOX[0]/2), 244, (850/2)-(BOX[0]/2) + BOX[0], 244 + BOX[1]]
    ]
    @bg_image = []
    # 選択肢２つ
    @bg_image[2] = Image.new(850, 322)
    @bg_image[2].box_fill(@box_xywh[0][0], @box_xywh[0][1], @box_xywh[0][2], @box_xywh[0][3], Const::BgColor)
    @bg_image[2].box_fill(@box_xywh[1][0], @box_xywh[1][1], @box_xywh[1][2], @box_xywh[1][3], Const::BgColor)
    # 選択肢３つ
    @bg_image[3] = Image.new(850, 322)
    @bg_image[3].box_fill(@box_xywh[0][0], @box_xywh[0][1], @box_xywh[0][2], @box_xywh[0][3], Const::BgColor)
    @bg_image[3].box_fill(@box_xywh[1][0], @box_xywh[1][1], @box_xywh[1][2], @box_xywh[1][3], Const::BgColor)
    @bg_image[3].box_fill(@box_xywh[2][0], @box_xywh[2][1], @box_xywh[2][2], @box_xywh[2][3], Const::BgColor)
    # # 選択肢４つ
    # @bg_image[4] = Image.new(850, 322)
    # @bg_image[4].box_fill(@box_xywh[0][0], @box_xywh[0][1], @box_xywh[0][2], @box_xywh[0][3], Const::BgColor)
    # @bg_image[4].box_fill(@box_xywh[1][0], @box_xywh[1][1], @box_xywh[1][2], @box_xywh[1][3], Const::BgColor)
    # @bg_image[4].box_fill(@box_xywh[2][0], @box_xywh[2][1], @box_xywh[2][2], @box_xywh[2][3], Const::BgColor)
    # @bg_image[4].box_fill(@box_xywh[3][0], @box_xywh[3][1], @box_xywh[3][2], @box_xywh[3][3], Const::BgColor)
    super(55 * Const::Scale, 160 * Const::Scale, @bg_image[2].width, @bg_image[2].height, true)
    create_cursor
    create_arrows
    clear_events
    @z = 110
    @message_window = nil # メッセージウィンドウ
    @length = 0
    self.visible = false
    clear_input_buffer
    deactive
    @index = nil
  end
  # 横に項目が並ぶときの空白の幅
  def spacing_x
    return 0
  end
  # 縦に項目が並ぶときの空白の幅
  def spacing_y
    return 0
  end
  # 項目数の最大値の取得
  def item_max
    return @list.nil? ? 0 : @list.size
  end
  # ウィンドウの背景用Imageの生成
  def create_background
    unless @bgsprite.instance_of?(Sprite_Base)
      @bgsprite = Sprite_Base.new(@x, @y)
      @bgsprite.z = 110
    end
  end
  # カーソルの再定義
  def create_cursor
    @cursor.dispose
    @cursor = nil
    @cursor = Sprite_Base.new(@x + @box_xywh[0][0] * Const::Scale, @y + @box_xywh[0][1] * Const::Scale)
    @cursor.image = Image.new(BOX[0], BOX[1])
    @cursor.image = Image_Message.new(BOX[0], BOX[1], :gotika)
    @cursor.image.default_size = 6
    @cursor.image.draw_text(3, 0, "p.d.creations")
    @cursor.image.draw_text(236, 61, "Riona's milking laboratory")
    @cursor.image.line(0, 6, 55, 6, C_WHITE)
    @cursor.image.line(56, 6, 60, 3, C_WHITE)
    @cursor.image.line(61, 3, 61+BOX[0], 3, C_WHITE)
    @cursor.image.line(0, 65, 228, 65, C_WHITE)
    @cursor.image.line(229, 65, 234, 60, C_WHITE)
    @cursor.image.line(235, 60, 236+BOX[0], 60, C_WHITE)
    @cursor.z = @bgsprite.z + 1
    @cursor.alpha = 0
  end
  # 矢印の作成
  def create_arrows
    @arrow_sprites = []
    @arrow_sprites[0] = Sprite_Base.new(@x + (@box_xywh[0][2] + 11) * Const::Scale, @y + (@box_xywh[0][1] + 8) * Const::Scale)
    @arrow_sprites[0].image = $arrow_images[:left]
    @arrow_sprites[1] = Sprite_Base.new(@x + (@box_xywh[1][0] - $arrow_images[:right].width + 5) * Const::Scale, @y + (@box_xywh[1][1] + 8) * Const::Scale)
    @arrow_sprites[1].image = $arrow_images[:right]
    @arrow_sprites[2] = Sprite_Base.new(((960/2)-($arrow_images[:up].width/2) + 8) * Const::Scale, @y + (@box_xywh[2][3] + 16) * Const::Scale)
    @arrow_sprites[2].image = $arrow_images[:up]
    # @arrow_sprites[3] = Sprite_Base.new(((960/2)-($arrow_images[:up].width/2) + 8) * Const::Scale, @y + (@box_xywh[3][1] - $arrow_images[:down].height + 8) * Const::Scale)
    # @arrow_sprites[3].image = $arrow_images[:down]
    @arrow_sprites.each_with_index{|spr, i|
      spr.center_x = spr.scale_w / 2
      spr.center_y = spr.scale_h / 2
      spr.scale_x = 0.8
      spr.scale_y = 0.8
      spr.z = @bgsprite.z + 1
    }
  end
  # # カーソルの矩形を取得
  # def cursor_rect
  #   return Rect.new(@x + @box_xywh[0][0], @y + @box_xywh[0][1], BOX[0], BOX[1])
  # end
  # カーソルの更新
  def update_cursor
    if @index.nil?
      @cursor.alpha = 0
      CHOICE_NUM.times{|n|
        @arrow_sprites[n].scale_x = 0.8
        @arrow_sprites[n].scale_y = 0.8
      }
    else
      @index = 0 if @index < 0
      @cursor.x = @x + @box_xywh[@index][0] * Const::Scale
      @cursor.y = @y + @box_xywh[@index][1] * Const::Scale
      @cursor.z = @bgsprite.z + 1
      @cursor.alpha = 255
      CHOICE_NUM.times{|n|
        if n == @index
          @arrow_sprites[n].scale_x = 1
          @arrow_sprites[n].scale_y = 1
        else
          @arrow_sprites[n].scale_x = 0.8
          @arrow_sprites[n].scale_y = 0.8
        end
      }
    end
  end
  # 直接選択
  def select(index)
    self.index = index if item_max - 1 >= index
    refresh
  end
  # カーソルを下に移動
  def cursor_down
    select(3)
  end
  # カーソルを上に移動
  def cursor_up
    select(2)
  end
  # カーソルを右に移動
  def cursor_right
    select(1)
  end
  # カーソルを左に移動
  def cursor_left
    select(0)
  end
  # カーソルを1ページ前に移動（無効化）
  def cursor_pageup
    return
  end
  # カーソルを1ページ後ろに移動（無効化）
  def cursor_pagedown
    return
  end
  # アクティブ状態
  def enable?(idx)
    return @index == idx
  end
  # ウィンドウの背景用Imageの変更
  def background_change(length, num=2)
    length = @length if length.nil?
    @length = length
    @bgsprite.image = @bg_image[num]
  end
  # メッセージウィンドウの設定
  def message_window=(window)
    if window.instance_of?(Window_Message)
      @message_window = window
    end
  end
  # 入力緩衝のクリア
  def clear_input_buffer
    @input_buffer = {duration: 0, buffering: false}
  end
  # イベント同期用変数の初期化
  def clear_events
    @skip_label = []
    @event_page = nil
    @ec = nil
  end
  # 入力処理が必要か？
  def need_input?
    !@skip_label.empty?
  end
  # 入力緩衝中か？
  def buffering?
    @input_buffer[:buffering]
  end
  # 動作中か？
  def busy?
    need_input? || buffering?
  end
  # 更新
  def update
    return unless active?
    if buffering?
      @input_buffer[:duration] -= 1
      if @input_buffer[:duration] <= 0
        clear_input_buffer
      end
    end
    super
    @cursor.draw
    item_max.times{|n| @arrow_sprites[n].draw}
  end
  # イベントコマンドから選択肢を追加する
  def add_choices(event_command, page)
    @skip_label = []
    @list = []
    @event_page = page
    @ec = event_command
    step_cancel = 0
    CHOICE_NUM.times{|n|
      if !@ec.val[n + 2].empty?
        @list.push(@ec.val[n + 2])
        @skip_label[n] = @ec.val[n + 7]
        step_cancel = @ec.val[n + 7] if @ec.val[6] == n + 1
      end
    }
    background_change(nil, item_max)
    @visible = true
    refresh
  end
  # 項目の描画（座標を直接指定）
  def draw_item(index, rect_x, rect_y)
    draw_text(@box_xywh[index][0], @box_xywh[index][1]+16, draw_text_color(index) + @list[index], BOX[0])
  end
  # 項目の色変更
  def draw_text_color(index)
    return enable?(index) ? "\\C[0]" : "\\C[9]"
  end
  # 決定ハンドラの呼び出し
  def process_ok
    if need_input?
      if @index.nil?
        Audio.play_buzzer
      else
        Audio.play_ok
        @input_buffer[:duration] = 2
        @input_buffer[:buffering] = true
        # イベントの処理
        start = @event_page.index + 1
        @index.times{|i| start += @skip_label[i]}
        fin = @event_page.index
        (@index + 1).times{|i| fin += @skip_label[i]}
        jump = @event_page.index + 1
        @skip_label.each{|num| jump += num}
        @event_page.add_skip_label(start, fin, jump, (start - @event_page.index) == 1)
        @event_page.focus_event.finish
        # イベントのクリア
        clear_events
        deactive
        self.visible = false
        @message_window.clear_message
        @message_window.deactive
        @index = nil
        update_cursor
      end
    end
  end
  # z座標の変更
  def z=(val)
    @z = val
    @bgsprite.z = @z
    @arrow_sprites.each_with_index{|spr, i|
      spr.z = @z + 1
    }
  end
  # ウィンドウの状態更新
  def update_stat
    super
    @arrow_sprites.each{|spr| spr.visible = @visible }
  end
  # 解放
  def dispose
    @bg_image.each{|img| img.dispose rescue nil}
    @bgsprite.dispose
    @font_sprite.image.dispose
    @font_sprite.vanish
    @bgsprite = nil
    @font_sprite = nil
    @cursor.dispose
    @cursor = nil
    @help_window = nil
    @handler = nil
    @message_window = nil
    @length = nil
    @skip_label = nil
    @event_page = nil
    @input_buffer = nil
  end
end
