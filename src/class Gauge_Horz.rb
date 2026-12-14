#-----------------------------------------------------
# class Gauge_Horz
# ゲージを描画するクラス。
# ゲージ画像が無いとinitializeでロードエラーを出す。
# 描画は高さ固定、左が０、右がMAXの横方向
# ====================================================
# ※画像なしのゲージに対応するため、
# Gauge_Baseをスーパークラスとして制作予定
#-----------------------------------------------------

class Gauge_Horz
  SetupCntMax = 50.0
  MeterMinusMargin = 16
  # 初期化
  def initialize(x, y)
    @y = y
    @meter_moving = false
    @damage_type = :none
    create_background(x, y)
    @s = Sprite_Base.new(x, y)
    load_gauge_image
    create_meter
    @rt = RenderTarget.new(width, height)
  end
  # サイズ変化時のみ作り直すレンダーターゲット
  def ensure_rt(w, h)
    if @rt && (@rt.width != w || @rt.height != h)
      @rt.dispose
      @rt = nil
    end
    @rt ||= RenderTarget.new(w, h)
  end
  #　ゲージ背景設定（前景も設定）
  def create_background(x, y)
    @bk = Sprite_Base.new(x, y)
    @bk.image = Image.load(path_gaugebk_image)
    @pk = Sprite_Base.new(x, y)
    @pk.image = Image.load(path_gaugepk_image)
    @pk.z = @bk.z + 1
  end
  #　メーター設定
  def create_meter
    @meter = {}
    @meter[:fix] = Sprite_Base.new(0, @y + (height * Const::Scale) - MeterMinusMargin)
    @meter[:fix].image = Image_Message.new(80, 13, :gotika)
    @meter[:fix].image.default_size = 14
    @meter[:fix].image.line(0, 12, 80, 12, C_WHITE)
    @meter[:fix].image.draw_text(47, 0, "ORG")
    @meter[:fix].z = 110
    @meter[:val] = Sprite_Base.new(0, @y + (height * Const::Scale) - MeterMinusMargin)
    @meter[:val].image = Image_Message.new(80, 23, :gotika)
    @meter[:val].image.default_size = 14
    meter_width = @meter[:val].image.font.get_width("00")
    @meter[:val].image.draw_text(113 - meter_width, 12, "00")
    @meter[:val].z = 110
    @setup_cnt = 0
  end
  # 描画処理
  def update
    if @setup_cnt <= SetupCntMax
      setup
    else
      update_gauge_image if !@image.nil?
      update_meter
    end
    @bk.draw
    @pk.draw
    @meter.each{|k, s| s.draw}
    @s.draw
  end
  # ゲージ前景画像のパス
  def path_gaugepk_image
    return $game_directory
  end
  # ゲージ画像のパス
  def path_gauge_image
    return $game_directory
  end
  # ゲージ背景画像のパス
  def path_gaugebk_image
    return $game_directory
  end
  # ゲージ用元画像のロード
  def load_gauge_image
    begin
      @image = Image.load(path_gauge_image)
    rescue
      puts 'LoadError:Gauge Image; class:%s' % self.class.to_s
      @image = nil
    end
  end
  #　呼び出し側が画像を参照するためレンダーターゲットを読ませるためのアクセサ
  def image
    @rt
  end
  # ゲージのxを取得
  def x
    return @s.x
  end
  # ゲージのxを変更
  def x=(x)
    @s.x = x
    @bk.x = x
    @pk.x = x
    @meter.each{|k, s| s.x = x}
  end
  # ゲージのyを取得
  def y
    return @s.y
  end
  # ゲージのyを変更
  def y=(y)
    @s.y = y
    @bk.y = y
    @pk.y = y
    @meter.each{|k, s| s.y = y}
  end
  # ゲージの幅を取得
  def width
    @image.instance_of?(Image) ? @image.width : 0
  end
  # ゲージの高さを取得
  def height
    @image.instance_of?(Image) ? @image.height : 0
  end
  # 値のレートを算出
  def rate
    return 0
  end
  # 描画に用いるImageオブジェクトの幅
  def width_for_draw
    return width
  end
  # 描画に用いるImageオブジェクトの高さ
  def height_for_draw
    return height * rate
  end
  # ゲージセットアップ処理
  def setup
    return if @image.nil?
    w = width
    h = height
    gauge_top = (h - (h * (@setup_cnt / SetupCntMax))).to_i
    ensure_rt(w, h)
    ensure_slice(w, h)
    @rt.clear
    @slice.clear
    # 下端合わせで必要範囲だけコピー（新規Imageは作らない）
    draw_h = h - gauge_top
    if draw_h > 0
      @slice.copy_rect(0, gauge_top, @image, 0, gauge_top, width_for_draw, draw_h)
    end
    @rt.draw(0, 0, @slice)
    @s.image = @rt unless @s.image.equal?(@rt)
    # メーター表示
    @meter.each do |k, s|
      s.y = gauge_top * Const::Scale + @y - MeterMinusMargin
      per = (1 - ((s.y - @y + MeterMinusMargin) / (h * Const::Scale))) * 100
      meter_width = @meter[:val].image.font.get_width(per.to_i.to_s)
      @meter[:val].image.clear
      @meter[:val].image.draw_text(80 - meter_width, 12, per.to_i.to_s)
    end
    @setup_cnt += 1
  end
  # ゲージ作成
  def update_gauge_image
    return if @meter_moving || @image.nil?
    w = width
    h = height
    draw_h = height_for_draw
    draw_w = width_for_draw
    src_y  = h - draw_h
    ensure_rt(w, h)
    ensure_slice(w, h)     # ← 作業用Imageを用意（copy_rectはImage側でやる）
    @rt.clear
    @slice.clear
    changed = (@current_gauge_height != src_y)
    # 変化フレームだけ色替え版を使う（毎回 change_hls しない）
    if changed
      ensure_tint_cache
      src = case @damage_type
            when :normal then (@tint_normal || @image)
            when :slip   then (@tint_slip   || @image)
            else @image
            end
    else
      src = @image
    end
    # Image#copy_rect で @slice に必要範囲だけ貼る
    @slice.copy_rect(
      0,      src_y,   # dest_x, dest_y（下端に合わせる）
      src,
      0,      src_y,   # src_x,  src_y
      draw_w, draw_h   # src_w,  src_h
    )
    # フルサイズの @slice をRTへそのまま転送
    @rt.draw(0, 0, @slice)
    # スプライトが別Imageを掴んでいたら一度だけ差し替える
    @s.image = @rt unless @s.image.equal?(@rt)
    @current_gauge_height = src_y
  end
  # 色替えキャッシュ
  def ensure_tint_cache
    # すでにあるなら何もしない
    return if @tint_ready
    # 元ゲージ全体の色替え版を一度だけ作る（毎フレーム生成しない）
    @tint_normal ||= @image.change_hls(120, 0, 0)
    @tint_slip   ||= @image.change_hls(50,  0, 0)
    @tint_ready = true
  end
  def ensure_slice(w, h)
    if @slice && (@slice.width != w || @slice.height != h)
      @slice.dispose
      @slice = nil
    end
    @slice ||= Image.new(w, h)
  end
  # メーター移動管理
  def update_meter
    @meter_dest_y = ((height - height_for_draw) * Const::Scale + @y - MeterMinusMargin).to_i
    @meter.each{|k, s|
      if @meter_dest_y > s.y
        @meter_moving = true
        s.y = s.y + 1
        per = (1 - ((s.y - @y + MeterMinusMargin) / (height * Const::Scale))) * 100
        meter_width = @meter[:val].image.font.get_width(per.to_i.to_s)
        @meter[:val].image.clear
        @meter[:val].image.draw_text(80 - meter_width, 12, per.to_i.to_s)
      else
        @meter_moving = false
      end
      }
  end
  # ダメージタイプの設定
  def set_damage_type=(type)
    @damage_type = type
  end
  # Z座標の変更
  def z=(value)
    @bk.z = value
    @pk.z = value
    @s.z = value + 1
  end
  # 表示／非表示
  def visible=(bool)
    @bk.visible = bool
    @pk.visible = bool
    @meter.each{|k, s| s.visible = bool}
    @s.visible = bool
  end
  # オブジェクトの解放
  def dispose
    @tint_normal&.dispose
    @tint_slip&.dispose
    @tint_normal = @tint_slip = nil
    @rt&.dispose;   @rt   = nil
    @slice&.dispose;@slice= nil
    @meter&.each { |_, s| s.dispose }
    @meter = nil
    @bk&.dispose
    @pk&.dispose
    @image&.dispose
    @s&.dispose
    @s&.vanish
    @image = @bk = @pk = @s = nil
  end
end
