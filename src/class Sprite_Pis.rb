#-----------------------------------------------------
# Sprite_Pis 1.0
# Sprite_Animationを継承し、pngシーケンスの描画を行うクラス。
# pisファイルのアドレスを指定することで描画が行われる。
# GPUに描画処理を行わせるため、self.imageにはRenderTargetを使用。
# 画像ロードに時間がかかる。
#-----------------------------------------------------
class Sprite_Pis < Sprite_Animation
  # 初期化
  def initialize(path, x = 0, y = 0, loop_start = 0)
    super(path, x, y, 0, 24, loop_start)
    load_images
  end
  # イメージ(pis)のロード
  def load_images
    @images = Pis.load(@path)
    @rt = RenderTarget.new(@images[0].width, @images[0].height)
  end
  # イメージ(pis)のロード
  def dispose
    super
    @images&.each { |im| im.dispose if im.is_a?(Image) }
    @images = nil
    if @rt && !@rt.disposed?
      @rt.dispose
    end
    @rt = nil
  end
end
