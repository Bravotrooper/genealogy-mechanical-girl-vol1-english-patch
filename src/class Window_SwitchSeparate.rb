#-----------------------------------------------------
# class Window_SwitchSeparate
# スイッチを個別に表示するウィンドウクラス（デバッグ用）。
#-----------------------------------------------------

class Window_SwitchSeparate < Window_Selectable
  # オブジェクト初期化
  def initialize
    @top = 0
    super(300, 0, 320, Const::AppHeight)
  end
  # スイッチリストを取得
  def switch_list=(list)
    @switch_list = list
  end
  # 表示するスイッチの始点を設定
  def top=(id)
    @top = id
  end
  # 選択されているアイテムの取得
  def item
    return @index + @top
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
    return 30
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    if @switch_list[index + @top].nil?
      if $game_switches[index + @top]
        draw_text(rect_x, rect_y, "\\C[3]" + sprintf("%05d", index + @top) + "：deactivate")
      else
        draw_text(rect_x, rect_y, "\\C[2]" + sprintf("%05d", index + @top) + "：deactivate")
      end
    else
      if $game_switches[index + @top]
        draw_text(rect_x, rect_y, "\\C[3]" + sprintf("%05d", index + @top) + "：" + @switch_list[index + @top])
      else
        draw_text(rect_x, rect_y, "\\C[2]" + sprintf("%05d", index + @top) + "：" + @switch_list[index + @top])
      end
    end
  end
  # カーソルを下に移動
  def cursor_down
    if row < row_max - 1
      select(@index + col_max)
    else
      select(0)
    end
  end
  # カーソルを上に移動
  def cursor_up
    if row + 1 > 1
      select(@index - col_max)
    else
      select(item_max)
    end
  end
end
