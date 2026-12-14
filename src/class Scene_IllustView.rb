#-----------------------------------------------------
# Scene_IllustView
# 一枚絵の表示を行うシーンクラス
#-----------------------------------------------------
class Scene_IllustView < Scene_CG
  ZoomMax = 3.0
  ZoomSpeed = 0.01
  ZoomMoveSpeed = 3.0
  EjacGaugeMax = 1000.0
  def initialize(array)
    @enemy_id = array[0]
    @illust_image = Pis.load($game_directory + sprintf("/data/img/enemy/%03d/0.pis", @enemy_id))
    @wait_duration = 0
    @now_index = 0
    @zoom_level = 1.0
    @ejec_gauge = 0
    @ejec_phase = 0
    # @heartbeat_cnt = 0
    @ejec_setup = false
    @ejectioning = false
    create_all_windows
    create_illust_sprite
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
    @sprite[:r_cmd].image = Image.load($game_directory + '/data/img/menu/illust_con_cmd.png')
    @sprite[:r_cmd].z = 120
    if @illust_image.size > 1
      # ズームコマンド-------------------------#
      @sprite[:z_cmd] = Sprite_Base.new(0, Const::AppHeight - 27)
      @sprite[:z_cmd].image = Image.load($game_directory + '/data/img/menu/zoom_con_cmd.png')
      @sprite[:z_cmd].z = 120
      @sprite[:z_cmd].visible = false
      # 射精コマンド-------------------------#
      @sprite[:s_cmd] = Sprite_Base.new(387*Const::Scale, 388*Const::Scale)
      @sprite[:s_cmd].image = Image.load($game_directory + '/data/img/menu/sperm_cmd.png')
      @sprite[:s_cmd].z = 120
      @sprite[:s_cmd].visible = false
      # 射精リセットコマンド-------------------------#
      @sprite[:sr_cmd] = Sprite_Base.new(387*Const::Scale, 388*Const::Scale)
      @sprite[:sr_cmd].image = Image.load($game_directory + '/data/img/menu/reset_cmd.png')
      @sprite[:sr_cmd].z = 120
      @sprite[:sr_cmd].visible = false
      # モヤ-------------------------#
      @sprite[:haze] = Sprite_Pis.new('data/img/battle/damage_haze.pis', 0, 0)
      @sprite[:haze].scale_x = Const::Scale * 2
      @sprite[:haze].scale_y = Const::Scale * 2
      @sprite[:haze].alpha = 0
      @sprite[:haze].z = 100
      # ぶっかけ差分-------------------------#
      @sprite[:sperm] = Sprite_Base.new(0, 0)
      @sprite[:sperm].image = Image.load($game_directory + sprintf("/data/img/enemy/%03d/sperm.png", @enemy_id))
      @sprite[:sperm].visible = false
      @sprite[:sperm].z = 1
    end
  end
  # 画像読み込み＆表示スプライトを作成
  def create_illust_sprite
    @spriteset = Sprite_Base.new(0,0)
    @spriteset.z = 0
    @spriteset.image = @illust_image[0]
    @spriteset.center_x = @spriteset.image.width / 2
    @spriteset.center_y = @spriteset.image.height / 2
    @spriteset.scale_x = Const::Scale
    @spriteset.scale_y = Const::Scale
    @spriteset.x = (Const::AppWidth / 2) - (@spriteset.image.width / 2)
    @spriteset.y = (Const::AppHeight / 2) - (@spriteset.image.height / 2)
    @illust_init_xy = [@spriteset.x, @spriteset.y]
    if @illust_image.size <= 1
      @sprite[:r_cmd].visible = false
      @windows[:help].visible = false
      @windows[:motion].item_max.times{|n|@windows[:motion].rm_command(("pattern%d" % n).to_sym)}
    else
      @sprite[:sperm].center_x = @spriteset.center_x
      @sprite[:sperm].center_y = @spriteset.center_y
      @sprite[:sperm].scale_x = @spriteset.scale_x
      @sprite[:sperm].scale_y = @spriteset.scale_y
      @sprite[:sperm].x = @spriteset.x
      @sprite[:sperm].y = @spriteset.y
    end
  end
  # 選択コマンドウィンドウの作成
  def create_motion_window
    @windows[:motion] = Window_IllustView.new(0, -200)
    @windows[:motion].add_command("", :pattern0)
    @windows[:motion].add_command("", :pattern1)
    @windows[:motion].add_command("", :pattern2)
    @windows[:motion].add_command("", :pattern3)
    @windows[:motion].add_command("", :pattern4)
    @windows[:motion].add_command("", :pattern5)
    @windows[:motion].add_command("", :pattern6)
    @windows[:motion].add_command("", :pattern7)
    @windows[:motion].set_handler(:console, method(:display_console))
    @windows[:motion].set_handler(:zoomin, method(:zoom_in))
    @windows[:motion].set_handler(:zoomout, method(:zoom_out))
    @windows[:motion].set_handler(:zoomup, method(:zoom_up))
    @windows[:motion].set_handler(:zoomdown, method(:zoom_down))
    @windows[:motion].set_handler(:zoomleft, method(:zoom_left))
    @windows[:motion].set_handler(:zoomright, method(:zoom_right))
    @windows[:motion].set_handler(:cancel, method(:return_scene))
    @windows[:motion].help_window = @windows[:help]
    @windows[:motion].scene = self
    @windows[:motion].active
  end
  # パターンの変更
  def chg_pattern=(index)
    return if @spriteset.nil? || @now_index == index
    @spriteset.image = @illust_image[index]
    @now_index = index
  end
  # ズームキー入力監視
  def zoom_input
    return if @illust_image.size <= 1
    zoom_in if Input.key_down?(K_Q)
    zoom_out if Input.key_down?(K_E)
    if @zoom_level > 1.0
      zoom_up if Input.key_down?(K_W)
      zoom_down if Input.key_down?(K_S)
      zoom_left if Input.key_down?(K_A)
      zoom_right if Input.key_down?(K_D)
    end
  end
  # ズームイン
  def zoom_in
    if @zoom_level <= 1.0
      @sprite[:r_cmd].visible = false
      @sprite[:z_cmd].visible = true
    elsif @zoom_level > ZoomMax
      return
    end
    @zoom_level += ZoomSpeed
    @spriteset.scale_x = @zoom_level * Const::Scale
    @spriteset.scale_y = @zoom_level * Const::Scale
    @sprite[:sperm].scale_x = @spriteset.scale_x
    @sprite[:sperm].scale_y = @spriteset.scale_y
  end
  # ズームアウト
  def zoom_out
    if @zoom_level <= 1.0
      @sprite[:r_cmd].visible = true
      @sprite[:z_cmd].visible = false
      return
    end
    @zoom_level -= ZoomSpeed
    @spriteset.scale_x = @zoom_level * Const::Scale
    @spriteset.scale_y = @zoom_level * Const::Scale
    @sprite[:sperm].scale_x = @spriteset.scale_x
    @sprite[:sperm].scale_y = @spriteset.scale_y
    if @spriteset.y - @illust_init_xy[1] >= (@spriteset.scale_h / 2) - (Const::AppHeight / 2)
       @spriteset.y = (@spriteset.scale_h / 2) - (Const::AppHeight / 2) + @illust_init_xy[1]
       @sprite[:sperm].y = @spriteset.y
    end
    if @spriteset.y - @illust_init_xy[1] <= (Const::AppHeight / 2) - (@spriteset.scale_h / 2)
      @spriteset.y = (Const::AppHeight / 2) - (@spriteset.scale_h / 2) + @illust_init_xy[1]
      @sprite[:sperm].y = @spriteset.y
    end
    if @spriteset.x - @illust_init_xy[0] >= (@spriteset.scale_w / 2) - (Const::AppWidth / 2)
      @spriteset.x = (@spriteset.scale_w / 2) - (Const::AppWidth / 2) + @illust_init_xy[0]
      @sprite[:sperm].x = @spriteset.x
    end
    if @spriteset.x - @illust_init_xy[0] <= (Const::AppWidth / 2) - (@spriteset.scale_w / 2)
      @spriteset.x = (Const::AppWidth / 2) - (@spriteset.scale_w / 2) + @illust_init_xy[0]
      @sprite[:sperm].x = @spriteset.x
    end
  end
  # ズーム中上視点移動
  def zoom_up
    if @spriteset.y - @illust_init_xy[1] + ZoomMoveSpeed >= (@spriteset.scale_h / 2) - (Const::AppHeight / 2)
      return
    else
      @spriteset.y += ZoomMoveSpeed
      @sprite[:sperm].y = @spriteset.y
    end
  end
  # ズーム中下視点移動
  def zoom_down
    if @spriteset.y - @illust_init_xy[1] - ZoomMoveSpeed < (Const::AppHeight / 2) - (@spriteset.scale_h / 2)
      return
    end
    @spriteset.y -= ZoomMoveSpeed
    @sprite[:sperm].y = @spriteset.y
  end
  # ズーム中左視点移動
  def zoom_left
    if @spriteset.x - @illust_init_xy[0] + ZoomMoveSpeed >= (@spriteset.scale_w / 2) - (Const::AppWidth / 2)
      return
    end
    @spriteset.x += ZoomMoveSpeed
    @sprite[:sperm].x = @spriteset.x
  end
  # ズーム中右視点移動
  def zoom_right
    if @spriteset.x - @illust_init_xy[0] - ZoomMoveSpeed < (Const::AppWidth / 2) - (@spriteset.scale_w / 2)
      return
    end
    @spriteset.x -= ZoomMoveSpeed
    @sprite[:sperm].x = @spriteset.x
  end
  # 射精感蓄積処理
  def ejec_accumulation
  return if @zoom_level <= 1.0 || @ejec_setup || @ejectioning
  if @ejec_gauge <= EjacGaugeMax
    @ejec_gauge += 1.0
  else
    @sprite[:s_cmd].visible = true
    @ejec_setup = true
  end
  # #心音処理
  # @heartbeat_margin = (EjacGaugeMax - @ejec_gauge) / EjacGaugeMax * 100 + 30
  # if @heartbeat_cnt == 0
  #   Audio.play_heartbeat
  # end
  # @heartbeat_cnt += 1
  # @heartbeat_cnt = 0 if @heartbeat_cnt >= @heartbeat_margin
  # モヤ処理
  @sprite[:haze].alpha = 255 * (@ejec_gauge / EjacGaugeMax)
  @sprite[:haze].update
  end
  # 射精ボタンセットアップ
  def ejection_setup
    if Key.push?(:log)
      @sprite[:s_cmd].visible = false
      @sprite[:haze].alpha = 0
      Key.freeze
      VEffect.fadeout(:white, 0)
      @sprite[:sperm].visible = true
      Audio.play_sperm
      @ejec_setup = false
      @ejectioning = true
    end
  end
  # 射精処理
  def ejection
    case @ejec_phase
    when 0
      VEffect.fadein(200)
      @ejec_phase += 1
    when 1
      @ejec_phase += 1 if VEffect.fin_fade?
    when 2
      @sprite[:sr_cmd].visible = true
      Key.unfreeze
      @ejec_phase += 1
    when 3
      if Key.push?(:log)
        Audio.play_buzzer
        @sprite[:sr_cmd].visible = false
        @sprite[:sperm].visible = false
        @ejec_gauge = 0
        @ejec_phase = 0
        # @heartbeat_cnt = 0
        @ejec_setup = false
        @ejectioning = false
      end
    end
  end
  # 回想部屋に戻る
  def return_scene
    SceneManager.return
  end
  # 基本更新
  def update_basic
    zoom_input
    ejec_accumulation
    ejection_setup if @ejec_setup
    ejection if @ejectioning
    @spriteset.draw
    @sprite.each{|key, spr| spr.draw }
  end
  # 解放処理
  def dispose
    @illust_image.each{|img| img.dispose}
    @illust_image = nil
    super
  end
end
