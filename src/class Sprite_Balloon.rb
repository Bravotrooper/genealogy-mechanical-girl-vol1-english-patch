#-----------------------------------------------------
# Sprite_Balloon
# バルーンを表示するスプライトオブジェクト
#-----------------------------------------------------

class Sprite_Balloon < Sprite_Base
  # 定数
  FRAME_LONG   = 8
  FRAME_NORMAL = 6
  FRAME_SHORT  = 4
  DEFAULT_Z = 70
  # 初期化
  # length: 表示時間の長さ(Symbol: :long/:normal/:short)
  def initialize(id, x, y, length = :normal, lr = 0)
    super(x, y)
    self.z = DEFAULT_Z
    @active = true
    @length = length
    @animator = {count: 0, num: 0}
    load_images(id)
    self.offset_sync = true
    self.center_x = @images.first.width / 2
    self.center_y = @images.first.height
    if lr == 1
      self.scale_x = -1
      self.scale_y = 1
    end
  end
  # 画像のロード
  def load_images(id)
    @images = Pis.load(make_path(id))
  end
  # 画像のパスの取得
  def make_path(id)
    name = case id
    when 1 ; "ikari"           #怒り
    when 2 ; "guchagucha"      #ぐちゃぐちゃ
    when 3 ; "heart"           #♡
    when 4 ; "onpu"            #"♪"
    when 5 ; "kizuki"          #気づき
    when 6 ; "hatena"          #？
    when 7 ; "dokuro"          #ドクロ
    when 8 ; "bikkuri"         #！
    when 9 ; "warai"           #笑い
    when 10 ; "aseri"          #焦り
    when 11 ; "guruguru"       #混乱
    when 12 ; "ase"            #涙
    when 13 ; "chinmoku"       #沈黙
    when 14 ; "denkyu"         #電球
    end
    return $game_directory + "/data/img/balloon/" + name + ".pis"
  end
  # 画像の更新にかけるフレーム数
  def frame_number
    case @length
    when :long
      return FRAME_LONG
    when :normal
      return FRAME_NORMAL
    when :short
      return FRAME_SHORT
    else
      return @length if @length.is_a?(Fixnum)
      return FRAME_NORMAL
    end
  end
  # 動作中か？
  def active?
    @active
  end
  # 画像を非アクティブにする
  def deactive
    @active = false
  end
  # 更新
  def update
    super
    update_frame
    self.draw if active?
  end
  # @animator[:num]に対応するフキダシ画像の取得
  def balloon
    return @images[@animator[:num]]
  end
  # アニメーションフレームの更新
  def update_frame
    update_image if @animator[:count] == 0
    @animator[:count] += 1
    if @animator[:count] == frame_number
      @animator[:count] = 0
      @animator[:num] += 1
    end
  end
  # 画像の更新
  def update_image
    self.image = balloon
    deactive if balloon.nil?
  end
  # 解放
  def dispose
    super
    @images.each{|image| image.dispose}
    @images = nil
    @active = nil
    @length = nil
    @animator = nil
  end
end
