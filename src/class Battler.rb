# -----------------------------------------------------
# class Battler
# 戦闘に参加するキャラクターのクラス
#-----------------------------------------------------

class Battler
  # 公開インスタンス変数
  attr_reader :subject
  attr_reader :action
  # 初期化
  def initialize(subject)
    @subject = subject # 行動主体
    @action = []
    @result = nil
    @@e_flg = false
    charge_cancel
  end
  # 名前の取得
  def name
    return @subject.name
  end
  # HPダメージ処理
  # 正：ダメージ 負：回復
  # 通常ダメ、スリップダメによってゲージを変色
  def damage_hp(val, type=:none)
    BattleManager.spriteset.gauge_sprite.set_damage_type = type
    @subject.damage_hp(val)
  end
  # HPを全回復
  def recover_hp
    @subject.recovery_hp
  end
  # HPを0にする
  def kill
    @subject.kill
  end
  # 自慰スキルid
  def ona_skill_id
    return 27
  end
  # SPダメージ処理
  # 正：ダメージ 負：回復
  def damage_sp(val)
    @subject.damage_sp(val)
  end
  # SPを全回復
  def recover_sp
    @subject.recovery_sp
  end
  # 状態異常を付加
  def add_state(state_id, rate = 100)
    @subject.add_state(state_id)
  end
  # 状態異常を解除
  def remove_state(state_id)
    @subject.remove_state(state_id)
  end
  # バフ／デバフを解除
  def remove_debuff(buff_id)
    @subject.remove_debuff(buff_id)
  end
  # ステートへのアクセス
  def states
    @subject.states
  end
  # 行動不可か？
  def restrict?
    @subject.states.each{|state|
      return true if state.restrict?
    }
    return false
  end
  # 行動を行う
  # Battleにてnilが返されるまで実行される
  def act
    BattleManager.spriteset.clear_balloon
    # ---行動が出来るかの判定
    action = @action.shift
    item = action.item
    message = action.message
    if !item.nil? && !item.instance_of?(Item_Use)
      #ボイスの再生
      if !item.voice.nil?
        item.voice.split(",").each{|path| Audio.play_moan(:battle, $game_directory + '/data/snd/se/' + path + ".wav", 100)}
      end
      if !item.veffect.nil?
        efc = item.veffect #veffectの取得
        unless efc[0] == "nil"
          # バイナリからHLSの配列を生成
          if efc[4].nil?
            hls = [0,0,0]
          else
            efc[4].slice!("[")
            efc[4].slice!("]")
            efc[4] = efc[4].split(".")
            hls = [efc[4][0].to_i, efc[4][1].to_i, efc[4][2].to_i]
          end
          #画面エフェクトの再生
          VEffect.uprise_effect(
            efc[0].to_sym,
            Const::AppWidth / 2,
            Const::AppHeight / 2,
            efc[1].to_i,
            efc[2].to_i,
            efc[3].nil? ? 1 : efc[3].to_i,
            hls,
            efc[6].nil? ? 255 : efc[6].to_i
          )
        end
        #画面フラッシュの再生
        VEffect.flash(40, 20, 120) if efc[5].to_i == 1
      end
    end
    #敵メッセージの表示
    BattleManager.message_window.add_message(
      message, Data_EnemyMessage.image($enemy.id), Data_EnemyMessage.side($enemy.id)
    ) if !message.nil?
    #スキル/アイテム使用時ログの表示
    BattleManager.log_window.display_use_item(@subject, item)
    #モーション変更、フキダシ、オノマトペの表示
    if @subject.instance_of?(Enemy)
      BattleManager.spriteset.enemy.attack_expression = Data_Enemy.motion(@subject.id, action.item.id)
      BattleManager.spriteset.show_onom if $system.animation
    end
    #溜め技の場合は溜め処理、そうでなければ行動結果の処理
    if item.id == skill_id_charge
      @charge_mana += 1
    else
      @result = ActionResult.new(action)
    end
  end
  # 行動結果を反映
  def apply_result
    @result.apply unless @result.nil?
  end
  # 行動結果の削除
  def delete_result
    @result = nil
  end
  # 行動終了時の処理
  def process_action_end
    affect_states_after_action
  end
  # 行動終了後のステート処理
  def affect_states_after_action
    @subject.states.each{|state|
      success = false
      value_hp = 0
      value_sp = 0
      state.buffs.each{|buff|
        hp = buff.get_hp_recover
        sp = buff.get_sp_recover
        value_hp += hp if hp
        value_sp += sp if sp
        success = hp || sp || success
      }
      if success
        @subject.damage_hp(value_hp)
        @subject.damage_sp(value_sp)
        BattleManager.log_window.add_text(sprintf(state.continuity, name))
        BattleManager.log_window.add_text(@subject.message_damage_hp(value_hp)) if value_hp != 0
        BattleManager.log_window.add_text(@subject.message_damage_sp(value_sp)) if value_sp != 0
      end
    }
  end
  # 行動順の評価
  def speed
    speed = 0
    @action.each{|action| speed = [speed, action.speed].max}
    return speed
  end
  # 状態のリフレッシュ
  def refresh_stats
    pre_ejection #if @subject.instance_of?(Enemy)
    refresh_state
    refresh_buffs
  end
  # 賢者モードのステートID
  def faponit_id
    return 3
  end
  # 陵辱のステートID
  def insult_id
    return 11
  end
  # Actionオブジェクトにかかわらず付与されうるステートの処理
  def refresh_state
    if @subject.instance_of?(Game_Player)
      # 陵辱モードの場合は陵辱ステートを設定、それ以外は賢者モードステートを追加
      if @subject.ep <= 0
        if BattleManager.position_index == 2
          state = @subject.add_state(insult_id)
        else
          state = @subject.add_state(faponit_id)
        end
        BattleManager.log_window.display_add_state(@subject, state)
      end
    end
  end
  # バフのリフレッシュ
  def refresh_buffs
    @subject.refresh_buffs
  end
  # 射精前の処理
  def pre_ejection
    if $player.ep <= 0
      unless @@e_flg
        @@e_flg = true
        unless BattleManager.force?
          Data_EnemyMessage.prev($enemy.id).split(".").each{|message|
            BattleManager.message_window.add_message(
              message,
              Data_EnemyMessage.image($enemy.id),
              Data_EnemyMessage.side($enemy.id)
            )
          }
        end
      end
    else
      @@e_flg = false
    end
  end
  # 射精の処理
  def ejection(e_skill_id)
    BattleManager.spriteset.clear_balloon
    Audio.play_sperm
    VEffect.flash(20, 80)
    if @skill_id == ona_skill_id
      #------------------------------------------------
      BattleManager.spriteset.enemy.attack = 3
      #------------------------------------------------
    else
      case Data_Skill.ejection(e_skill_id)
      when :in  ; BattleManager.spriteset.enemy.attack = 2
      when :out ; BattleManager.spriteset.enemy.attack = 3
      end
    end
    Data_EnemyMessage.ejac($enemy.id).split(".").each{|message|
      BattleManager.message_window.add_message(
        message,
        Data_EnemyMessage.image($enemy.id),
        Data_EnemyMessage.side($enemy.id)
      )
    }
    BattleManager.set_ejection = true
  end
  def skill_id_accecer
    return @skill_id
  end
  # ステートのターンを更新
  def forward_turn
    refresh_state
    @subject.states.each{|state|
      state.forward_turn(@subject)
      if state.removable_in_turn?
        remove_state(state.id)
        if state.id == faponit_id
          @subject.recovery_ep
          BattleManager.set_ejection = false
        end
        BattleManager.log_window.display_remove_state(@subject, state.id)
      end
    }
    @subject.debuffs.each{|debuffs|
      debuffs.forward_turn(@subject)
      if debuffs.removable_in_turn?
        success = remove_debuff(debuffs.id)
        BattleManager.log_window.display_remove_buff(@subject, debuffs.id, success)
      end
    }
    refresh_buffs
  end
  # 行動が終了したか？
  def finish_act?
    return @action.empty?
  end
  # 行動の設定
  def make_action(item)
    if !item.nil?
      @skill_id = item.id
      @continuity = Data_Skill.continuity(@skill_id)
    else
      @skill_id = nil
    end
    @action << Action.new(@subject, item)
  end
  # 行動のクリア
  def clear_action
    @action = []
  end
  # 降参のスキルID
  def skill_id_surrender
    return 2
  end
  # 降参の設定
  def make_action_surrender
    make_action(@subject.skill_data(skill_id_surrender))
  end
  # 行動不可時の設定
  def make_action_restrict
    make_action(nil)
  end
  # 溜めのスキルID
  def skill_id_charge
    return 30
  end
  # 敵のスキルの設定
  def make_enemy_action
    randumizer = []
    make_enemy_action_list.each{|action|
      action[1].times{randumizer << action[0]}
    }
    skill_id = @charge_skill_reserve.nil? ? randumizer[rand(randumizer.size)] : @charge_skill_reserve
    skill_id = skill_id_charge if charge_skill?(skill_id)
    make_action(@subject.skill_data(skill_id))
  end
  # 敵のスキルリストを取得
  # action:  スキルIDと行動パターンの配列
  #         [0]:  スキルID
  #         [1]:  分散度(高いほど選ばれやすい。分散度の差による切り捨ては無し。)
  #         [2]:  行動条件
  #         [3~]: 拡張情報(ターン数の指定、HP/SPの割合、ステートID、体位ID)
  # pattern: actionの配列
  def make_enemy_action_list
    matched_skill = @subject.pattern.select{|action|
      # 陵辱モードでは体位変更は行わない
      next if BattleManager.insulted? && action[0] == 1
      case action[2]
      when :any # 常時
        true
      when :turn # ターン数
        # マッチするターン数 = action[3] + (action[4] の倍数)
        BattleManager.turn % action[4] == action[3]
      when :hp # HP
        # action[3](Integer): HPmin[%]
        # action[4](Integer): HPmax[%]
        @subject.hp.between?(@subject.mhp * action[3] / 100.0, @subject.mhp * action[4] / 100.0)
      when :sp # SP
        # action[3](Integer): SPmin[%]
        # action[4](Integer): SPmax[%]
        @subject.sp.between?(@subject.msp * action[3] / 100.0, @subject.msp * action[4] / 100.0)
      when :state # ステート
        # action[2]: ステートID
        @subject.state?(action[3])
      when :position # 体位
        BattleManager.position_index == action[3]
      end
    }
    return matched_skill
  end
  # 溜め攻撃か？
  def charge_skill?(skill_id)
    return false if 0 == Data_Skill.cost(skill_id)
    return charge_cancel if @charge_mana >= Data_Skill.cost(skill_id)
    @charge_skill_reserve = skill_id
    return true
  end
  # 溜め攻撃キャンセル
  def charge_cancel
    @charge_mana = 0
    @charge_skill_reserve = nil
    return false
  end
  # 連続回数カウントダウン
  def continuity_count_down
    @continuity -= 1
  end
end
