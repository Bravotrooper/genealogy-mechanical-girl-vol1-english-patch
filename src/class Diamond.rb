#-----------------------------------------------------
# Diamond
# 平面座標上の４点を結ぶ一般四角形のクラス
#-----------------------------------------------------
class Diamond
  # 公開インスタンス変数
  attr_accessor :x1
  attr_accessor :x2
  attr_accessor :x3
  attr_accessor :x4
  attr_accessor :y1
  attr_accessor :y2
  attr_accessor :y3
  attr_accessor :y4
  # オブジェクト初期化
  def initialize(x1 = 0, y1 = 0, x2 = 0, y2 = 0, x3 = 0, y3 = 0, x4 = 0, y4 = 0)
    @x1 = x1
    @x2 = x2
    @x3 = x3
    @x4 = x4
    @y1 = y1
    @y2 = y2
    @y3 = y3
    @y4 = y4
  end
  # 各頂点のx座標を配列で返す
  def x
    return [@x1, @x2, @x3, @x4]
  end
  # 各頂点のy座標を配列で返す
  def y
    return [@y1, @y2, @y3, @y4]
  end
  # 指定された頂点の座標を配列で返す
  def apex(n)
    return [x[n - 1], y[n - 1]]
  end
  # 各頂点の座標を２次元配列で返す
  def apexes
    co = []
    4.times{|num|
      co << apex(num + 1)
    }
    return co
  end
  # 四角形を構成する三角形の各頂点の座標を返す
  # 二つの三角形の識別番号nは[1,2]で指定する
  def triangle(n)
    co = apexes
    case n
    when 1
      co.pop
    when 2
      co.shift
    end
    return co
  end
end
