#-----------------------------------------------------
# class Window_RecMode
# 一般的なコマンド選択を行うウィンドウ。
# 縦表示。
#-----------------------------------------------------

class Window_RecMode < Window_Command
  # 初期化
  def initialize(x, y, width)
    super(x, y, width)
  end
  # 行の高さ
  def line_height
    return 19
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    text = index == @index ? "\\C[3]" + command_name(index) : command_name(index)
    draw_text(rect_x, rect_y-2, text, nil, :mplus)
  end
  # 選択を取得
  def id
    return index
  end
  # 選択中の画像を取得
  def item
    return @list[index][:key]
  end
  # モードを取得
  def get_mode
    return command_name(index)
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
end
