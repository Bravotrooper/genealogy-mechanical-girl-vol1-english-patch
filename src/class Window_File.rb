#-----------------------------------------------------
# class Window_File
# ファイル操作ウィンドウを表示するウィンドウクラス。
# 2019.06.09 レベルの廃止、常にLv.1に
#-----------------------------------------------------

class Window_File < Window_Selectable
  # 行の高さ
  def line_height
    return 24
  end
  # 項目数の最大値の取得
  def item_max
    DataManager.savefile_max
  end
  # 全ての項目を描画（処理高速化のためウィンドウに収まらない項目は処理しない措置）
  def draw_all_items
    item_max.times{|i|
      rect = item_rect_for_text(i)
      draw_item(i, rect.x, rect.y) if -REVISE_VAL <= (rect.y - @oy) && (rect.y - @oy) <= @height
    }
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    rect_y -= 2
    load_header(index)
    if @header.nil?
      if index == 0
        draw_text(rect_x, rect_y, "\\C[3]AUTO", nil, :mplus)
        draw_text(rect_x + 120, rect_y, "\\C[3]NO DATA", nil, :mplus)
      else
        draw_text(rect_x, rect_y, sprintf("\\C[9]File:%d", index), nil, :mplus)
        draw_text(rect_x + 120, rect_y, "\\C[9]NO DATA", nil, :mplus)
      end
    else
      if index == 0
        draw_text(rect_x, rect_y, "\\C[3]AUTO", nil, :mplus)
        draw_text(rect_x + 120, rect_y, "\\C[3]" + chapter, nil, :mplus)
        draw_text(rect_x + 500, rect_y, "\\C[3]" + playtime, nil, :mplus)
      else
        draw_text(rect_x, rect_y, sprintf("File:%d", index), nil, :mplus)
        draw_text(rect_x + 120, rect_y, chapter, nil, :mplus)
        draw_text(rect_x + 500, rect_y, playtime, nil, :mplus)
      end
    end
  end
  # カーソルの更新
  def update_cursor
    super
  end
  # ヘッダーデータのロード
  def load_header(index)
    @header = DataManager.load_header(index)
  end
  # プレイ時間を取得
  def playtime
    if @header.nil?
      "00:00:00"
    else
      @header[:playtime_s]
    end
  end
  # 攻略中チャプターの取得
  def chapter
    if @header.nil?
      "PHASE:0　CHAPTER:0"
    else
      if @header[:chapter] == 0
        "PHASE:0　CHAPTER:0"
      elsif @header[:game_clear]
        "Game Clear"
      else
        chap = Data_Enemy.chapter(@header[:chapter] - 1)
        "PHASE:" + chap[0].to_s + "　CHAPTER:" + chap[1].to_s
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
  # カーソルを右に移動
  def cursor_right
    select(@index + page_row_max * col_max)
  end
  # カーソルを左に移動
  def cursor_left
    select(@index - page_row_max * col_max)
  end
end
