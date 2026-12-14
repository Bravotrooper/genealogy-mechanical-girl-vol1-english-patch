#-----------------------------------------------------
# Scene_ExtraCG
# ExtraCGの表示を行うシーンクラス
# 攻撃パターンが存在しない表情変化のみのpisの閲覧
#-----------------------------------------------------
class Scene_ExtraCG < Scene_CG
  def initialize(array)
    id = array[0]
    array.shift
    @spriteset = Spriteset_ExtraEnemy.new(id, array)
    @wait_duration = 0
    create_all_windows
  end
  # UIを作成
  def create_UI
    @sprite = {}
    # 上部ライン---------------------------#
    @sprite[:u_line] = Sprite_Base.new(0,0)
    @sprite[:u_line].image = Image.new(Const::AppWidth,5)
    @sprite[:u_line].image.line(0, 3, Const::AppWidth, 3, C_WHITE)
    @sprite[:u_line].z = 95
    # 左上コマンド-------------------------#
    @sprite[:l_cmd] = Sprite_Base.new(5, 5)
    @sprite[:l_cmd].image = Image.load($game_directory + '/data/img/menu/cg_cmd.png')
    @sprite[:l_cmd].z = 120
    # 右下コマンド-------------------------#
    @sprite[:r_cmd] = Sprite_Base.new(0, Const::AppHeight - 27)
    @sprite[:r_cmd].image = Image.load($game_directory + '/data/img/menu/excg_con_cmd.png')
    @sprite[:r_cmd].z = 120
  end
  # 選択コマンドウィンドウの作成
  def create_motion_window
    @windows[:motion] = Window_ExtraCG.new(0, -200)
    @windows[:motion].add_command("", :stand_0)
    @windows[:motion].add_command("", :stand_1)
    @windows[:motion].add_command("", :stand_2)
    @windows[:motion].add_command("", :stand_3)
    @windows[:motion].set_handler(:console, method(:display_console))
    @windows[:motion].set_handler(:fps, method(:chg_fps))
    @windows[:motion].set_handler(:cancel, method(:return_scene))
    @windows[:motion].help_window = @windows[:help]
    @windows[:motion].spriteset = @spriteset
    @windows[:motion].active
  end
end
