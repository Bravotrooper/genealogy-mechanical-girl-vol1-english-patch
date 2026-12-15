#-----------------------------------------------------
# Scene_Menu
# メニューのシーンクラス
#-----------------------------------------------------

class Scene_Menu < Scene_Base
  # 初期化
  def initialize(*ext)
    super
    @background = Sprite_Base.new(0, 0)
    @background.image = Image.load($game_directory + "/data/img/menu/menu_bk.png")
    @background.z = -10
    shortcut_check
  end
  # ショートカットキーから呼ばれたか？
  def shortcut_check
    case $shortcut_key
    when 1 # セーブ
      @windows[:menucommand].select(0)
      command_save
    when 3 # 設定
      @windows[:menucommand].select(1)
      command_option
    when 4 # シャットダウン
      @windows[:menucommand].select(3)
      command_exit
    end
  end
  # 全てのウィンドウを作成
  def create_all_windows
    super
    create_help_window
    create_command_window
    create_chapter_window
    create_option_window
    create_graphic_window
    create_config_window
    create_key_window
    create_mode_window
    create_save_window
    create_exit_window
    create_tutorial_window
  end
  # ヘルプウィンドウの作成
  def create_help_window
    @windows[:help] = Window_Help.new(400, 560, 635, 80)
  end
  # コマンドウィンドウの作成
  def create_command_window
    @windows[:menucommand] = Window_MenuCommand.new(23*Const::Scale, 77*Const::Scale, 200)
    @windows[:menucommand].add_command("Save", :save, method(:command_save))
    @windows[:menucommand].add_command("Options", :option, method(:command_option))
    @windows[:menucommand].add_command("Phase Check", :phase, method(:command_phase))
    @windows[:menucommand].add_command("System Guide", :tuto, method(:command_tuto))
    @windows[:menucommand].add_command("Exit", :exit, method(:command_exit))
    @windows[:menucommand].set_handler(:cancel, method(:return_scene))
    @windows[:menucommand].help_window = @windows[:help]
    @windows[:menucommand].active
  end
  #セーブ
  def create_save_window
    @windows[:file] = Window_File.new(400,91,635,335)
    @windows[:file].set_handler(:ok, method(:file_ok))
    @windows[:file].set_handler(:cancel, method(:file_cancel))
    @windows[:file].display_up_down = true
    @windows[:file].up_down_img_xy(nil,86,nil,549)
    @windows[:file].refresh
    @windows[:file].visible = false
    ls = DataManager.last_savefile_index
    if ls
      if ls == 0
        @windows[:file].select(1)
      else
        @windows[:file].select(ls)
      end
    else
      @windows[:file].select(1)
    end
  end
  #チャプター
  def create_chapter_window
    @windows[:chapter] = Window_Chapter.new(20,43,Const::AppWidth,Const::AppHeight,"phase")
    @windows[:chapter].set_handler(:cancel, method(:chapter_cancel))
    @windows[:chapter].refresh
    @windows[:chapter].visible = false
  end
  # オプションウィンドウの作成
  def create_option_window
    @windows[:option] = Window_Option.new(400,80)
    @windows[:option].add_command("Clothing", :graphic, method(:command_graphic))
    @windows[:option].add_command("System", :setting, method(:command_setting))
    @windows[:option].add_command("Keys", :config, method(:command_config))
    @windows[:option].add_command("Difficulty", :mode, method(:command_mode))
    @windows[:option].set_handler(:cancel, method(:option_cancel))
    @windows[:option].help_window = @windows[:help]
    @windows[:option].visible = false
  end
  # チュートリアルウィンドウの作成
  def create_tutorial_window
    @windows[:tuto] = Window_Tutorial.new(400,91,635)
    @windows[:tuto].add_command("Losing Habit System - HOD SYSTEM", :habit, method(:tuto_ok))
    @windows[:tuto].add_command("Mash the buttons and endure! - MASHING BATTLE", :mash, method(:tuto_ok))
    @windows[:tuto].add_command("Choose right, resist temptation! - SELECT BATTLE", :qte, method(:tuto_ok))
    @windows[:tuto].add_command("Stop at the right time! - TARGET BATTLE", :qte, method(:tuto_ok))
    @windows[:tuto].set_handler(:cancel, method(:tuto_cancel))
    @windows[:tuto].visible = false
    @display_tuto = false
  end
  # 戦闘グラフィックウィンドウの作成
  def create_graphic_window
    @windows[:graphic] = Window_MenuGraphic.new(400,140,635,300)
    @windows[:graphic].set_handler(:cancel, method(:graphic_cancel))
    @windows[:graphic].help_window = @windows[:help]
    @windows[:graphic].refresh
    @windows[:graphic].visible = false
  end
  # コンフィグウィンドウの作成
  def create_config_window
    @windows[:setting] = Window_MenuConfig.new(400,140,635,300)
    @windows[:setting].set_handler(:cancel, method(:setting_cancel))
    @windows[:setting].help_window = @windows[:help]
    @windows[:setting].refresh
    @windows[:setting].visible = false
  end
  # キーコンフィグウィンドウの作成
  def create_key_window
    @windows[:config] = Window_KeyConfig.new(400,140,635,280)
    @windows[:config].set_handler(:cancel, method(:config_cancel))
    @windows[:config].display_up_down = true
    @windows[:config].up_down_img_xy(nil,135,nil,515)
    @windows[:config].refresh
    @windows[:config].help_window = @windows[:help]
    @windows[:config].visible = false
  end
  #モード
  def create_mode_window
    @windows[:mode] = Window_Mode.new(400,140,635,300)
    @windows[:mode].set_handler(:cancel, method(:mode_cancel))
    @windows[:mode].refresh
    @windows[:mode].help_window = @windows[:help]
    @windows[:mode].visible = false
  end
  #エグジット
  def create_exit_window
    @windows[:exit] = Window_Exit.new(400,260,635,300)
    @windows[:exit].add_command("Return to Title", :title, method(:command_title))
    @windows[:exit].add_command("Shutdown", :shutdown, method(:command_shutdown))
    @windows[:exit].add_command("Return to Menu", :cancel, method(:exit_cancel))
    @windows[:exit].set_handler(:cancel, method(:exit_cancel))
    @windows[:exit].visible = false
  end
  # 基本更新
  def update_basic
    super
    @background.update
    @background.draw
    @windows[:chapter].chg_dp_hint if Key.push?(:log)
    if @display_tuto && (Key.push?(:ok) || Key.push?(:cancel))
      @windows[:tuto].active
      VEffect.delete_b_picture
      @display_tuto = false
    end
  end
  # ファイルウィンドウ
  def command_save
    @windows[:menucommand].deactive
    @windows[:file].visible = true
    @windows[:file].active
  end
  # ファイル操作
  def file_ok
    if @windows[:file].index != 0
      Audio.play_ok
      DataManager.save_game(@windows[:file].index)
      @windows[:file].refresh
    else
      Audio.play_buzzer
    end
  end
  # ファイルウィンドウキャンセル
  def file_cancel
    @windows[:file].visible = false
    @windows[:file].deactive
    @windows[:menucommand].active
  end
  # チャプターカテゴリウィンドウ
  def command_phase
    @windows[:menucommand].deactive
    @windows[:menucommand].visible = false
    @windows[:help].visible = false
    @windows[:chapter].visible = true
    @windows[:chapter].active
  end
  # チャプターウィンドウキャンセル
  def chapter_cancel
    @windows[:chapter].visible = false
    @windows[:chapter].deactive
    @windows[:menucommand].visible = true
    @windows[:help].visible = true
    @windows[:menucommand].active
  end
  # チュートリアルカテゴリウィンドウ
  def command_tuto
    @windows[:menucommand].deactive
    @windows[:tuto].visible = true
    @windows[:tuto].active
  end
  # チュートリアルウィンドウキャンセル
  def tuto_cancel
    @windows[:tuto].visible = false
    @windows[:tuto].deactive
    @windows[:menucommand].active
  end
  # チュートリアル表示
  def tuto_ok
    @windows[:tuto].deactive
    Audio.play_ok
    case @windows[:tuto].index
    when 0 ; VEffect.load_b_picture($game_directory + "/data/img/objects/habit_desc.png")
    when 1 ; VEffect.load_b_picture($game_directory + "/data/img/battle/tutomash.pis")
    when 2 ; VEffect.load_b_picture($game_directory + "/data/img/battle/tutoqte.pis")
    when 3 ; VEffect.load_b_picture($game_directory + "/data/img/battle/tutohold.pis")
    end
    VEffect.show_b_picture
    @display_tuto = true
  end
  # オプションウィンドウ表示
  def command_option
    @windows[:menucommand].deactive
    @windows[:option].dp_line = true
    @windows[:option].visible = true
    @windows[:option].active
  end
  # グラフィック指定ウィンドウ
  def command_graphic
    @windows[:graphic].select(0)
    @windows[:graphic].refresh
    @windows[:option].deactive
    @windows[:graphic].visible = true
    @windows[:graphic].active
  end
  # グラフィック指定ウィンドウキャンセル
  def graphic_cancel
    @windows[:graphic].visible = false
    @windows[:graphic].deactive
    @windows[:option].active
  end
  # 設定ウィンドウ
  def command_setting
    @windows[:setting].select(0)
    @windows[:setting].refresh
    @windows[:option].deactive
    @windows[:setting].visible = true
    @windows[:setting].active
  end
  # 設定ウィンドウキャンセル
  def setting_cancel
    @windows[:setting].visible = false
    @windows[:setting].deactive
    @windows[:option].active
  end
  # キーコンフィグウィンドウ
  def command_config
    @windows[:config].select(0)
    @windows[:config].refresh
    @windows[:option].deactive
    @windows[:config].visible = true
    @windows[:config].active
  end
  # コンフィグウィンドウキャンセル
  def config_cancel
    @windows[:config].visible = false
    @windows[:config].deactive
    @windows[:option].active
  end
  # モードウィンドウ
  def command_mode
    @windows[:mode].select($system.game_level)
    @windows[:mode].refresh
    @windows[:option].deactive
    @windows[:mode].visible = true
    @windows[:mode].active
  end
  # モードウィンドウキャンセル
  def mode_cancel
    @windows[:mode].visible = false
    @windows[:mode].deactive
    @windows[:option].active
  end
  # オプションウィンドウキャンセル
  def option_cancel
    unless $shortcut_key == 3
      @windows[:option].dp_line = false
      @windows[:option].visible = false
      @windows[:option].select(0)
      @windows[:option].deactive
      @windows[:menucommand].active
    else
      return_scene
    end
  end
  # エグジットウィンドウ
  def command_exit
    @windows[:menucommand].deactive
    @windows[:exit].select(0)
    @windows[:exit].visible = true
    @windows[:exit].active
  end
  # タイトルへ戻る
  def command_title
    Audio.init
    SceneManager.clear
    DataManager.remove_temp
    FileUtils.mkdir_p($game_directory + "/save/temp")
    SceneManager.goto(Scene_Title)
    DataManager.init
    VEffect.init
  end
  # ゲームを終了する
  def command_shutdown
    SceneManager.exit
  end
  # キャンセル
  def exit_cancel
    @windows[:exit].visible = false
    @windows[:exit].deactive
    @windows[:menucommand].active
  end
  # 終了
  def return_scene
    Audio.play_cancel
    SceneManager.return
  end
  # 解放
  def dispose
    super
    @background.dispose
    @background = nil
  end
end
