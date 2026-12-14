#-----------------------------------------------------
# Sprite_Base
# Spriteを継承し、基本となる描画を行うクラス。
#-----------------------------------------------------

class Sprite_Base < Sprite
  # 初期化
  def initialize(x = 0, y = 0)
    super(x, y)
    reset_scale
  end
  # 可視の描画状態を初期化
  def reset_all_stats
    reset_coordinate
    reset_angle
    reset_scale
  end
  # 座標を初期化
  def reset_coordinate
    self.x = 0
    self.y = 0
    self.z = 0
  end
  # 描画角度を初期化
  def reset_angle
    self.angle = 0
  end
  # 拡大率を初期化
  def reset_scale
    self.center_x = 0
    self.center_y = 0
    self.scale_x = Const::Scale
    self.scale_y = Const::Scale
  end
  # 拡大率を参照したwidth
  def scale_w
    return self.image.width * self.scale_x
  end
  # 拡大率を参照したheight
  def scale_h
    return self.image.height * self.scale_y
  end
  # 解放
  def dispose
    self.image.dispose if self.image.instance_of?(Image)
    self.vanish
  end
end
