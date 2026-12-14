#-----------------------------------------------------
# Scene_Load
# ロードのシーンクラス
# 2019.06.09 レベルの廃止、常にLv.1に
#-----------------------------------------------------
class Scene_Load < Scene_Base
  # 初期化
  def initialize(*ext)
    super
    create_background
  end
  # 全てのウィンドウを作成
  def create_all_windows
    super
    @windows[:load] = Window_File.new(215,85,620,430)
    @windows[:load].set_handler(:ok, method(:file_ok))
    @windows[:load].set_handler(:cancel, method(:file_cancel))
    @windows[:load].refresh
    @windows[:load].active
    ls = DataManager.last_savefile_index
    if ls
      @windows[:load].select(ls)
    else
      @windows[:load].select(0)
    end
  end
  # 背景を作成
  def create_background
    @bg = Sprite_Base.new(0, 0)
    @bg.image = Image.load($game_directory + "/data/img/menu/menu_bk.png")
    @bg.z = -10
  end
  # ロード
  def file_ok
    load_data = DataManager.load_game(@windows[:load].index)
    if load_data
      # Window_Load#load_fileがロード失敗時にfalseを返すことを利用し
      # 存在しないファイルを選択したときのエラーを回避する
      $player.on_after_load
      SceneManager.goto(Scene_Map, :black, $player.map_id, load_data, $audio.now_play)
      SceneManager.clear
      Audio.stop_bgm
      Audio.delete_bgm(:title)
    end
  end
  # ロードキャンセル
  def file_cancel
    Audio.play_cancel
    SceneManager.return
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
