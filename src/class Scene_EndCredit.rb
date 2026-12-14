#-----------------------------------------------------
# Scene_EndCredit
# エンドクレジット表記を行うシーンクラス
#-----------------------------------------------------
class Scene_EndCredit < Scene_Base
  # 全てのウィンドウを作成
  def create_all_windows
    super
    create_writings_window
    play_bgm
  end
  # 個別スイッチリストウィンドウの作成
  def create_writings_window
    @windows[:end] = Window_EndCredit.new(200, 80, 660, 380)
    @windows[:end].set_handler(:return, method(:return_scene))
    @windows[:end].refresh
  end
  # マップへ戻る
  def return_scene
    Audio.fadeout_bgm(:end, 30)
    SceneManager.return
  end
  # BGMを再生
  def play_bgm
    Audio.play_bgm(:end, './data/snd/bgm/ending.wav')
  end
  # 更新
  def update
    super
  end
  # 解放
  def dispose
    Audio.delete_bgm(:end)
    super
  end
end
