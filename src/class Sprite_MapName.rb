#-----------------------------------------------------
# Sprite_MapName
# マップ画面で現在値のマップ名を表示するスプライト
#-----------------------------------------------------

class Sprite_MapName < Sprite_Base
  # 初期化
  def initialize
    super(Const::AppWidth - 435, Const::AppHeight - 100)
    self.z = 120
  end
  # メッセージの追加
  # full_screenのときなんでか別の画像ロードしてるのにimageをdisposeするとエラー吐く
  # のでdisposeしないようにしたけど容量大丈夫？
  def add_message(string)
    # self.image.dispose if self.image.instance_of?(Image)
    self.image = nil
    self.image = Image.load(string)
  end
  # 描画時X偏差
  def spacing_x
    return 0
  end
  # 描画時Y偏差
  def spacing_y
    return 0
  end
  # 更新処理
  def update
    super
    self.draw
  end
end
