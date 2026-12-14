#-----------------------------------------------------
# class Window_SwitchSection
# スイッチを30区切りで表示するウィンドウクラス（デバッグ用）。
#-----------------------------------------------------

class Window_SwitchSection < Window_Selectable
  # オブジェクト初期化
  def initialize
    super(0, 0, 140, Const::AppHeight-3)
  end
  # 選択されているアイテムの取得
  def item
    return @index * 20
  end
  # 行の高さ
  def line_height
    return 20
  end
  # 桁数の取得
  def col_max
    return 1
  end
  # 項目数の最大値の取得
  def item_max
    return 400
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    n = index * 20
    draw_text(rect_x, rect_y, sprintf("[%04d-%04d]", n, n+19))
  end
  # 個別スイッチリストウィンドウの取得
  def separate=(separate)
    @separate_window = separate
  end
  # カーソルを下に移動
  def cursor_down
    if row < row_max - 1
      select(@index + col_max)
    else
      select(0)
    end
    update_separate
  end
  # カーソルを上に移動
  def cursor_up
    if row + 1 > 1
      select(@index - col_max)
    else
      select(item_max)
    end
    update_separate
  end
  def update_separate
    @separate_window.top = item
    @separate_window.refresh
  end
end
