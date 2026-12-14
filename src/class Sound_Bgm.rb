#-----------------------------------------------------
# class Sound_Bgm
# dxrubyのclass Soundを利用して、
# BGMの再生・停止・プロパティ管理を行うクラス。
#-----------------------------------------------------
class Sound_Bgm < Sound
  # 初期化
  # private_vlmは0~100で指定
  def initialize(path, private_vlm = DEFAULT_DVOLUME)
    @path = path # セーブ用パス保持
    @private_vlm = private_vlm
    super(path)
    self.set_volume(@private_vlm, 0)
    self.loop_count = -1
  end
  # ボリュームセット
  def set_volume(volume, time = 0, fade = false, rate = nil)
    if fade
      super(volume.to_i, time)
    else
      #レートを直接指定（戦闘用SE処理）
      rate = volume.to_f / 100.0 * optional_volume_rate if rate.nil?
      vlm = Audio.convert_volume_rate(rate)
      super(vlm.to_i, time)
      return vlm.to_i
    end
  end
  # 現在のボリュームを取得
  def get_volume
    rate = 100.to_f / 100.0 * optional_volume_rate
    vlm = Audio.convert_volume_rate(rate)
    return vlm.to_i
  end
  # BGM音量・マスター音量を適用した比率
  def optional_volume_rate
    Audio.rate_master_volume * Audio.rate_bgm_volume
  end
  # ボリュームリセット
  def volume_reset
    self.set_volume(@private_vlm, 0)
  end
  # パスの取得
  def path?
    return @path
  end
end
