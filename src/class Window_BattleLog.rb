#-----------------------------------------------------
# class Window_BattleLog
# バトルの進行を表示するログウィンドウのクラス。
#-----------------------------------------------------
class Window_BattleLog < Window_Origin
  def initialize
    super(0, 0, Const::AppWidth, window_height)
    self.z = 1100
    clear
    refresh
  end
  # 状態のクリア
  def clear
    @message = []
    @draw_frame = 0
    @wait_frame = 0
    @visible_line_number = 0
  end
  # ウィンドウ高さの取得
  def window_height
    line_height * max_line_number
  end
  # 最大行数の取得
  def max_line_number
    return 6
  end
  # 行の描画速度(更新フレーム数)を取得
  def draw_speed
    return 0
  end
  # 描画フラグの更新処理
  def update_draw_flag
    if @draw_frame >= draw_speed
      @draw_frame = 0
      if !@message.empty?
        @visible_line_number = [@visible_line_number + 1, @message.size, max_line_number].min
        if @message.size > max_line_number
          @wait_frame = 0
          @message.shift
        end
      end
    else
      @wait_frame = [draw_speed, @wait_frame + 1].min
      @draw_frame += 1
    end
  end
  # 更新
  def update
    process_input
    t = Time.now
    add_text(sprintf("%02d:%02d:%02d", t.hour, t.min, t.sec)) if Input.key_push?(K_F)
    self.visible = !@message.empty?
    super
    update_contents
  end
  # 描画中か？
  def busy?
    !@message.empty?
  end
  # 描画されていない文章があるか？
  def stacked?
    @message.size > @visible_line_number
  end
  # 描画するアイテムテキストの矩形を取得
  def item_rect_for_text(index)
    rect = Rect.new
    rect.x = 2
    rect.y = index * line_height + 2
    rect.width = Const::AppWidth
    rect.height = window_height
    return rect
  end
  # コンテンツ内容の更新
  def update_contents
    clear_text
    update_draw_flag
    @visible_line_number.times{|line|
      rect = item_rect_for_text(line)
      sx = (960 / 2) - (Fonts.get_width(Const::DefaultFontSize, :tanugo, @message[line]) / 2)
      draw_text(sx, rect.y, @message[line])
    }
  end
  # 入力の更新
  def process_input
    return if @message.empty?
    if Key.push?(:ok)
      @draw_frame = draw_speed
      clear if @wait_frame >= draw_speed
      if @message.size <= max_line_number
        @wait_frame = draw_speed
        return
      end
    end
  end
  # 文章の追加
  def add_text(string)
    @message << string
    @wait_frame = 0
  end
  # ウェイトの実行
  def wait
    @method_wait.call(draw_speed) if !@method_wait.nil?
  end
  # ウェイトの実行
  def wait_for_effect
    @method_wait_for_effect.call if !@method_wait_for_effect.nil?
  end
  # チュートリアルのメッセージ表示
  def display_tutorial
    add_text(sprintf(Vocab::Tutorial))
  end
  # エンカウントの表示
  def display_encount(subject)
    add_text(sprintf(Vocab::Emerge, subject.name))
  end
  # アイテム・スキルの使用表示
  def display_use_item(subject, item)
    if item.instance_of?(Item_Use)
      add_text(sprintf(Vocab::UseItem, subject.name, item.name))
    elsif item.instance_of?(Item_Skill)
      add_text(sprintf(item.message, subject.name))
    end
  end
  # ダメージの表示
  # ※現行はHPのみの表示
  def display_damage(subject, value, key)
    case key
    when :hp
      display_hp_damage(subject, value)
    when :sp
      display_sp_damage(subject, value)
    when :ep
      display_ep_damage(subject, value)
    else
      return
    end
  end
  # HPダメージの表示
  def display_hp_damage(subject, value)
    if subject.instance_of?(Game_Player)
      case value <=> 0
      when 1 # ダメージ
        add_text(sprintf(Vocab::ActorDamage, subject.name, value))
      when 0 # ノーダメージ
        add_text(sprintf(Vocab::ActorNoDamage, subject.name))
      when -1 # 回復
        add_text(sprintf(Vocab::ActorRecovery, subject.name, 'ORG', -value))
      end
    elsif subject.instance_of?(Enemy)
      case value <=> 0
      when 1
        add_text(sprintf(Vocab::EnemyDamage, subject.name, value))
      when 0
        add_text(sprintf(Vocab::EnemyNoDamage, subject.name))
      when -1
        add_text(sprintf(Vocab::EnemyRecovery, subject.name, 'ORG', -value))
      end
    end
  end
  # SPダメージの表示
  def display_sp_damage(subject, value)
    return if subject.instance_of?(Game_Player)
    case value <=> 0
    when 1 # ダメージ
      add_text(sprintf(Vocab::ArmorDamage, subject.name, value))
    when 0 # ノーダメージ
      add_text(sprintf(Vocab::ArmorNoDamage, subject.name))
    when -1 # 回復
      add_text(sprintf(Vocab::ArmorRecovery, subject.name, -value))
    end
  end
  # EPダメージの表示
  def display_ep_damage(subject, value)
    if subject.instance_of?(Game_Player)
      case value <=> 0
      when 1 # ダメージ
        add_text(sprintf(Vocab::ActorLoss, subject.name, 'Ejaculation Gauge', value))
      when 0 # ノーダメージ
        add_text(sprintf(Vocab::ActorNoDamage, subject.name))
      when -1 # 回復
        add_text(sprintf(Vocab::ActorRecovery, subject.name, 'Ejaculation Gauge', -value))
      end
    elsif subject.instance_of?(Enemy)
      return
    end
  end
  # ステートの付加の表示
  def display_add_state(subject, state)
    if state.instance_of?(Item_State)
      message = state.comrade if subject.instance_of?(Game_Player)
      message = state.enemy if subject.instance_of?(Enemy)
    elsif state.instance_of?(Fixnum) || state.instance_of?(Integer)
      message = Data_State.comrade(state) if subject.instance_of?(Game_Player)
      message = Data_State.enemy(state) if subject.instance_of?(Enemy)
    else
      return
    end
    add_text(sprintf(message, subject.name)) if !message.empty?
  end
  # ステートの解除の表示
  def display_remove_state(subject, state)
    if state.instance_of?(Item_State)
      remove_message = state.remove
    elsif state.instance_of?(Fixnum) || state.instance_of?(Integer)
      remove_message = Data_State.remove(state)
    else
      return
    end
    add_text(sprintf(remove_message, subject.name)) if !remove_message.empty?
  end
  # ステートによる行動不可の表示
  def display_restrict(subject)
    restrict_message = ''
    subject.states.each{|state|
      if state.restrict?
        restrict_message = state.continuity
        break
      end
    }
    add_text(sprintf(restrict_message, subject.name)) if !restrict_message.empty?
  end
  # バフ／デバフの表示
  def display_add_buff(subject, id, value)
    case value <=> 0
    when 1 # バフ
      add_text(sprintf(Vocab::BuffAdd, subject.name, buff_name(id.to_i)))
    when 0 # 効果なし
      add_text("")
    when -1 # デバフ
      add_text(sprintf(Vocab::DebuffAdd, subject.name, buff_name(id.to_i)))
    end
  end
  # バフ／デバフの解除の表示
  def display_remove_buff(subject, id, success)
    if !success
      add_text(sprintf(Vocab::BuffRemove, subject.name, buff_name(id.to_i)))
    else
      return
    end
  end
  # バフ／デバフする対象の名前
  def buff_name(id)
    case id
    when 1 ; return "MHP"
    when 2 ; return  "MSP"
    when 3 ; return  "TEC"
    when 4 ; return  "MND"
    when 5 ; return  "AGI"
    when 6 ; return  "LUK"
    when 7 ; return  "ATK"
    when 8 ; return  "DFN"
    end
  end
  # 全滅メッセージの表示
  def display_defeat
    add_text(sprintf(Vocab::Defeat, $player.name))
  end
  # 勝利メッセージの表示
  def display_victory(target)
    add_text(sprintf(Vocab::Victory, target.name))
  end
  # 敗北回想選択の表示
  def display_recollect
    add_text("View the Defeat Scene?")
  end
  # レベルアップメッセージの表示
  def display_levelup(level)
    add_text(sprintf(Vocab::LevelUp, $player.name, level))
  end
  # アイテム取得表示
  def display_obtainitem(name)
    add_text(sprintf(Vocab::ObtainItem, name))
  end
  # スキル習得メッセージの表示
  def display_obtainskill(name)
    add_text(sprintf(Vocab::ObtainSkill, name))
  end
  # 体位変更の表示
  def display_pos_change(subject)
    # party_name = sprintf(Vocab::PartyName, $player.name)
    add_text(sprintf(Vocab::PosChange, subject.name))
  end
  # 衣服既破壊の表示
  def display_no_wear
    add_text(sprintf(Vocab::NoWear))
  end
  # 衣服破壊の表示
  def display_wear_break(success)
    if success # 成功
      unless BattleManager.force?
        add_text(sprintf(Vocab::BreakWear, $player.name))
      else
        if BattleManager.position_index != 0
          add_text(sprintf(Vocab::DestroyWear, $enemy.name))
        else
          add_text(sprintf(Vocab::DestroyWearToPosChange, $enemy.name))
        end
      end
    else
      add_text(sprintf(Vocab::BreakWearFailed, $player.name))
    end
  end
  # パンツ既破壊の表示
  def display_no_pant
    add_text(sprintf(Vocab::NoPant))
  end
  # パンツ破壊の表示
  def display_pant_break(success)
    if success
      add_text(sprintf(Vocab::BreakPant, $player.name))
    else
      add_text(sprintf(Vocab::BreakPantFailed, $player.name))
    end
  end
  # 拘束解除の表示
  def display_release_bind(success)
    if success
      add_text(sprintf(Vocab::ReleaseBind, $enemy.name))
    else
      add_text(sprintf(Vocab::FailureReleaseBind, $enemy.name))
    end
  end
  # 完全に効果が無かった場合のメッセージ表示
  def display_no_result
    add_text(sprintf(Vocab::ActionNoResult))
  end
end
