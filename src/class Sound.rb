#-----------------------------------------------------
# class Sound
# dxrubyの既存のclass Soundにメソッドを追加し、
# 子クラスをrequireする。
#-----------------------------------------------------



class Sound
  # フェードアウト
  def fadeout(vlm)
    self.set_volume(vlm, 0, true)
  end
end
