#-----------------------------------------------------
# Sprite_OneLoop
# 指定されたPisファイルを1ループだけ表示するスプライトクラス
#-----------------------------------------------------

class Sprite_OneLoop < Sprite_Base
  # 公開インスタンス変数
  attr_accessor :frame_rate
  # 初期化
  def initialize(x, y, path = '')
    super(x, y)
    @images = path.empty? ? Array.new : Pis.load(path)
    @index = 0
    @frame = 0
    @rate = default_frame_number
  end
  # 画像の設定
  def images=(path)
    if path.is_a?(String)
      @images = Pis.load(path) if !path.empty?
    end
  end
  # 現在のImageオブジェクトを取得
  def focus_image
    @images[@index]
  end
  # 描画がアクティブかどうか
  def active?
    !focus_image.nil?
  end
  # 画像の更新にかける標準フレーム数
  def default_frame_number
    return 8
  end
  # 更新
  def update
    if !active?
      SceneManager.scene.spriteset.playing_logo_cutin = false
      return
    end
    super
    update_frame
    self.draw
  end
  # アニメーションフレームの更新
  def update_frame
    update_image if @frame == 0
    @frame += 1
    if @frame == @rate
      @frame = 0
      @index += 1
    end
  end
  # 画像の更新
  def update_image
    self.image = focus_image
  end
  # 解放
  def dispose
    super
    @images.each{|image| image.dispose}
    @images = nil
    @index = 0
    @frame = 0
    @rate = nil
  end
end
