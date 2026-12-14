#-----------------------------------------------------
# Scene_CG
# CGの表示を行うシーンクラス
#-----------------------------------------------------
class Scene_CG < Scene_Base
  def initialize(array)
    id = array[0]
    array.shift
    @extra_mode = array[-1] == :ex
    @spriteset = Spriteset_Enemy.new(id, array)
    super
  end
  # 全てのウィンドウを作成
  def create_all_windows
    super
    create_UI
    create_help_window
    create_motion_window
  end
  # UIを作成
  def create_UI
    @sprite = {}
    # 上部ライン---------------------------#
    @sprite[:u_line] = Sprite_Base.new(0,0)
    @sprite[:u_line].image = Image.new(Const::AppWidth,5)
    @sprite[:u_line].image.line(0, 3, Const::AppWidth, 3, C_WHITE)
    @sprite[:u_line].z = 95
    # 下部ライン---------------------------#
    @sprite[:d_line] = Sprite_Base.new(0,Const::AppHeight - 5)
    @sprite[:d_line].image = Image.new(Const::AppWidth,3)
    @sprite[:d_line].image.line(0, 0, Const::AppWidth, 0, C_WHITE)
    @sprite[:d_line].z = 95
    # 左上コマンド-------------------------#
    @sprite[:l_cmd] = Sprite_Base.new(5, 5)
    @sprite[:l_cmd].image = Image.load($game_directory + '/data/img/menu/cg_cmd.png')
    @sprite[:l_cmd].z = 120
    # 右下コマンド-------------------------#
    @sprite[:r_cmd] = Sprite_Base.new(0, Const::AppHeight - 27)
    @sprite[:r_cmd].image = Image.load($game_directory + '/data/img/menu/cg_con_cmd.png')
    @sprite[:r_cmd].z = 120
  end
  # ヘルプウィンドウを作成
  def create_help_window
    @windows[:help] = Window_CGHelp.new(Const::AppWidth, 0, 200, 50)
    @windows[:help].x = Const::AppWidth - @windows[:help].width
    @windows[:help].z = 100
  end
  # 選択コマンドウィンドウの作成
  def create_motion_window
    @windows[:motion] = Window_CG.new(0, -200)
    @windows[:motion].add_command("", :stand_0)
    @windows[:motion].add_command("", :stand_1)
    @windows[:motion].add_command("", :stand_2)
    @windows[:motion].add_command("", :stand_3)
    @windows[:motion].add_command("", :attack_0)
    @windows[:motion].add_command("", :attack_1)
    @windows[:motion].add_command("", :attack_2)
    @windows[:motion].add_command("", :attack_3)
    @windows[:motion].add_command("", :ejec_0)
    @windows[:motion].add_command("", :ejec_1)
    @windows[:motion].add_command("", :ejec_2)
    @windows[:motion].add_command("", :ejec_3)
    @windows[:motion].set_handler(:console, method(:display_console))
    @windows[:motion].set_handler(:fps, method(:chg_fps))
    @windows[:motion].set_handler(:sperm, method(:chg_sperm))
    @windows[:motion].set_handler(:ok, method(:chg_pattern))
    @windows[:motion].set_handler(:cancel, method(:return_scene))
    @windows[:motion].help_window = @windows[:help]
    @windows[:motion].spriteset = @spriteset
    @windows[:motion].active
  end
  # コンソール表示／非表示（ヘルプウィンドウの表示／非表示）
  def display_console
    return if VEffect.draw_loading?
    @windows[:help].visible = !@windows[:help].visible?
    @sprite.each{|key, spr| spr.visible = @windows[:help].visible?}
  end
  # FPS変更
  def chg_fps
    Audio.play_cursor
    if @spriteset.fps - 1 < 3
      @spriteset.fps = 5
    else
      @spriteset.fps = @spriteset.fps - 1
    end
  end
  # ぶっかけ状態変更
  def chg_sperm
    Audio.play_cursor
    @spriteset.sperm = @spriteset.sperm == 0 ? 1 : 0
  end
  # パターンの変更
  def chg_pattern
    return if @extra_mode
    @windows[:motion].chg_pattern
    @windows[:motion].update_help
  end
  # 回想部屋に戻る
  def return_scene
    return if VEffect.draw_loading?
    SceneManager.return
  end
  # 基本更新
  def update_basic
    super
    if !VEffect.draw_loading? && !Audio.bgm_list_has_key?(:recollect)
      Audio.play_recollect(@spriteset.enemy_id)
    end
    @sprite.each{|key, spr| spr.draw }
    @spriteset.update
  end
  # 解放処理
  def dispose
    super
    Audio.delete_bgm(:recollect)
    Audio.play_bgm_list(:title)
    @sprite.each{|key, spr|
      spr.dispose
      spr.vanish
    }
    @sprite = nil
    @spriteset.dispose
    @spriteset = nil
  end
end
