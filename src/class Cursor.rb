#-----------------------------------------------------
# class Cursor
# カーソルを描画するクラス
#-----------------------------------------------------

class Cursor
  # 初期化
  def initialize(rect)
    @rect = rect
    @cursor_color = C_WHITE
    @cursor_image = Image.new(@rect.width, @rect.height, C_DEFAULT)
    @cursor_image.box(pt, pt, @rect.width - pt, @rect.height - pt, @cursor_color)
    @cursor_sprite = Sprite.new(@rect.x, @rect.y, @cursor_image)
    @cursor_sprite.center_x = 0
    @cursor_sprite.center_y = 0
    @cursor_sprite.scale_x = Const::Scale
    @cursor_sprite.scale_y = Const::Scale
  end
  # カーソル用四角形の太さ
  def pt
    return 2
  end
  # 更新
  def update
    @cursor_sprite.draw
  end
  # カーソル色の参照
  def cursor_color
    @cursor_color
  end
  # カーソル色の変更
  def cursor_color=(color)
    @cursor_color = color
    @cursor_image.box(pt, pt, @rect.width - pt, @rect.height - pt, @cursor_color)
  end
  # xの参照
  def x
    @cursor_sprite.x
  end
  # xの変更
  def x=(value)
    @cursor_sprite.x = value
  end
  # yの参照
  def y
    @cursor_sprite.y
  end
  # yの変更
  def y=(value)
    @cursor_sprite.y = value
  end
  # yの参照
  def z
    @cursor_sprite.z
  end
  # yの変更
  def z=(value)
    @cursor_sprite.z = value
  end
  # widthの参照
  def width
    @cursor_sprite.image.width
  end
  # heightの参照
  def height
    @cursor_sprite.image.height
  end
  # visibleの参照
  def visible
    @cursor_sprite.visible
  end
  # visibleの変更
  def visible=(bool = nil)
    @cursor_sprite.visible = bool unless bool.nil?
  end
  # 解放
  def dispose
    @cursor_sprite.image.dispose
    @cursor_sprite.vanish
    @cursor_image.dispose
    @cursor_sprite = nil
    @cursor_image = nil
    @rect = nil
    @cursor_color = nil
  end
end
