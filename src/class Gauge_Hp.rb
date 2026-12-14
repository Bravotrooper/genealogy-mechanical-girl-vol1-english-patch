#-----------------------------------------------------
# class Gauge_hp
# オーガズムメータを描画するクラス
#-----------------------------------------------------

class Gauge_Hp < Gauge_Horz
  # HPのレートを算出
  def rate
    return $player.hp.to_f / $player.mhp.to_f
  end
  # ゲージ前景画像のパス
  def path_gaugepk_image
    return super + "/data/img/battle/gauge_hp_pk.png"
  end
  # ゲージ画像のパス
  def path_gauge_image
    return super + "/data/img/battle/gauge_hp.png"
  end
  # ゲージ背景画像のパス
  def path_gaugebk_image
    return super + "/data/img/battle/gauge_hp_bk.png"
  end
end
