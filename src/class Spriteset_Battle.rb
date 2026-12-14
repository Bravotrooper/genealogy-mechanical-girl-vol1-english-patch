#-----------------------------------------------------
# Spriteset_Battle
# 戦闘のスプライト群を管理するオブジェクト。
#-----------------------------------------------------
class Spriteset_Battle
  # オブジェクト初期化
  def initialize(ext)
    @id = ext[0]
    @state = []
    ext.each_with_index{|sta, i|
      next if i == 0
      @state << sta
    }
    @shake = [0, 0, 0, false] # [0]:duration [1]:X強さ [2]:Y強さ [3]:減衰
    @hidden_console = false
    @turn = 1
    create_sprites
    # --- UI開閉用 --- #
    uprise_ui_setup
end
  # スプライトの作成
  def create_sprites
    create_enemy_sprite
    # create_battle_back
    create_battle_console
  end
  # イベント開始時セットアップ
  def uprise_ui_setup
    @ui_setup_cnt = 0
    @ui_setup_phase = 0
    @ui_setup_sw = true
    @action_ui_setup = true
  end
  # オブジェクトの解放
  def dispose
    @sprite_line.dispose
    @sprite_command.dispose
    @sprite_phase.dispose
    @cs_hp.dispose
    @cs_state.dispose
    @sprite_line = nil
    @sprite_command = nil
    @sprite_phase = nil
    @cs_hp = nil
    @cs_state = nil
    @id = nil
    @shake = nil
  end
  # 敵スプライトの解放
  def enemy_dispose
    @spriteset_enemy.dispose
    @spriteset_enemy = nil
  end
  # 敵スプライトの作成
  def create_enemy_sprite
    @spriteset_enemy = Spriteset_Enemy.new(@id, @state)
  end
  # バトルコンソールの作成
  def create_battle_console
    # 上部ライン---------------------------#
    @sprite_line = Sprite_Base.new(0,0)
    @sprite_line.image = Image.new(Const::AppWidth,5)
    @sprite_line.image.line(0, 3, Const::AppWidth, 3, C_WHITE)
    @sprite_line.x = -@sprite_line.image.width
    @sprite_line.z = 95
    # 状態異常------------------------------#
    @cs_state = Sprite_State.new(17*Const::Scale,8*Const::Scale)
    @cs_state.subject = $player
    @cs_state.z = 100
    # メニュー-------------------------#
    @sprite_command = Sprite_Command.new(0, 0, :battle)
    @sprite_command.x = Const::AppWidth - @sprite_command.scale_w
    @sprite_command.y = Const::AppHeight - @sprite_command.scale_h
    @sprite_command.z = 120
    # フェーズ-----------------------------#
    @sprite_phase = Sprite_Phase.new(Const::AppWidth, 0, :battle)
    # HPゲージ------------------------------#
    @cs_hp = Gauge_Hp.new(0, 45*Const::Scale)
    @cs_hp.z = 100
    # ダメージエフェクト-----------------------------#
    @sprite_damage = Sprite_Pis.new('data/img/battle/damage_haze.pis', 0, 0)
    @sprite_damage.scale_x = Const::Scale * 2
    @sprite_damage.scale_y = Const::Scale * 2
    @sprite_damage.alpha = 0
    @sprite_damage.z = 95
  end
  # 敵スプライトセットへのアクセス
  def enemy
    return @spriteset_enemy
  end
  # ゲージスプライトへのアクセス
  def gauge_sprite
    return @cs_hp
  end
  # UIセットアップ中か？
  def action_ui_setup?
    return @action_ui_setup
  end
  # UIの閉じる処理開始
  def ui_close_trg
    @ui_setup_sw = false
    @action_ui_setup = true
  end
  # 更新
  def update
    # @vista.update
    # @vista.draw
    @spriteset_enemy.update
    unless @hidden_console
      @ui_setup_sw ? ui_open : ui_close if action_ui_setup? && !VEffect.draw_loading?
      @sprite_line.draw
      @sprite_phase.update
      @sprite_command.update
      @cs_hp.update
      @cs_state.update
      @cs_state.draw
    end
    update_turn
    update_shake
    update_haze
  end
  # UIの展開処理
  def ui_open
    @ui_setup_cnt += Const::UISetupSpeed
    case @ui_setup_phase
    when 0
      ### line ###
      move_val = @sprite_line.x + @ui_setup_cnt
      if move_val.to_i >= 0
        @ui_setup_cnt = 1
        @ui_setup_phase += 1
        @sprite_line.x = 0
      else
        @sprite_line.x = move_val
      end
    when 1
      ### phase ###
      move_val = @sprite_phase.x - @ui_setup_cnt
      if move_val.to_i <= (Const::AppWidth - @sprite_phase.scale_w)
        @ui_setup_cnt = 1
        @ui_setup_phase += 1
        @sprite_phase.x = Const::AppWidth - @sprite_phase.scale_w
        @action_ui_setup = false
      else
        @sprite_phase.x = move_val
      end
    end
  end
  # UIの閉じる処理
  def ui_close
    @ui_setup_cnt += Const::UISetupSpeed
    case @ui_setup_phase
    when 2
      ### gauge ###
      move_val = @cs_hp.x - @ui_setup_cnt
      if move_val.to_i <= -113
        @ui_setup_cnt = 1
        @ui_setup_phase -= 1
        @cs_hp.x = -113
      else
        @cs_hp.x = move_val
      end
    when 1
      ### phase ###
      move_val = @sprite_phase.x + @ui_setup_cnt
      if move_val.to_i >= Const::AppWidth
        @ui_setup_cnt = 1
        @ui_setup_phase -= 1
        @sprite_phase.x = Const::AppWidth
      else
        @sprite_phase.x = move_val
      end
    when 0
      ### line ###
      move_val = @sprite_line.x - @ui_setup_cnt
      if move_val.to_i <= -@sprite_line.scale_w
        @ui_setup_cnt = 1
        @sprite_line.x = -@sprite_line.scale_w
        @action_ui_setup = false
      else
        @sprite_line.x = move_val
      end
    end
  end
  # UIのセットアップフェーズの取得
  def ui_phase?
    return @ui_setup_phase
  end
  # 更新(敗北回想)
  def update_reco
    # @vista.update
    # @vista.draw
    @spriteset_enemy.update
  end
  # シェイクの更新
  def update_shake
    if @shake[0] == 0
      @spriteset_enemy.ox = 0
      @spriteset_enemy.oy = 0
      @shake = [0, 0, 0, false]
      return
    end
    @spriteset_enemy.ox = rand(-@shake[1]/2 .. @shake[1]/2)
    @spriteset_enemy.oy = rand(-@shake[2]/2 .. @shake[2]/2)
    if decay_shake?
      @shake[1] -= @shake[1] / @shake[0]
      @shake[2] -= @shake[2] / @shake[0]
    end
    @shake[0] -= 1
  end
  # ターン数の更新
  def update_turn
    return if @turn == BattleManager.turn
    @turn = BattleManager.turn
    @sprite_phase.draw_message
  end
  # ダメージエフェクトの更新
  def update_haze
    if $player.hp.to_f > $player.mhp.to_f / 2
      @haze_keep_a = 0
    else
      @haze_keep_a = 255 - (255 * ($player.hp.to_f / ($player.mhp.to_f - $player.mhp.to_f/2)))
    end
    @sprite_damage.alpha = @sprite_damage.alpha - 3 if @sprite_damage.alpha > @haze_keep_a
    @sprite_damage.update
    @sprite_damage.draw
  end
  # ダメージエフェクトの表示
  def uprize_haze
    @sprite_damage.alpha = 255
  end
  # メニュー展開／縮小
  def menu_sw
    if @sprite_command.active?
      Audio.play_cancel
      @sprite_command.deactive
    else
      Audio.play_ok
      @sprite_command.active
    end
    return @sprite_command.active?
  end
  # 画面シェイクの開始
  def shake(x, y, duration, decay)
    @shake[0] = duration
    @shake[1] = x
    @shake[2] = y
    @shake[3] = decay == 0 ? false : true
  end
  # 画面のシェイク中か？
  def shaking?
    return @shake[0] != 0
  end
  # 画面シェイクの減衰が有効か
  def decay_shake?
    return @shake[3]
  end
  # コンソールの非表示
  def display_console
    @hidden_console ^= true
    @hidden_console ? Audio.play_ok : Audio.play_buzzer
  end
  # コンソールが非表示か？
  def hidden_console?
    return @hidden_console
  end
  # コンソール非表示状態の直接指定
  def hidden_console=(bool)
    @hidden_console = bool
  end
  # 表示／非表示
  def visible=(bool)
    @sprite_line.visible = bool
    @sprite_command.visible = bool
    @sprite_phase.visible = bool
    @cs_hp.visible = bool
    @cs_state.visible = bool
  end
end
