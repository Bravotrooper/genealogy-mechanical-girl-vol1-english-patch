#-----------------------------------------------------
# class Window_Tutorial
# タイトル画面のコマンドを作成するウィンドウクラス。
#-----------------------------------------------------

class Window_Tutorial < Window_Command
  # 行の高さ
  def line_height
    return 24
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    rect_y -= 2
    draw_text(rect_x, rect_y, command_name(index), nil, :mplus)
  end
end
