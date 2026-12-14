#-----------------------------------------------------
# class Sprite_Command
# マップ画面でコマンド一覧を表示するスプライトクラス
#-----------------------------------------------------
class Sprite_Command < Sprite_Base
  # 初期化
  def initialize(x, y, scene)
    super(x, y)
    set_image(scene)
  end
  # コマンド一覧の画像設定
  def set_image(scene)
    self.image.dispose if self.image.instance_of?(Image)
    case scene
    when :map
      @deactive_img = Image.load($game_directory + '/data/img/menu/event_command.png')
    when :battle
      @deactive_img = Image.load($game_directory + '/data/img/menu/command_close.png')
      @active_img = Image.load($game_directory + '/data/img/menu/battle_command.png')
    end
    self.image = @deactive_img
    self.z = 95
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
end
