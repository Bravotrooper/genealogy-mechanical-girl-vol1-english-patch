#-----------------------------------------------------
# class Sound_SE
# dxrubyのclass Sound_Bgmを利用して、
# SEの再生・停止・プロパティ管理を行うクラス。
#-----------------------------------------------------
class Sound_SE < Sound_Bgm
  # 初期化
  # private_vlmは0~100で指定
  def initialize(path, private_vlm = DEFAULT_DVOLUME, count)
    @private_vlm = private_vlm
    super(path)
    self.set_volume(@private_vlm, 0)
    self.loop_count = count
  end
  # SE音量・マスター音量を適用した比率
  def optional_volume_rate
    Audio.rate_master_volume * Audio.rate_se_volume
  end
end
