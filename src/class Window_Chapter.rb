#-----------------------------------------------------
# class Window_Chapter
# ギャラリー・メニュー画面のチャプターを表示するウィンドウクラス。
#-----------------------------------------------------

class Window_Chapter < Window_Selectable
  ChapWidth = 140
  ChapHeight = 79
  ChapMarginX = 55
  FrameMargin = 4
  # オブジェクト初期化
  def initialize(x, y, width, height, scene)
    @itemlist = []
    @scene = scene
    @dp_hint = false
    super
    load_images
    create_font
    make_item_list
  end
  # 行の高さ
  def line_height
    return 20
  end
  # サムネイル画像データのパス
  def thumbnails_path
    return "data/img/menu/enemies.pis"
  end
  # サムネイル・カーソル画像のロード
  def load_images
    @thumbnails = Pis.load(thumbnails_path)
    chap_num = dummy_chap_trance?($player.chapter)
    #例外チャプターの処理
    Data_Enemy.exp_chapter.each{|ec| chap_num = ec[1] if ec[0] == chap_num}
    # カーソルの再定義 ----------------------------#
    @cursor.dispose
    @cursor = nil
    @cursor = Sprite_Pis.new(
      "data/img/menu/gallery_frame.pis",
      (@bg_boxes[[0, chap_num-1].max][0] + @x - FrameMargin) * Const::Scale-3,
      (@bg_boxes[[0, chap_num-1].max][1] + @y - FrameMargin) * Const::Scale-3
    )
    @cursor.z = 1
    @cursor.scale_x = 1.38
    @cursor.scale_y = 1.38
  end
  # 文字描画用フォントクラスとイメージオブジェクトの生成
  def create_font
    return if @font_sprite.is_a?(Sprite)
    @font_sprite = Sprite.new(0,0,
      Image_Message.new(Const::AppWidth, Const::AppHeight, :gotika)
    )
    @font_sprite.center_x = 0
    @font_sprite.center_y = 0
    @font_sprite.scale_x = Const::Scale
    @font_sprite.scale_y = Const::Scale
    @font_sprite.image.default_size = line_height
  end
  # サムネイルのx,y座標の配列
  # 不規則な形をとるため座標メタ打ち
  # draw_itemのために配列化
  def bg_boxes_ary
    return  [
      [0,30],
      [ChapWidth+ChapMarginX+1,30],[ChapWidth+ChapMarginX+1,206],
      [(ChapWidth+ChapMarginX)*2,30],[(ChapWidth+ChapMarginX)*2,125],[(ChapWidth+ChapMarginX)*2,206],[(ChapWidth+ChapMarginX)*2,287],[(ChapWidth+ChapMarginX)*2,382],
      [(ChapWidth+ChapMarginX)*3,30],[(ChapWidth+ChapMarginX)*3,179],[(ChapWidth+ChapMarginX)*3,329],
      [(ChapWidth+ChapMarginX)*4,30],[(ChapWidth+ChapMarginX)*4,147],[(ChapWidth+ChapMarginX)*4,266],[(ChapWidth+ChapMarginX)*4,382]
    ]
  end
  # バッドエンドルートフォーカス時のモヤ濃度
  def haze_brightness
    return  [
      0,
      0,19,
      0,38,38,38,76,
      0,57,114,
      0,19,95,133
    ]
  end
  # ダミーチャプターのID変換
  def dummy_chap_trance?(chap)
    case chap
    when 16; return 4
    when 17; return 9
    end
    return chap
  end
  # ウィンドウの背景用Imageの生成
  def create_background
    return if !@bgsprite.nil?
    # 背景スプライト ---------------------#
    @bgsprite = Sprite_Pis.new("data/img/menu/" + @scene + "_bg.pis", 0, 0)
    @bgsprite.z = -10
    # ヒントスプライト ---------------------#
    @hint_sprite = Sprite_Pis.new("data/img/menu/phase_hint.pis", 0, 0)
    @hint_sprite.z = -5
    # サムネイルスプライト ---------------------#
    @bg_boxes = bg_boxes_ary
    @bg_sprites = []
    @bg_boxes.each_with_index{|box, i|
      @bg_sprites[i] = Sprite_Base.new((box[0] + @x) * Const::Scale, (box[1] + @y) * Const::Scale)
      @bg_sprites[i].z = -1
    }
    # モヤスプライト ---------------------#
    @sprite_haze = Sprite_Pis.new('data/img/battle/damage_haze.pis', 0, 0)
    @sprite_haze.scale_x = Const::Scale * 2
    @sprite_haze.scale_y = Const::Scale * 2
    @sprite_haze.alpha = 0
    @sprite_haze.z = 95
  end
  # 項目数の最大値の取得
  def item_max
    return [@itemlist.size, 1].max
  end
  # 有効状態
  def enabled?(chapter_id)
    return $system.encount_enemies.include?(chapter_id)
  end
  # アイテムリストの作成
  def make_item_list
    @itemlist = []
    @bg_boxes.size.times{|i| @itemlist << Data_Enemy.play(i) rescue nil}
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    if enabled?(index)
      @bg_sprites[index].image = @thumbnails[index]
      draw_text(@bg_boxes[index][0] + @x, @bg_boxes[index][1] + ChapHeight - 17 + @y, @itemlist[index], nil, :gotika)
    end
  end
  # 選択中のIDを取得
  def id
    return @index
  end
  # リフレッシュ
  def refresh
    make_item_list
    super
  end
  # 更新
  def update
    @bgsprite.update
    @bgsprite.draw
    if @dp_hint
      @hint_sprite.update
      @hint_sprite.draw
    end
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
    @sprite_haze.update
    @sprite_haze.draw
  end
  # 解放
  def dispose
    @bgsprite.dispose
    @hint_sprite.dispose
    @bg_sprites.each{|spr|
      spr.dispose
      spr.vanish
    }
    @sprite_haze.dispose
    @bgsprite.vanish
    @hint_sprite.vanish
    @thumbnails.each{|thm| thm.dispose }
    @font_sprite.image.dispose
    @font_sprite.vanish
    @sprite_haze.vanish
    @bgsprite = nil
    @hint_sprite = nil
    @bg_sprites = nil
    @thumbnails = nil
    @font_sprite = nil
    @sprite_haze = nil
    @bg_boxes = nil
    @cursor.dispose
    @cursor = nil
    @help_window = nil
    @handler = nil
  end
  # ヒントの表示切り替え
  def chg_dp_hint
    @dp_hint ^= true
    if @dp_hint
      Audio.play_ok
    else
      Audio.play_cancel
    end
  end
  # カーソル動作
  # 不規則な形をとるためメタ打ち
  # カーソルを下に移動
  def cursor_down
    case @index
    when 0 ; return
    when 1 ; select(2)
    when 2 ; select(1)
    when 3 ; select(4)
    when 4 ; select(5)
    when 5 ; select(6)
    when 6 ; select(7)
    when 7 ; select(3)
    when 8 ; select(9)
    when 9 ; select(10)
    when 10 ; select(8)
    when 11 ; select(12)
    when 12 ; select(13)
    when 13 ; select(14)
    when 14 ; select(11)
    end
  end
  # カーソルを上に移動
  def cursor_up
    case @index
    when 0 ; return
    when 1 ; select(2)
    when 2 ; select(1)
    when 3 ; select(7)
    when 4 ; select(3)
    when 5 ; select(4)
    when 6 ; select(5)
    when 7 ; select(6)
    when 8 ; select(10)
    when 9 ; select(8)
    when 10 ; select(9)
    when 11 ; select(14)
    when 12 ; select(11)
    when 13 ; select(12)
    when 14 ; select(13)
    end
  end
  # カーソルを右に移動
  def cursor_right
    case @index
    when 0 ; select(1)
    when 1 ; select(3)
    when 2 ; select(5)
    when 3 ; select(8)
    when 4 ; select(9)
    when 5 ; select(9)
    when 6 ; select(9)
    when 7 ; select(10)
    when 8 ; select(11)
    when 9 ; select(12)
    when 10 ; select(14)
    when 11 ; select(0)
    when 12 ; select(0)
    when 13 ; select(0)
    when 14 ; select(0)
    end
  end
  # カーソルを左に移動
  def cursor_left
    case @index
    when 0 ; select(11)
    when 1 ; select(0)
    when 2 ; select(0)
    when 3 ; select(1)
    when 4 ; select(2)
    when 5 ; select(2)
    when 6 ; select(2)
    when 7 ; select(2)
    when 8 ; select(3)
    when 9 ; select(5)
    when 10 ; select(7)
    when 11 ; select(8)
    when 12 ; select(9)
    when 13 ; select(9)
    when 14 ; select(10)
    end
  end
  # カーソルを1ページ前に移動（ダミー）
  def cursor_pageup
  end
  # カーソルを1ページ後ろに移動（ダミー）
  def cursor_pagedown
  end
  # カーソルの更新
  def update_cursor
    return if @scene == "phase"
    @cursor.x = (@bg_boxes[@index][0] + @x - FrameMargin) * Const::Scale - 3
    @cursor.y = (@bg_boxes[@index][1] + @y - FrameMargin) * Const::Scale - 3
    # カーソルフォーカス位置に併せてモヤ濃度変更
    @sprite_haze.alpha = haze_brightness[@index]
  end
  # カーソル表示処理
  def display_cursor
    if @cursor.alpha <= 0
      @cursor.alpha = 255
    else
      @cursor.alpha -= 5
    end
    @cursor.update
    @cursor.draw
  end
  # 可視状態の変更
  def visible=(bool)
    super
    @hint_sprite.visible = bool
    @bg_sprites.each{|spr| spr.visible = bool }
    @cursor.visible = bool
  end
  # ヘルプウィンドウ更新メソッドの呼び出し
  def call_update_help
    if @help_window
      @help_window.set_chapter(enabled?(@index) ? [Data_Enemy.chapter(id), Data_Enemy.description(id).split("\n")] : nil)
    end
  end
end
