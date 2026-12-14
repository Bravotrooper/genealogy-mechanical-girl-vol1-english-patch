#-----------------------------------------------------
# class Spriteset_BattleSystem
# バトル画面の戦闘システムのスプライトセットを設定するウィンドウクラス。
#-----------------------------------------------------
class Spriteset_BattleSystem
  # オブジェクト生成
  def initialize
    @release_time = false
    @fade_time = 60
    @success = nil
    @in_fade = false
    @command_sprite = []
    @command_image = {}
    @release_bg = Sprite_Base.new(0, 358*Const::Scale)
    @release_bg.image = Image.load($game_directory + '/data/img/battle/bk.png')
    @release_bg.z = 110
    @release_bg_font = Sprite_Base.new(341*Const::Scale, 361*Const::Scale)
    @release_bg_font.image = Image_Message.new(278, 26, :gotika)
    @release_bg_font.image.default_size = 26
    @release_bg_font.image.draw_text(0, 0, system_cap, 278)
    @release_bg_font.z = 120
    @time_limit = Sprite_Base.new(330*Const::Scale, 401*Const::Scale)
    @time_limit_img = Image.new(300, 7)
    @time_limit_img.box_fill(0, 0, 300, 7, Const::Palette[:red])
    @time_limit.z = 120
    @time_rt    = RenderTarget.new(time_width, time_height)
    @time_slice = Image.new(time_width, time_height)
    @time_limit_tint = @time_limit_img.change_hls(90, 0, 0)
    @time_limit.image = @time_rt
    @count_image = Sprite_Base.new(604*Const::Scale, 409*Const::Scale)
    @count_image.image = Image_Message.new(26, 11, :gotika)
    @count_image.image.default_size = 11
    @count_image.image.draw_text(0, 0, "%03d" % BattleManager.make_count_time, 26)
    @count_image.z = 120
    @success_image = Image_Message.new(109, 26, :orbi)
    @success_image.default_size = 26
    @success_image.draw_text(0, 0, "CLEAR!")
    @miss_image = Image_Message.new(109, 26, :orbi)
    @miss_image.default_size = 26
    @miss_image.draw_text(0, 0, "miss...")
    @result_sprite = Sprite_Base.new(-@success_image.width, 358*Const::Scale)
    @result_sprite.alpha = 0
    @result_sprite.z = 130
    cmd_images
  end
  # コマンドの画像読み込み
  def cmd_images
  end
  # 戦闘システムのキャプション
  def system_cap
  end
  # タイムリミットゲージの幅を取得
  def time_width
    @time_limit_img.instance_of?(Image) ? @time_limit_img.width : 0
  end
  # タイムリミットゲージの高さを取得
  def time_height
    @time_limit_img.instance_of?(Image) ? @time_limit_img.height : 0
  end
  # 描画に用いるImageオブジェクトの幅
  def width_for_draw
    return time_width.to_f * (BattleManager.release_counter.to_f / BattleManager.make_count_time_calc.to_f)
  end
  # 成功判定
  def success(bool)
    @success = bool
    @result_sprite.image =  @success ? @success_image : @miss_image
  end
  # 成否判定イメージの幅を取得
  def success_width
    return @success_image.width * Const::Scale
  end
  # 成功判定取得
  def success?
    return @success
  end
  # アクション前フェード開始
  def start_fade
    @fade_time = 0
    VEffect.fadeout(:white, 10)
  end
  # 成功判定画像の加減速移動用x軸変更
  def result_sprite_x=(x)
    @result_sprite.x += x
  end
  # 成功判定画像のアルファ値を変更
  def result_sprite_alpha=(val)
    if 255 <= @result_sprite.alpha + val
      @result_sprite.alpha = 255
    elsif 0 >= @result_sprite.alpha + val
      @result_sprite.alpha = 0
    else
      @result_sprite.alpha += val
    end
  end
  # 更新
  def update
    fade_update if @fade_time < 60
    @release_bg.update
    @release_bg.draw
    if @result_sprite.image.nil?
      @release_bg_font.update
      @release_bg_font.draw
    end
    update_time_gauge_image if !@time_limit_img.nil?
    @time_limit.update
    @time_limit.draw
    @count_image.update
    @count_image.draw
  end
  # アクション中画面更新
  def action_update
    update_count
  end
  # リザルト（ターン）の更新
  def result_update
    @result_sprite.update
    @result_sprite.draw
  end
  # フェードの更新
  def fade_update
    @release_bg_font.alpha = (@fade_time % 10) < 5 ? -255 : 255
    if VEffect.fin_fade? && @fade_time < 11
      VEffect.fadein(50)
    end
    @fade_time += 1
    @release_bg_font.alpha = 255 if @fade_time >= 60
  end
  # タイムリミットゲージ作成
  def update_time_gauge_image
    w = time_width
    h = time_height
    return if w <= 0 || h <= 0
    # サイズが変わる可能性に備えて最低限の再確保
    if @time_rt.nil? || @time_rt.width != w || @time_rt.height != h
      @time_rt&.dispose
      @time_rt = RenderTarget.new(w, h)
      @time_limit.image = @time_rt
    end
    if @time_slice.nil? || @time_slice.width != w || @time_slice.height != h
      @time_slice&.dispose
      @time_slice = Image.new(w, h)
    end
    @time_rt.clear
    @time_slice.clear
    src = @success ? (@time_limit_tint || @time_limit_img) : @time_limit_img
    # 右端から左に向かって減っていく想定：開始xは整数で
    sx = (w - width_for_draw).to_i
    sx = 0 if sx < 0
    sw = w                          # コピー幅は常にバー全体ぶん
    sh = h
    # 必要範囲だけ @time_slice にコピーしてから RT へ転送
    @time_slice.copy_rect(0, 0, src, sx, 0, sw, sh)
    @time_rt.draw(0, 0, @time_slice)
  end
  # タイムリミットカウント更新
  def update_count
    @count_image.image.clear
    @count_image.image.draw_text(0, 0, "%03d" % BattleManager.release_counter, 26)
  end
  # コマンドの初期化
  def co_clear
    @success = nil
    unless @result_sprite.image.nil?
      @result_sprite.image = nil
      @result_sprite.x = -@success_image.width
      @result_sprite.alpha = 0
    end
    @count_image.image.clear
    @count_image.image.draw_text(0, 0, "%03d" % BattleManager.make_count_time, 26)
  end
  # 解放処理
  def dispose
    @release_bg.image.dispose
    @release_bg.dispose
    @release_bg.vanish
    @release_bg_font.image.dispose
    @release_bg_font.dispose
    @release_bg_font.vanish
    @time_rt&.dispose
    @time_rt = nil
    @time_slice&.dispose
    @time_slice = nil
    @time_limit_tint&.dispose
    @time_limit_tint = nil
    @time_limit.dispose
    @time_limit.vanish
    @time_limit_img&.dispose
    @count_image.image.dispose
    @count_image.dispose
    @count_image.vanish
    @result_sprite.image.dispose unless @result_sprite.image.nil?
    @result_sprite.dispose
    @result_sprite.vanish
    @command_sprite = nil
    @release_bg = nil
    @release_bg_font = nil
    @time_limit = nil
    @time_limit_img = nil
    @count_image = nil
    @command_image = nil
    @release_bg = nil
    @result_sprite = nil
  end
end
