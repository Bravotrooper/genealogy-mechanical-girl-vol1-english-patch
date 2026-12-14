#-----------------------------------------------------
# class Window_CGHelp
# CG画面の現在のモーションを表示するウィンドウクラス。
# 最大全角３０文字、３行まで
#-----------------------------------------------------

class Window_CGHelp < Window_Help
  LogWidth = 180
  LogHeight = 35
  LogWidthDeco = 10
  # ウィンドウの背景用Imageの生成
  def create_background
    @bgsprite = Sprite_Base.new(x, 5)
    @bgsprite.image = Image.new(LogWidth, LogHeight)
    @bgsprite.image.box_fill(LogWidthDeco * 2 + LogHeight, 0, LogWidth, LogHeight, Const::BgColor)
    @bgsprite.image.triangle_fill(LogWidthDeco * 2, 0, LogWidthDeco * 2 + LogHeight, 0, LogWidthDeco * 2 + LogHeight, LogHeight, Const::BgColor)
    @bgsprite.image.triangle_fill(LogWidthDeco, 0, LogHeight, LogHeight, LogHeight + LogWidthDeco, LogHeight, Const::BgColor)
    @bgsprite.image.triangle_fill(0, 0, LogWidthDeco, 0, LogHeight, LogHeight, Const::BgColor)
    @bgsprite.z = 95
  end
  # 行の高さ
  def line_height
    return 18
  end
  # 描画時X偏差
  def spacing_x
    return 33
  end
  # 描画時Y偏差
  def spacing_y
    return 3
  end
  # ウィンドウ背景を参照したwidth
  def width
    return @bgsprite.scale_w
  end
  # リフレッシュ
  def refresh
    clear_text
    draw_text(spacing_x, spacing_y, @text[0], nil, :gotika)
    draw_text(spacing_x + 18, spacing_y + 15, @text[1], nil, :gotika)
  end
end
