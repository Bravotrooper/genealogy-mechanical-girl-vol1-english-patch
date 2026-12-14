#-----------------------------------------------------
# Sprite_Effect
# エフェクトを管理するスプライト
#-----------------------------------------------------

class Sprite_Effect < Sprite_Base
  # 初期化
  def initialize(x, y)
    super(x, y)
    @index = 0
    @frame = 0
    @times = 1
    @image = nil
    @tinted_cache = {}   # {[h,l,s,idx] => Image} HLSごとの変換結果
    @owns_current = false # 現在self.imageを自前disposeすべきか
  end
  # インスタンスを初期化
  def clear_instances
    self.x = Const::AppWidth / 2
    self.y = Const::AppHeight / 2
    @index = 0
    @frame = 0
    @times = 1
    if @owns_current && self.image.instance_of?(Image) && !self.image.disposed?
      self.image.dispose
    end
    self.image = nil
    @owns_current = false
    # 変換キャッシュを全破棄
    @tinted_cache.each_value { |img| img.dispose if img && !img.disposed? }
    @tinted_cache.clear
    @image.each{|img| img.dispose} unless @image.nil?
    @image = nil
    VEffect.delete_save_set_effect
  end
  # 指定フレームの表示用画像を取得（必要なら変換してキャッシュ）
  def fetch_frame_image(idx)
    base = @image[idx]
    return [nil, false] if base.nil?
    # HLS未指定 or ゼロなら変換不要 → 共有参照（disposeしない）
    if @hls.nil? || @hls == [0, 0, 0]
      return [base, false]
    end
    key = [@hls[0], @hls[1], @hls[2], idx]
    img = @tinted_cache[key]
    unless img && !img.disposed?
      img = base.change_hls(@hls[0], @hls[1], @hls[2])
      @tinted_cache[key] = img
    end
    [img, false]
  end
  # データを格納しているフォルダのアドレス
  def directory_path
    return './data/img/effect/%s.pis'
  end
  # エフェクト画像のロード
  def load_effect(name)
    @image = Pis.load(sprintf(directory_path, name))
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
    return 5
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
    if @image[@index].nil?
      @times -= 1
      if @times != 0
        @index = 0
      else
        clear_instances
        return
      end
    end

    # 新しい表示画像を取得
    new_img, owns = fetch_frame_image(@index)
    return unless new_img # 念のため

    # 直前画像の後始末：自分が所有していた場合のみ捨てる
    if @owns_current && self.image.instance_of?(Image) && !self.image.disposed? && self.image != new_img
      self.image.dispose
    end

    # 差し替え（キャッシュ共有なので所有権は通常false）
    self.image = new_img
    @owns_current = owns

    # 中心座標は従来通り
    self.center_x = self.image.width  / 2
    self.center_y = self.image.height / 2
  end
  # エフェクトの開始
  def set_effect(symbol, x = Const::AppWidth / 2, y = Const::AppHeight / 2, scale, angle, times, hls, alpha)
    # 旧キャッシュ破棄
    if @tinted_cache
      @tinted_cache.each_value { |img| img.dispose if img && !img.disposed? }
      @tinted_cache.clear
    end
    # 旧フレーム群破棄
    if @image
      @image.each { |img| img.dispose if img && !img.disposed? }
      @image = nil
    end
    @owns_current = false
    @index = 0
    @frame = 0
    #エフェクトセットアップ
    load_effect(symbol.to_s)
    self.x = x
    self.y = y
    self.scale_x = Const::Scale * scale * 2
    self.scale_y = Const::Scale * scale * 2
    self.angle = angle
    @times = times
    @hls = hls
    self.alpha = alpha
  end
  # オブジェクトがアクティブか？(描画中か？)
  def active?
    if @image.nil?
      return false
    else
      return !@image.any?{|img| img.disposed?}
    end
  end
end
