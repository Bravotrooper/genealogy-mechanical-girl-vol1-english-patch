#-----------------------------------------------------
# class Gauge_Vert
# 縦方向のゲージを描画するクラス。
# 描画は幅固定、下が０、上がMAXの縦方向
# ====================================================
# ※画像なしのゲージに対応するため、
# Gauge_Baseをスーパークラスとして制作予定
#-----------------------------------------------------

class Gauge_Vert < Gauge_Horz
  # 描画に用いるImageオブジェクトの幅
  def width_for_draw
    return width
  end
  # 描画に用いるImageオブジェクトの高さ
  def height_for_draw
    return height * rate
  end
  # ゲージ作成
  def update_gauge_image
    return if @meter_moving
    w = width
    h = height
    draw_h = height_for_draw
    draw_w = width_for_draw  # 通常は w と同じ。横方向に制限があるなら尊重
    ensure_rt(w, h)
    @rt.clear
    # 下から上に満たす想定：コピー元/先とも下端基準
    img_h  = @image.height
    src_y  = img_h - draw_h   # 元画像の下端から draw_h 分
    dest_y = h     - draw_h   # RTの下端から draw_h 分
    changed = (@current_gauge_height != dest_y)
    # 高さが変わったフレームだけ色替えキャッシュを使う（毎回 change_hls しない）
    if changed
      ensure_tint_cache
      src_img = case @damage_type
                when :normal then (@tint_normal || @image)
                when :slip   then (@tint_slip   || @image)
                else               @image
                end
    else
      src_img = @image
    end
    # 必要範囲だけコピー（幅は draw_w、高さは draw_h）
    @rt.copy_rect(
      0,        dest_y,        # dest_x, dest_y
      src_img,
      0,        src_y,         # src_x,  src_y
      draw_w,   draw_h         # src_w,  src_h
    )
    # スプライトが別のImageを掴んでいたら一度だけ差し替える
    @s.image = @rt unless @s.image.equal?(@rt)
    # 次回の差分判定用
    @current_gauge_height = dest_y
  end
end
