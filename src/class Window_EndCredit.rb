#-----------------------------------------------------
# class Window_EndCredit
# エンドクレジット画面の文章を表示するウィンドウクラス。
#-----------------------------------------------------

class Window_EndCredit < Window_Selectable
  STARTING_RATE = 100
  REFRESH_RATE = 102
  FS_MARGIN = 30
  # オブジェクト初期化
  def initialize(x, y, width, height)
    @itemlist = []
    @start_flg = true
    @start_rate = STARTING_RATE
    @end_flg = false
    @refresh_rate = REFRESH_RATE
    @fs = false
    @fs_margin = FS_MARGIN
    super
    make_item_list
    @z = 100
  end
  # 行の高さ
  def line_height
    return 25
  end
  # 項目数の最大値の取得
  def item_max
    return @itemlist.size
  end
  # アイテムリストの作成
  def make_item_list
    f = File.open($game_directory + '/data/bin/credit/writes')
    writing = f.read
    @itemlist = writing.split(/\n/)
    f.close
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    if @itemlist[index] == "#end#"
      @end_flg = true
    else
    draw_text(rect_x, rect_y, @itemlist[index])
  end
  end
  # ウィンドウの状態更新
  def update_stat
    super
    @cursor.visible = false
  end
  # 更新
  def update
    if @start_flg
      @start_rate -= 1
      if @start_rate <= 0
        @start_flg = false
      end
      return
    end
    unless @end_flg
      if @refresh_rate < 0
        if !@fs
          @fs = true
          VEffect.fadeout(:black, 60)
        end
        if @fs && !VEffect.in_fadeout?
          if @fs_margin > 0
            if Key.down?(:skip)
              @fs_margin -= 10
            else
              @fs_margin -= 1
            end
            return
          end
          @fs = false
          @index += 13
          @refresh_rate = REFRESH_RATE
          @fs_margin = FS_MARGIN
          self.oy = self.oy + 380
          VEffect.fadein(1)
        end
      else
        if Key.down?(:skip)
          @refresh_rate -= 20
        else
          @refresh_rate -= 1
        end
      end
    else
      process_handling
    end
    super
  end
  # 全ての項目を描画（処理高速化のためウィンドウに収まらない項目は処理しない措置）
  def draw_all_items
    item_max.times{|i|
      rect = item_rect_for_text(i)
      draw_item(i, rect.x, rect.y) if -REVISE_VAL <= (rect.y - @oy) && (rect.y - @oy) <= 380
    }
  end
  # OKキー無効化
  def process_ok
    call_handler(:return)
  end
end
