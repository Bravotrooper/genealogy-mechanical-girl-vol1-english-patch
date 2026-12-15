#-----------------------------------------------------
# class Window_Mode
# メニュー画面の難易度設定を表示するウィンドウクラス。
#-----------------------------------------------------

class Window_Mode < Window_Selectable
  # 定数
  Currently = "Currently Set" # 設定されている難易度を示すための文字列
  # 行の高さ
  def line_height
    return 24
  end
  # 項目数の最大値の取得
  def item_max
    return difficulties.size
  end
  # 難易度の表示配列
  def difficulties
    return $system.difficulties
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    rect_y -= 2
    if index == $system.game_level
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]" + difficulties[index], nil, :mplus)
      else
        draw_text(rect_x, rect_y, difficulties[index],nil,:mplus)
      end
      alignment_x = 0
      font = Fonts.get(line_height)
      difficulties.each{|mode|
        alignment_x = [font.get_width(mode), alignment_x].max
      }
      draw_text(@font_sprite.image.width - alignment_x, rect_y, sprintf("\\C[3]%s", Currently),nil,:mplus)
    else
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]" + difficulties[index], nil, :mplus)
      else
        draw_text(rect_x, rect_y, difficulties[index],nil,:mplus)
      end
    end
  end
  # 決定ハンドラの呼び出し
  def process_ok
    $system.game_level = index
    # 逐次保存
    DataManager.save_system
    super
    refresh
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
  # ヘルプウィンドウの更新
  def update_help
    case index
    when 0; @help_window.set_text("The standard difficulty.\nIt's set on the harder side.")
    when 1; @help_window.set_text("A setting for those who found NORMAL difficult.\nIt makes clearing the game relatively easy.")
    when 2; @help_window.set_text("A setting for those who found even EASY difficult.")
    end
  end
end
