#-----------------------------------------------------
# Sprite_Animation 1.0
# Sprite_Baseを継承し、pngシーケンスの描画を行うクラス。
# pngシーケンスの頭文字列を指定することで描画が行われる。
# GPUに描画処理を行わせるため、self.imageにはRenderTargetを使用。
# 画像ロードに時間がかかる。
#-----------------------------------------------------
# 更新履歴
# ver 1.0 新規作成
#-----------------------------------------------------

class Sprite_Animation < Sprite_Base
  attr_reader :frc # フレームカウントへのアクセス
  # 初期化
  # pngシーケンスの基本画像枚数は12。必要に応じて指定
  # １秒あたりに描画される枚数をframerateで指定。基本設定は8。
  def initialize(path, x = 0, y = 0, num = 12, framerate = 8, loop_start = 0)
    super(x, y)
    @path = path # ファイルパス
    @images = Array.new(num) # イメージシーケンスを格納する配列
    @frr = framerate # フレームレート
    @frc = 0 # フレームカウント
    @loop_start = loop_start # ループの開始位置（index参照）
    @process_count = 0
  end
  # イメージのロード
  # ※時間がかかるため別処理
  def load_images
    @images.each_index{|idx|
      @images[idx] = Image.load(sprintf("%s%02d.png", @path, idx))
    }
    w = @images[0].width
    h = @images[0].height
    ensure_rt(w, h)
  end
  # シーケンス一枚あたりにかかるフレーム数
  def one_draw_num
    return Const::AppFps / @frr.to_f
  end
  # RenderTargetへの参照
  def rt
    @rt
  end
  # サイズ変化時のみ作り直すレンダーターゲット
  def ensure_rt(w, h)
    if @rt && (@rt.width != w || @rt.height != h)
      @rt.dispose
      @rt = nil
    end
    @rt ||= RenderTarget.new(w, h)
  end
  # 描画
  def draw
    self.image = @rt unless self.image.equal?(@rt)
    super
  end
  # 更新
  def update
    super
    if next_seq?
      # RTサイズの安全確保（念のため毎回。コスト小）
      ensure_rt(@images[0].width, @images[0].height)
      @rt.clear
      @rt.draw(0, 0, @images[@frc])
      update_frame_count
      # 一度だけセットして以降は同一参照ならスキップ（微最適化）
      self.image = @rt unless self.image.equal?(@rt)
    end
    update_process_count
  end
  # シーケンスの遷移フラグ
  def next_seq?
    @process_count == 0
  end
  # フレームカウントの更新
  def update_frame_count
    @frc >= @images.size - 1 ? @frc = @loop_start : @frc += 1
  end
  # プロセスカウントの更新
  def update_process_count
    step = (Const::AppFps / @frr.to_f)
    # 浮動小数誤差で進行がバラつくのを防ぐ（整数化 or 累積で閾値超え判定）
    @process_count += 1
    if @process_count >= step
      @process_count = 0
    end
  end
  # シーケンス当たりのプロセスループ数
  def nop_per_frame
    Const::AppFps / @frr * @images.size
  end
  # 解放
  def dispose
    super
    @images&.each { |im| im.dispose if im.is_a?(Image) }
    @images = nil
    if @rt && (!@rt.respond_to?(:disposed?) || !@rt.disposed?)
      @rt.dispose
    end
    @rt = nil
    @path = nil
    @frr = nil
    @frc = nil
    @process_count = nil
    self.vanish
  end
end
