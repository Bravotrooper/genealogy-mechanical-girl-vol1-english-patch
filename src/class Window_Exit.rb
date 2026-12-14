#-----------------------------------------------------
# class Window_Exit
# メニュー画面のエグジット画面を表示するウィンドウクラス。
#-----------------------------------------------------

class Window_Exit < Window_Command
  # 行の高さ
  def line_height
    return 24
  end
  # ウィンドウ高さの取得
  def window_height
    return 327
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    rect_y -= 2
    draw_text(0, rect_y, command_name(index), @width, :mplus)
  end
end
