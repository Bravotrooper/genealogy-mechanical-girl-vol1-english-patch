#-----------------------------------------------------
# class Window_ExtraChapter
# エクストラ画面のチャプターを表示するウィンドウクラス。
#-----------------------------------------------------
class Window_ExtraChapter < Window_Chapter
  ChapSpaceX = 216
  ChapSpaceY = 168
  # オブジェクト初期化
  def initialize(x, y, width, height)
    super(x, y, width, height, "extra")
    load_nodata_img
  end
  # サムネイル画像データのパス
  def thumbnails_path
    return "data/img/menu/ex_enemies.pis"
  end
  # NODATA画像データの読み込み
  def load_nodata_img
    @nodata_img = Image.load($game_directory + "/data/img/menu/nodata.png")
  end
  # サムネイルのx,y座標の配列
  # 不規則な形をとるため座標メタ打ち
  # draw_itemのために配列化
  def bg_boxes_ary
    return  [
      [ChapSpaceX,ChapSpaceY],
      [ChapSpaceX+ChapWidth+ChapMarginX+1,ChapSpaceY],
      [ChapSpaceX+(ChapWidth+ChapMarginX)*2,ChapSpaceY],
      [ChapSpaceX,ChapSpaceY+83],
      [ChapSpaceX+ChapWidth+ChapMarginX+1,ChapSpaceY+83],
      [ChapSpaceX+(ChapWidth+ChapMarginX)*2,ChapSpaceY+83]
    ]
  end
  # 有効状態
  def enabled?(id)
    return $system.encount_enemies.include?("ex%02d" % id)
  end
  # アイテムリストの作成
  def make_item_list
    @itemlist = Data_Extra.all
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    if enabled?(index)
      @bg_sprites[index].image = @thumbnails[index]
      draw_text(@bg_boxes[index][0] + @x, @bg_boxes[index][1] + ChapHeight - 17 + @y, @itemlist[index][:play], nil, :gotika)
    else
      @bg_sprites[index].image = @nodata_img
    end
  end
  # 選択中のIDを取得
  def id
    return @index
  end
  # 選択中のデータを取得
  def data
    return @itemlist[@index]
  end
  # 更新
  def update
    @bgsprite.update
    @bgsprite.draw
    @bg_sprites.each_with_index{|spr, i|
      spr.update
      spr.draw
    }
    @font_sprite.update
    @font_sprite.draw
    if active?
      process_cursor_move
      process_handling
    end
    display_cursor
  end
  # 解放
  def dispose
    @bgsprite.dispose
    @bg_sprites.each{|spr|
      spr.dispose
      spr.vanish
    }
    @bgsprite.vanish
    @thumbnails.each{|thm| thm.dispose }
    @font_sprite.image.dispose
    @font_sprite.vanish
    @nodata_img.dispose
    @bgsprite = nil
    @bg_sprites = nil
    @thumbnails = nil
    @font_sprite = nil
    @nodata_img = nil
    @bg_boxes = nil
    @cursor.dispose
    @cursor = nil
    @help_window = nil
    @handler = nil
  end
  # カーソル動作
  # 不規則な形をとるためメタ打ち
  # カーソルを下に移動
  def cursor_down
    if @index + 3 < item_max
      select(@index + 3)
    else
      select(@index - 3)
    end
  end
  # カーソルを上に移動
  def cursor_up
    if @index - 3 >= 0
      select(@index - 3)
    else
      select(@index + 3)
    end
  end
  # カーソルを右に移動
  def cursor_right
    if @index + 1 < item_max
      select(@index + 1)
    else
      select(0)
    end
  end
  # カーソルを左に移動
  def cursor_left
    if @index > 0
      select(@index - 1)
    else
      select(item_max)
    end
  end
  # ヘルプウィンドウ更新メソッドの呼び出し
  def call_update_help
    if @help_window
      @help_window.set_chapter(enabled?(@index) ? [Data_Extra.chapter(id), Data_Extra.description(id).split("\n")] : nil)
    end
  end
end
