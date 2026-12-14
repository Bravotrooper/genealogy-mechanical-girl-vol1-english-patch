#-----------------------------------------------------
# Spriteset_MapBack
# マップ背景の管理を行うスプライトセットクラス。
# pisファイルを読み込み、マップ背景および情報を読み込む。
# ====================================================
# pisファイルのフォーマット
# 1: マップ背景(最下レイヤー)
# 2: 可変オブジェクト(プレイヤーの位置によってZが変化)
# 3: マップ近景(最上レイヤー)
# 4: 昼オブジェクト
# 5: 夜オブジェクト
# 6: 通行可能エリア
# 7: 優先度変更エリア
#-----------------------------------------------------

class Spriteset_MapBack
  attr_accessor :priority_switch
  # オブジェクト生成
  def initialize(map_id)
    @map_id = map_id
    @root_id = map_id
    @x = 0
    @y = 0
    @ox = 0
    @oy = 0
    @visible = true
    @priority_switch = false
    create_sprites
    load_map
  end
  # スプライトの生成
  def create_sprites
    @sprites = {}
    @sprites[:back] = Sprite_Base.new(0, 0)
    @sprites[:back].z = 0
#     @sprites[:mid] = Sprite_Base.new(0, 0)
#     @sprites[:mid].z = 40
#     @sprites[:top] = Sprite_Base.new(0, 0)
#     @sprites[:top].z = 70
#     @sprites[:time] = Sprite_Base.new(0, 0)
#     @sprites[:time].z = 49
  end
  # マップ画像のロード
  def load_map
    images = Pis.load($game_directory + '/data/img/map/%03d.pis' % @map_id)
    width = images.first.width
    height = images.first.height
#     images.each{|image|
#       # 画像のサイズチェック
#       if width != image.width || height != image.height
#         raise "SizeError in %03d.pis" % @map_id
#       end
#     }
    @sprites[:back].image = images[0]
