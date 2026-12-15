#-----------------------------------------------------
# class Window_RecState
# 一般的なコマンド選択を行うウィンドウ。
# 縦表示。
#-----------------------------------------------------

class Window_RecState < Window_Command
  # 初期化
  def initialize(x, y, width, height)
    @height = height
    init_state
    super(x, y, width)
  end
  # ウィンドウ高さの取得
  def window_height
    return @height
  end
  # ウィンドウの背景用Imageの生成
  def create_background
    @bgsprite = Sprite_Base.new(89*Const::Scale,@y+70)
    @bgsprite.image = Image.new(1,95)
    @bgsprite.image.line(0, 0, 0, 95, C_WHITE)
  end
  # オプション設定を参照して状態の初期設定
  def init_state
    @mode = "CG Viewing Mode"
    @state = {
      glasses: $system.enemy_glasses,
      socks: $system.enemy_socks,
      wear: $system.enemy_wear,
      pants: $system.enemy_pants
    }
  end
  # モードの設定
  def set_mode=(mode)
    @mode = mode
    refresh
  end
  # 行の高さ
  def line_height
    return 19
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    text = index == @index ? "\\C[3]" : "\\C[0]"
    case index
    when 0
      rect_y -= 6
      text = text + @mode + command_name(index)
    when 1, 2
      rect_y += line_height
      text = case @state[@list[index][:key]]
      when 0 ; text + command_name(index) + " \\C[0]On" + " \\C[1]Off"
      when 1 ; text + command_name(index) + " \\C[1]On" + " \\C[0]Off"
      end
    when 3, 4
      rect_y += line_height
      text = case @state[@list[index][:key]]
      when 0 ; text + command_name(index) + " \\C[0]Clad" + " \\C[1]Bare" + " \\C[1]Auto"
      when 1 ; text + command_name(index) + " \\C[1]Clad" + " \\C[0]Bare" + " \\C[1]Auto"
      when 2 ; text + command_name(index) + " \\C[1]Clad" + " Bare" + " \\C[0]Auto"
      end
    end
    draw_text(rect_x, rect_y, text, nil, :mplus)
  end
  # 状態を設定
  def set_state
    case index
    when 1
      if @state[:glasses] >= 1
        @state[:glasses] = 0
      else
        @state[:glasses] += 1
      end
    when 2
      if @state[:socks] >= 1
        @state[:socks] = 0
      else
        @state[:socks] += 1
      end
    when 3
      if @state[:wear] >= 2
        @state[:wear] = 0
      else
        @state[:wear] += 1
      end
    when 4
      if @state[:pants] >= 2
        @state[:pants] = 0
      else
        @state[:pants] += 1
      end
    end
    refresh
  end
  # 設定された状態を取得
  def item
    return @state
  end
  # カーソルを下に移動
  def cursor_down
    if row < row_max - 1
      select(@index + col_max)
    else
      select(0)
    end
    refresh
  end
  # カーソルを上に移動
  def cursor_up
    if row + 1 > 1
      select(@index - col_max)
    else
      select(item_max)
    end
    refresh
  end
  # カーソルのy座標を取得
  def cursor_y
    rect = item_rect_for_text(@index == 0 ? @index : @index + 1)
    return rect.y * Const::Scale + @font_sprite.y - cursor_padding
  end
end
