#-----------------------------------------------------
# Scene_SwitchOperater
# スイッチの管理を行うシーンクラス（デバッグ用）
#-----------------------------------------------------
class Scene_SwitchOperater < Scene_Base
  # 初期化
  def initialize(*ext)
    super
    create_background
  end
  # 全てのウィンドウを作成
  def create_all_windows
    super
    create_separate_window
    create_section_window
  end
  # 個別スイッチリストウィンドウの作成
  def create_separate_window
    @windows[:separate] = Window_SwitchSeparate.new
    @windows[:separate].set_handler(:ok, method(:separate_ok))
    @windows[:separate].set_handler(:cancel, method(:separate_cancel))
    @windows[:separate].switch_list = SceneManager.stacks.last.switch_list
    @windows[:separate].refresh
  end
  # 30区切りスイッチリストウィンドウの作成
  def create_section_window
    @windows[:section] = Window_SwitchSection.new
    @windows[:section].set_handler(:ok, method(:section_ok))
    @windows[:section].set_handler(:cancel, method(:return_scene))
    @windows[:section].refresh
    @windows[:section].separate = @windows[:separate]
    @windows[:section].active
  end
  # 背景を作成
  def create_background
    @bg= Sprite_Base.new(0, 0)
    @bg.image = Image.new(Const::AppWidth, Const::AppHeight, C_BLACK)
  end
  # セクション選択
  def section_ok
    @windows[:section].deactive
    @windows[:separate].active
    @windows[:separate].top = @windows[:section].item
    @windows[:separate].select(0)
  end
  # 終了
  def return_scene
    SceneManager.return
  end
  # スイッチ操作
  def separate_ok
    $game_switches[@windows[:separate].item] ^= true
    @windows[:separate].refresh
  end
  # スイッチ管理画面OFF
  def separate_cancel
    @windows[:separate].deactive
    @windows[:section].active
  end
  # 更新
  def update
    @bg.update
    @bg.draw
    super
  end
  # 解放
  def dispose
    super
    @bg.dispose
    @bg = nil
  end
end
