#-----------------------------------------------------
# Scene_Title
# タイトルのシーンクラス
#-----------------------------------------------------
TitleSetupTime = 21
class Scene_Title < Scene_Base
  # 初期化
  def initialize(*ext)
    DataManager.init
    VEffect.init
    @title_setup_cnt = 0
    super
    create_background
    create_version
    play_bgm
  end
  # 全てのウィンドウを作成
  def create_all_windows
    super
    create_presskey_window
    create_command_window
  end
  # presskeyウィンドウを作成
  def create_presskey_window
    @windows[:presskey] = Window_Presskey.new(Const::AppWidth - 350, 430, 350)
    @windows[:presskey].add_command("P u s h   s e l e c t   k e y", :presskey, method(:command_presskey))
    @windows[:presskey].deactive
    @windows[:presskey].refresh
    @windows[:presskey].alpha = 0
    @windows[:presskey].setup_start
  end
  # コマンドウィンドウを作成
  def create_command_window
    @windows[:command] = Window_Title.new(Const::AppWidth - 282, 305, 400)
    @windows[:command].add_command("CONTINUE. Continue from Save", :load_game, method(:command_load_game)) if DataManager.save_file_exists?
    @windows[:command].add_command("START. Start from Beginning", :new_game, method(:command_new_game))
    @windows[:command].add_command("GALLERY. Recollection", :gallery, method(:command_gallery))
    @windows[:command].add_command("OPTION. Settings", :option, method(:command_option))
    @windows[:command].add_command("EXIT. Exit", :exit, method(:command_return_desktop))
    @windows[:command].add_command("DEBUG. Debug", :exit, method(:command_debug)) if $debug_mode
    @windows[:command].deactive
    @windows[:command].refresh
    @windows[:command].setup_start
  end
  # 背景を作成
  def create_background
    id = 0
    id = $system.title_bg if $system.title_bg
    @bg = Sprite_Pis.new("data/img/title/" + id.to_s + ".pis", 0, 0, TitleSetupTime)
    @bg.scale_x = 1
    @bg.scale_y = 1
  end
  # バージョン表記を作成
  def create_version
    @sprite_ver = Sprite_Base.new(10, 5)
    @sprite_ver.image = Image_Message.new(200, 20, :orbi)
    @sprite_ver.image.default_size = 14
    @sprite_ver.image.draw_text(0, 0, "ver." + Const::AppVerision)
  end
  # BGMを再生
  def play_bgm
    Audio.play_bgm(:title, './data/snd/bgm/title.wav')
  end
  # PressKey
  def command_presskey
    @windows[:presskey].visible = false
    @windows[:presskey].deactive
    @windows[:command].active
  end
  # はじめから
  def command_new_game
    Audio.stop_bgm
    Audio.delete_bgm(:title)
    DataManager.setup_newgame
    SceneManager.goto(Scene_Map, :black, $player.init_pos[:map])
    SceneManager.clear
  end
  # つづきから
  def command_load_game
    SceneManager.call(Scene_Load)
  end
  # ギャラリー
  def command_gallery
    SceneManager.call(Scene_RecollectRoom)
  end
  # オプション
  def command_option
    $shortcut_key = 3
    SceneManager.call(Scene_Menu)
  end
  # デバッグ
  def command_debug
    SceneManager.goto(Scene_Debug)
  end
  # 終了
  def command_return_desktop
    SceneManager.exit
  end
  # コマンドウィンドウ-キャンセル
  def command_cancel
    @windows[:presskey].deactive
    @windows[:presskey].visible = false
    @windows[:command].active
  end
  # 更新
  def update
    @bg.update
    @bg.draw
    if @bg.frc >= TitleSetupTime
      @sprite_ver.draw
      super
    end
  end
  # 解放処理
  def dispose
    super
    @bg.dispose
    @bg = nil
    @sprite_ver.dispose
    @sprite_ver = nil
    Audio.stop_bgm
    Audio.delete_bgm(:title)
  end
end
