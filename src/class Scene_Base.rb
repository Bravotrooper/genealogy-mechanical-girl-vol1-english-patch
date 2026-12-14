#-----------------------------------------------------
# Scene_Base
# シーンオブジェクトのスーパークラス。
# ゲームの動作管理はすべてシーンオブジェクトにより行われ、
# シーンの更新はSceneManagerにて行われる。
# ====================================================
# 180313: ウェイト機能(ウィンドウ操作・描画を無効化)をテスト導入
#-----------------------------------------------------

class Scene_Base
  # 初期化
  def initialize(*ext)
    @wait_duration = 0
    create_all_windows
  end
  # ウィンドウの作成
  def create_all_windows
    @windows = {}
  end
  # ウェイト
  def wait(duration)
    @wait_duration = duration
  end
  # ウェイト中か？
  def wait?
    @wait_duration > 0
  end
  # 更新
  def update
    update_basic
    update_all_windows if !wait?
  end
  # 解放処理
  def dispose
    @windows.each{|key, window| window.dispose }
    @windows = nil
    @wait_duration = 0
  end
  # 基本更新
  def update_basic
    @wait_duration = [@wait_duration - 1, 0].max
  end
  # ウィンドウの更新
  def update_all_windows
    @windows.each{|key, window| window.update}
  end
  # 画面遷移にかけるフレーム数の取得
  def transition_count
    return 10
  end
end
