#-----------------------------------------------------
# class Rect
# 矩形のクラス
#-----------------------------------------------------

class Rect
  # 公開インスタンス変数
  attr_accessor :x
  attr_accessor :y
  attr_accessor :width
  attr_accessor :height
  # 初期化
  def initialize(x = 0, y = 0, width = 0, height = 0)
    @x = x
    @y = y
    @width = width
    @height = height
  end
  # 全要素をまとめて設定
  def set(*args)
    if args[0].kind_of?(Integer)
      @x = args[0]
      @y = args[1]
      @width = args[2]
      @height = args[3]
    elsif args[0].kind_of?(Array)
      @x = args[0][0]
      @y = args[0][1]
      @width = args[0][2]
      @height = args[0][3]
    end
  end
  # 全要素を０に設定
  def empty
    @x = 0
    @y = 0
    @width = 0
    @height = 0
  end
  # 全要素を配列で取得
  def fact
    [@x, @y, @width, @height]
  end
end
