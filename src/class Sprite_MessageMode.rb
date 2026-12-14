#-----------------------------------------------------
# class Sprite_MessageMode
# メッセージ関係のキーを表示するスプライトクラス
#-----------------------------------------------------
class Sprite_MessageMode < Sprite_Base
  # 初期化
  def initialize(x, y, mode)
    super(x, y)
    @active = false
    set_modeimage(mode)
  end
  # スキップモードの画像設定
  def set_modeimage(mode)
    self.image.dispose if self.image.instance_of?(Image)
    @active_img = Image.load($game_directory + '/data/img/menu/' + mode + '_on.png')
    @deactive_img = Image.load($game_directory + '/data/img/menu/' + mode + '_off.png')
    self.image = @deactive_img
    self.z = 120
  end
  # 描画処理
  def update
    super
    self.draw
  end
  # オブジェクトをアクティブにする
  def active
    @active = true
    self.image = @active_img
  end
  # オブジェクトをアクティブ状態を返す
  def active?
    return @active
  end
  # オブジェクトを非アクティブにする
  def deactive
    @active = false
    self.image = @deactive_img
  end
  # 画像幅へのアクセス
  def width
    return self.image.width
  end
end
