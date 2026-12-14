#-----------------------------------------------------
# Audio_Data
# オーディオ情報を保有するクラス。
#-----------------------------------------------------

class Audio_Data
  attr_reader   :now_play
  # 初期化
  def initialize
    @se = {
      command1:       "command1",
      type:           "font_type",
      heartbeat:      "heartbeat",
      buzzer:         "buzzer",
      cancel:         "cancel",
      damege1:        "damege1",
      damege2:        "damege2",
      miss:           "miss",
      ok:             "ok",
      select:         "select",
      success:        "success",
      sperm1:         "sperm1",
      victory:        "victory",
      defeat:         "defeat"
    }
    se_set
    Audio.set_init_volume
    @now_play = []
    @special_bgm = "" # 特殊BGM(イベント用)のサウンドファイルアドレス
  end
  # SEの設定
  def se_set
    @se.each{|key, path|
      Audio.add_se_list(key, $game_directory + '/data/snd/se/' + path + ".wav", 1)
    }
  end
  # 特殊BGM(イベント用)の再生
  def play_special_bgm(address = "")
    @special_bgm = address if !address.empty?
    Audio.delete_bgm(:map)
    Audio.play_bgm(:event, @special_bgm) if has_special_bgm?
  end
  # 特殊BGM(イベント用)が設定されているか？
  def has_special_bgm?
    !@special_bgm.empty?
  end
  # 特殊BGMの停止
  def stop_special_bgm
    Audio.stop_bgm(:event, @special_bgm)
    @special_bgm = ""
  end
  # 現在再生中のBGMを設定
  def set_now_play(bgm)
    @now_play = bgm
  end
end