#     @sprites[:mid].image = images[1]
#     @sprites[:top].image = images[2]
#     @image_day = {day: images[3], night: images[4]}
#     @passage = images[-2]
#     @priority = images[-1]
  end
  # マップの幅
  def width
    return @passage.width
  end
  # マップの高さ
  def height
    return @passage.height
  end
  # X座標の参照
  def x
    @x
  end
  # X座標の変更
  def x=(value)
    @x = value
  end
  # Y座標の参照
  def y
    @y
  end
  # Y座標の変更
  def y=(value)
    @y = value
  end
  # 表示偏差Xの参照
  def ox
    @ox
  end
  # 表示偏差Xの変更
  def ox=(value)
    @ox = value
  end
  # 表示偏差Yの参照
  def oy
    @oy
  end
  # 表示偏差Yの変更
  def oy=(value)
    @oy = value
  end
  # 表示偏差のリセット
  def reset_oxy
    @ox = 0
    @oy = 0
  end
  # 実際に描画するかを変更
  def visible=(bool)
    @visible = bool
  end
  # 時間帯による画像の変更
  def time_set(key = nil)
    @root_id = key if !key.nil?
    $system.time_for_map[@root_id] = :day if $system.time_for_map[@root_id].nil?
    time = $system.time_for_map[@root_id]
    return if !time.is_a?(Symbol)
    @sprites[:time].image = @image_day[time]
  end
  # x方向にスクロール可能か？
  def can_scroll_x?(x = 0)
    @x - x <= 0 && @x - x > - (width - Const::AppWidth)
  end
  # y方向にスクロール可能か？
  def can_scroll_y?(y = 0)
    @y - y <= 0 && @y - y >= - (height - Const::AppHeight)
  end
  # スクロール
  def scroll(args)
    if can_scroll_x?(args[0])
      @x -= args[0]
      @x = [[0, @x].min, Const::AppWidth - width].max
    end
    if can_scroll_y?(args[1])
      @y -= args[1]
      @y = [[0, @y].min, Const::AppHeight - height].max
    end
  end
  # 左上が指定した座標になるように画面を移動
  def trancefer_topleft(x, y)
    @x = [[0, -x].min, Const::AppWidth - width].max
    @y = [[0, -y].min, Const::AppHeight - height].max
  end
  # 中心が指定した座標になるように画面を移動
  def trancefer_center(x, y)
    x_topleft = x - Const::AppWidth / 2
    y_topleft = y - Const::AppHeight / 2
    trancefer_topleft(x_topleft, y_topleft)
  end
  # プレイヤーが中心になるように画面を移動
  def centering_for_player(player)
    x = $player.x
    y = $player.y
    trancefer_center(x, y)
  end
  # 通行可能エリアの参照
  def passage
    return true
  end
  # 通行可能エリアの色
  def passable_color
    return C_RED
  end
  # 指定した座標が通行可能か？
  def passable?(x, y)
    return true
  end
  # イベントを含んだ通行可能判定
  def passable_with_event?(event, x, y)
    passable?(x, y) && event.passable?(x, y)
  end
  # イベントラッパーを含んだ通行可能判定
  def passable_with_events?(events, x, y)
    events.each{|event|
      return false unless event.passable?(x, y, self)
    }
    passable?(x, y)
  end
  # [WIP]通行可能色の許容誤差
  def passable_offset
    return 20
  end
  # 優先度変更エリアの参照
  def priority_area
    @priority
  end
  # 優先度変更エリアの色
  def priority_color
    return C_GREEN
  end
  # プレイヤー座標と移動量から、イベント込みで通行可能状態を返す
  def collision_determine_with_events(player, events, ox, oy, walking_speed = 0)
    dx = $player.x + ox
    dy = $player.y - oy
    return :passable if passable_with_events?(events, dx, dy)
    return :slide_dx if passable_with_events?(events, dx, dy + walking_speed) && oy == 0
    return :slide_ux if passable_with_events?(events, dx, dy - walking_speed) && oy == 0
    return :slide_ly if passable_with_events?(events, dx + 3.75, dy) && ox == 0
    return :slide_ry if passable_with_events?(events, dx + walking_speed, dy + walking_speed) && ox == 0
    return :slide_lx if passable_with_events?(events, dx + walking_speed, dy + walking_speed) && ox > 0
    return :slide_dy if passable_with_events?(events, dx + 3.75, dy + walking_speed * 3) && ox < 0
    return :slide_uy if passable_with_events?(events, dx - 3.75, dy) && ox == 0
    return :slide_rx if passable_with_events?(events, dx - 3.75, dy - walking_speed * 2) && ox != 0
    return :slide_uxy if passable_with_events?(events, dx - walking_speed * 2, dy) && ox == 0
    return :slide_dxy if passable_with_events?(events, dx + walking_speed * 2, dy) && ox == 0
    return :nospace
  end
  # プレイヤースプライトが中央を取り得る座標配列を返す
  def central_range
    x1 = Const::AppWidth / 2
    y1 = Const::AppHeight / 2
    x2 = width - Const::AppWidth / 2
    y2 = height - Const::AppHeight / 2
    return [x1, x2, y1, y2]
  end
  # 更新
  def update
    # process_priority
    process_set_property
    @sprites.each{|k, sprite| sprite.draw }
  end
  # 優先度変更の処理
  def process_priority
    if priority_area[$player.x, $player.y] == priority_color
      @sprites[:mid].z = 51
      @sprites[:time].z = 55
      @priority_switch = true
    else
      @sprites[:mid].z = 40
      @sprites[:time].z = 49
      @priority_switch = false
    end
  end
  # プロパティの統一処理
  def process_set_property
    @sprites.each{|k, sprite|
      sprite.x = @x + @ox
      sprite.y = @y + @oy
      sprite.visible = @visible
    }
  end
  # 解放処理
  def dispose
    @sprites.each{|k, sprite| sprite.image.dispose }
    @sprites.each{|k, sprite|
      sprite.dispose
      sprite.vanish
    }
    @sprites = nil
    # @image_day.each{|k, sprite| sprite.dispose }
    # @image_day = nil
    # @passage.dispose
    # @passage = nil
    # @priority.dispose
    # @priority = nil
    @map_id = nil
    @root_id = nil
    @x = nil
    @y = nil
    @ox = nil
    @oy = nil
    @visible = nil
    @priority_switch = nil
  end
end
