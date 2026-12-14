#-----------------------------------------------------
# Sprite_Weather
# 天候エフェクトを管理するスプライト
# シンボルとファイル名は同一にすること
# マップ移動でエフェクト停止（#Scene_Mapで:fineが設定される）
#-----------------------------------------------------

class Sprite_Weather < Sprite_Base
  # 初期化
  def initialize
    super(0, 0)
    self.x = 0
    self.y = 0
    self.center_x = 0
    self.center_y = 0
    @index = 0
    @frame = 0
    @animation_id = nil
    @image = nil
  end
  # インスタンスを初期化
  def clear_instances
    @animation_id = nil
    if @image
      @image.each{|img| img.dispose rescue nil }
      @image = nil
    end
    @index = 0
    @frame = 0
  end
  # データを格納しているフォルダのアドレス
  def directory_path
    return './data/img/weather/%s.pis'
  end
  # エフェクト画像の取得
  def effect_image
    @image[@index]
  end
  # 更新
  def update
    super
    update_frame
    if active?
      self.draw
    else
      clear_instances
    end
  end
  # 画像の更新にかけるフレーム数
  def frame_number
    return 4
  end
  # アニメーションフレームの更新
  def update_frame
    update_image if @frame == 0 && active?
    @frame += 1
    if @frame == frame_number
      @frame = 0
      @index += 1
    end
  end
  # 画像の更新
  def update_image
    @index = 0 if effect_image.nil? #エフェクトが最後まで表示された
    self.image = effect_image
  end
  # エフェクトの開始
  def set_effect(symbol)
    @animation_id = symbol
    @image = Pis.load(sprintf(directory_path, symbol.to_s))
    # 4倍に拡大したpisを表示
    self.scale_x = 4
    self.scale_y = 4
  end
  # 今の天候アニメへのアクセス
  def now_weather?
    return @animation_id
  end
  # オブジェクトがアクティブか？(描画中か？)
  def active?
    !@animation_id.nil?
  end
end
