#-----------------------------------------------------
# class Window_Origin
# dxrubyのclass Spriteを利用して、
# ゲーム内で使用されるコマンド等のウィンドウを作成する基本クラス。
#-----------------------------------------------------


# 更新予定箇所
# 枠素材への対応

class Window_Origin
  # 定数
  OC_SPEED = 0.1 # オープン・クローズの速度
  ROUND_NUM = 1 # 丸め桁数(OC_SPEEDを変更したらこちらも変更)
  # 公開インスタンス変数
  attr_accessor :bgcolor
  attr_reader :mx # マウスポインタのX座標
  attr_reader :my # マウスポインタのY座標
  # オブジェクト生成
  def initialize(x, y, width = 0, height = 0)
    # ウィンドウプロパティの設定
    @x = x
    @y = y
    @z = 0
    @ox = 0
    @oy = 0
    @width = width
    @height = height
    @bgcolor = background_color
    @visible = true
    @active = false
    @mx = 0 # ウィンドウ内のマウスポインタのX座標
    @my = 0 # ウィンドウ内のマウスポインタのY座標
    @opening = false
    @closing = false
    @line_height = Const::DefaultFontSize
    @idx = 0
    create_background
    create_font
    @default_font_design = :tanugo
  end
  # ウィンドウの背景色を取得
  def background_color
    return [0, 0, 255, 0]
  end
  # ウィンドウの背景用Imageの生成
  def create_background
    @bgsprite = Sprite.new(@x, @y, Image.new(@width*Const::Scale, @height*Const::Scale, @bgcolor))
    @bgsprite.z = @z
  end
  # 文字描画用フォントクラスとイメージオブジェクトの生成
  def create_font
    @font_sprite = Sprite.new(
      @x + spacing_x,
      @y + spacing_y,
      Image_Message.new(@width - spacing_x, @height - spacing_y)
    )
    @font_sprite.z = @z
    @font_sprite.center_x = 0
    @font_sprite.center_y = 0
    @font_sprite.scale_x = Const::Scale
    @font_sprite.scale_y = Const::Scale
    @font_sprite.image.default_size = line_height
  end
  # ウィンドウフレームとの隙間X
  def spacing_x
    return 2
  end
  # ウィンドウフレームとの隙間X
  def spacing_y
    return 2
  end
  # 行の高さ
  def line_height
    Const::DefaultFontSize
  end
  # 文字の標準サイズの変更
  def default_font_size=(size)
    @font_sprite.image.default_size = size
  end
  # 文字の標準色の変更
  def default_font_color=(color)
    @font_sprite.image.default_color = color
  end
  # 文字の標準デザインの変更
  def default_font_design=(design)
    @default_font_design = design
  end
  # 文字の描画
  def draw_text(x, y, string, width = nil, design = nil)
    design = @default_font_design if design.nil?
    @font_sprite.image.draw_text(x + @ox, y - @oy, string, width, design)
  end
  # 文字のクリア
  def clear_text
    @font_sprite.image.clear
  end
  # 解放
  def dispose
    @bgsprite.image.dispose
    @font_sprite.image.dispose
    @bgsprite.vanish
    @font_sprite.vanish
    @bgsprite = nil
    @font_sprite = nil
  end
  # [WIP]解放されているか？
  def disposed?
    @bgsprite.vanished? && @font_sprite.vanished?
  end
  # 更新
  def update
    update_scale
    update_stat
    @bgsprite.update
    @font_sprite.update
    @bgsprite.draw
    @font_sprite.draw
  end
  # 拡大・縮小の更新
  def update_scale
    if @opening && !open?
      @bgsprite.scale_x += OC_SPEED
      @bgsprite.scale_y += OC_SPEED
      judge_scale
    elsif @closing && !close?
      @bgsprite.scale_x -= OC_SPEED
      @bgsprite.scale_y -= OC_SPEED
      judge_scale
    end
  end
  # ウィンドウの状態更新
  def update_stat
    @bgsprite.visible = @visible
    @font_sprite.visible = @visible
  end
  # マウスポインタがウィンドウ内にあるか？
  def mouse_in_window?
    0 <= @mx && @mx <= @bgsprite.image.width && \
    0 <= @my && @my <= @bgsprite.image.height
  end
  # 拡大率の判定
  def judge_scale
    if open?
      @opening = false
      @closing = false
      @bgsprite.scale_x = 1
      @bgsprite.scale_y = 1
    elsif close?
      @opening = false
      @closing = false
      @bgsprite.scale_x = 0
      @bgsprite.scale_y = 0
    end
  end
  # ウィンドウスプライトの参照
  def sprite
    @bgsprite
  end
  # オープン
  def open
    unless open?
      @opening = true
      @closing = false
    end
  end
  # オープン状態か？
  def open?
    @bgsprite.scale_x.round(ROUND_NUM) == 1 && @bgsprite.scale_y.round(ROUND_NUM) >= 1
  end
  # クローズ
  def close
    unless close?
      @closing = true
      @opening = false
    end
  end
  # クローズ状態か？
  def close?
    @bgsprite.scale_x.round(ROUND_NUM) == 0 && @bgsprite.scale_y.round(ROUND_NUM) == 0
  end
  # アクティブ化
  def active
    @active = true
  end
  # 非アクティブ化
  def deactive
    @active = false
  end
  # アクティブ状態か？
  def active?
    @active
  end
  # 起点のX座標を取得
  def x
    @x
  end
  # 起点のX座標を変更
  def x=(value)
    @x = value
    @bgsprite.x = @x
    @font_sprite.x = @bgsprite.x + spacing_x
  end
  # # 文字のX座標を取得
  def ox
    @ox
  end
  # 文字のX座標を変更
  def ox=(value)
    @ox = value
    refresh
  end
  # 起点のY座標を取得
  def y
    @y
  end
  # 起点のY座標を変更
  def y=(value)
    @y = value
    @bgsprite.y = @y
    @font_sprite.y = @bgsprite.y + spacing_y
  end
  # 文字のY座標を取得
  def oy
    @oy
  end
  # 文字のY座標を変更
  def oy=(value)
    @oy = value
    clear_text
    draw_all_items
  end
  # Z座標を取得
  def z
    @z
  end
  # Z座標を変更
  def z=(value)
    @z = value
    @bgsprite.z = @z
    @font_sprite.z = @z
  end
  # ウィンドウ幅を取得
  def width
    @width
  end
  # ウィンドウ幅の変更
  def width=(value)
    @width = value
  end
  # ウィンドウ高さを取得
  def height
    @height
  end
  # ウィンドウ高さの変更
  def height=(value)
    @height = value
  end
  # 可視状態を取得
  def visible?
    @visible
  end
  # 可視状態の変更
  def visible=(bool)
    @visible = bool
    @bgsprite.visible = bool
    @font_sprite.visible = bool
  end
  # リフレッシュ
  # ウィンドウプロパティを更新した時に使用
  def refresh
    # font_size = @font_sprite.image.default_size
    # font_color = @font_sprite.image.default_color
    create_background
    create_font
    # self.default_font_size = font_size
    # self.default_font_color = font_color
  end
end
