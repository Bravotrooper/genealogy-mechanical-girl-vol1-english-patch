#-----------------------------------------------------
# class Spriteset_mash
# バトル画面の連打を設定するウィンドウクラス。
#-----------------------------------------------------
class Spriteset_mash < Spriteset_BattleSystem
  MashGaugeMask = 438
  MashGaugeWidth = 26
  LightImgMargin = 36
  # コマンドの画像読み込み
  def cmd_images
    # 連打発光
    @lightup_sprite = Sprite_Base.new(212*Const::Scale - LightImgMargin, 266*Const::Scale)
    @lightup_sprite.image = Image.load($game_directory + '/data/img/battle/mash_ef.png')
    @lightup_sprite.center_x = @lightup_sprite.image.width / 2
    @lightup_sprite.center_y = @lightup_sprite.image.height / 2
    @lightup_sprite.alpha = 50
    @lightup_sprite.z = 100
    # 連打ゲージ背景
    @mash_gauge_bk = Sprite_Base.new(0, 290*Const::Scale)
    @mash_gauge_bk.image = Image.load($game_directory + '/data/img/battle/mash_gauge_bk.png')
    @mash_gauge_bk.z = 110
    # 連打ゲージ
    @mash_gauge = Sprite_Base.new(212*Const::Scale, 290*Const::Scale)
    @mash_gauge_img = Image.load($game_directory + '/data/img/battle/mash_gauge.png')
    image = Image.new(mash_gauge_width, mash_gauge_height)
    @mash_gauge.image = image.copy_rect(0, 0, @mash_gauge_img, MashGaugeMask, 0, MashGaugeMask+MashGaugeWidth, mash_gauge_height)
    @mash_gauge.z = 120
    # 連打ゲージクリアポイント
    @mash_clear = Sprite_Base.new(695*Const::Scale, 299*Const::Scale)
    @mash_clear.image = Image_Message.new(80, 20, :orbi)
    @mash_clear.image.default_size = 18
    @mash_clear.image.draw_text(0, 0, "\\C[2]CLEAR")
    @mash_clear.z = 120
    @lightup_cnt = 0
    @mash_buf = Image.new(mash_gauge_width, mash_gauge_height)
  end
  # 戦闘システムのキャプション
  def system_cap
    return "Mash Arrows!"
  end
  # 連打ゲージの幅を取得
  def mash_gauge_width
    @mash_gauge_img.instance_of?(Image) ? @mash_gauge_img.width : 0
  end
  # 連打ゲージの高さを取得
  def mash_gauge_height
    @mash_gauge_img.instance_of?(Image) ? @mash_gauge_img.height : 0
  end
  # Imageオブジェクトの描画開始位置
  def moving_val
    return MashGaugeMask.to_f * (BattleManager.release_number.to_f / BattleManager.make_mash_num.to_f)
  end
  # 連打ゲージ処理
  def update_mash_gauge_image
    w = mash_gauge_width
    h = mash_gauge_height
    return if w <= 0 || h <= 0 || @mash_gauge_img.nil?

    # 1) 使い回しバッファをサイズ固定で確保（破棄しない）
    ensure_mash_buf(w, h)
    buf = @mash_buf
    buf.clear

    # 2) 成功時の色替えは一度だけ作ってキャッシュ（見た目は元のまま）
    src_img = if @success
                 @mash_gauge_tint ||= @mash_gauge_img.change_hls(90, 0, 0)
               else
                 @mash_gauge_img
               end

    # 3) 元コードと同じ矩形で貼る（引数そのまま）
    buf.copy_rect(
      0, 0,                                  # dest_x, dest_y
      src_img,
      MashGaugeMask - moving_val, 0,         # src_x, src_y
      MashGaugeMask + MashGaugeWidth, h      # src_w, src_h
    )

    # 4) スプライトには常に同じバッファを参照させる（disposeしない）
    @mash_gauge.image = buf unless @mash_gauge.image.equal?(buf)

    # 5) ライト位置・クリア文字は元のまま
    @lightup_sprite.x = (212*Const::Scale) + (moving_val*Const::Scale) - LightImgMargin
    if @success
      @mash_clear.image.clear
      @mash_clear.image.draw_text(0, 0, "\\C[3]CLEAR")
    end

    # 6) 描画更新
    @mash_gauge_bk.update; @mash_gauge_bk.draw
    @mash_gauge.update;    @mash_gauge.draw
    @mash_clear.update;    @mash_clear.draw
  end
  def ensure_mash_buf(w, h)
  if @mash_buf.nil? || !@mash_buf.instance_of?(Image) || @mash_buf.width != w || @mash_buf.height != h
    @mash_buf&.dispose
    @mash_buf = Image.new(w, h)
  end
end
  # 更新
  def update
    super
    update_mash_gauge_image if !@mash_gauge_img.nil?
  end
  # アクション中画面更新
  def action_update
    super
    @lightup_sprite.update
    @lightup_sprite.draw
  end
  # コマンド入力時処理
  def command_input
    @lightup_sprite.alpha = 255
    @lightup_sprite.scale_x = 1.2
    @lightup_sprite.scale_y = 1.2
  end
  # コマンドエフェクト消滅処理
  def command_lightdown
    @lightup_sprite.alpha = 50
    @lightup_sprite.scale_x = 1
    @lightup_sprite.scale_y = 1
  end
  # コマンドの初期化
  def co_clear
    super
    @lightup_sprite.alpha = 50
    @lightup_sprite.scale_x = 1
    @lightup_sprite.scale_y = 1
    @mash_clear.image.clear
    @mash_clear.image.draw_text(0, 0, "\\C[2]CLEAR")
  end
  # 解放処理
  def dispose
    @mash_gauge_tint&.dispose
    @mash_gauge_tint = nil

    # @mash_gauge.image が @mash_buf と同一なら、ここで破棄しない
    if @mash_gauge.image.instance_of?(Image) && !@mash_gauge.image.equal?(@mash_buf)
      @mash_gauge.image.dispose
    end
    @mash_buf&.dispose
    @mash_buf = nil

    @mash_rt&.dispose if defined?(@mash_rt)
    @mash_rt = nil

    @lightup_sprite.image.dispose
    @lightup_sprite.dispose
    @lightup_sprite.vanish
    @mash_gauge_bk.image.dispose
    @mash_gauge_bk.dispose
    @mash_gauge_bk.vanish
    @mash_gauge.dispose
    @mash_gauge.vanish
    @mash_gauge_img.dispose
    @mash_clear.image.dispose
    @mash_clear.dispose
    @mash_clear.vanish
    @lightup_sprite = nil
    @mash_gauge_bk = nil
    @mash_gauge = nil
    @mash_gauge_img = nil
    @mash_clear = nil
    super
  end
end
