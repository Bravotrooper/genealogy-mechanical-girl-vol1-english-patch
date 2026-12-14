#-----------------------------------------------------
# class Item_Skill
# スキルのクラス。
#-----------------------------------------------------
class Item_Skill < Item_Use
  # 初期化
  def initialize(id)
    super(id)
  end
  # スキル効果を適用
  def apply_effect(target)
    super
  end
  # ダメージ効果を適用
  # スキル発動に成功したらダメージ値を、失敗したらnilを返す
  def apply_damage(target, i)
    return nil unless success?
    prc = Proc.new{|a, b| [a.to_f * damage_rate[i].to_f * ((100 - rand(dispersity)) / 100.0) - b * pierce, 0].max.to_i}
    buff = 1.0
    hla_res = BattleManager.hla_resemblance
    if target.instance_of?(Enemy)
      # HLAの適合率によるバフ
      if 1.3 < hla_res
        buff = 1.35
      elsif 1.0 < hla_res
        buff = 1.48
      elsif 0.6 < hla_res
        buff = 1.61
      elsif 0.2 < hla_res
        buff = 1.74
      elsif 0.0 < hla_res
        buff = 1.87
      else 0.0 == hla_res
        buff = 2.0
      end
      # 弱点によるバフ
      buff = buff * 1.2 if target.weak == alignment
      # 武力行使モード、装甲破壊によるバフ
      buff = buff * 1.2 if target.sp <= 0 if BattleManager.force?
    else
      if 1.3 < hla_res
        buff = 1.15
      elsif 1.0 < hla_res
        buff = 1.02
      elsif 0.6 < hla_res
        buff = 0.89
      elsif 0.2 < hla_res
        buff = 0.76
      elsif 0.0 < hla_res
        buff = 0.63
      else 0.0 == hla_res
        buff = 0.5
      end
    end
    current_subject = @subject.instance_of?(Game_Player) ? $player : $enemy
    case damage_type[i]
    when :damage_org
      if target.instance_of?(Game_Player)
        target.states.each{|state|
          if state.icon == 3
            value = (target.mhp / 5).to_i
            target.damage_hp(value)
            return value
          end
        }
      end
      if category == :ability
        a = current_subject.atk; b = target.dfn
      else
        a = current_subject.tec; b = target.mnd
      end
      value = (prc.call(a, b) * buff).to_i
      target.damage_hp(value)
    when :damage_sp
      a = current_subject.atk; b = target.dfn
      value = (prc.call(a, b) * buff).to_i
      target.damage_sp(value)
    when :damage_ep
      return nil if target.instance_of?(Enemy)
      a = current_subject.tec; b = target.mnd;
      value = (prc.call(a, b) * buff).to_i
      if target.state?(target.faponit_id)
        target.damage_hp(value)
      else
        target.damage_ep(value)
      end
    when :recover_org
      value = (target.mhp.to_f * damage_rate[i] / 100 * -1).to_i
      target.damage_hp(value)
    when :recover_sp
      value = (target.msp.to_f * damage_rate[i] / 100 * -1).to_i
      target.damage_sp(value)
    when :recover_ep
      return nil if target.instance_of?(Enemy)
      value = (target.mep.to_f * damage_rate[i] / 100 * -1).to_i
      target.damage_ep(value)
    else return nil
    end
    return value
  end
  # 技自体の成功判定
  def success?
    return rand(100) <= rate
  end
  # 名前の取得
  def name
    return Data_Skill.name(@id)
  end
  # カテゴリの取得
  def category
    return Data_Skill.category(@id)
  end
  # コストの取得
  def cost
    return Data_Skill.cost(@id)
  end
  # 速度補正値の取得
  def speed
    return Data_Skill.speed(@id)
  end
  # 成功率の取得
  def rate
    return Data_Skill.rate(@id)
  end
  # 連続回数の取得
  def continuity
    return Data_Skill.continuity(@id)
  end
  # HLA属性の取得
  def hla
    return Data_Skill.hla(@id)
  end
  # 攻撃目標の取得
  def target
    return Data_Skill.target(@id)
  end
  # ダメージタイプの取得
  def damage_type
    return Data_Skill.damage_type(@id)
  end
  # ダメージ倍率の取得
  def damage_rate
    return Data_Skill.damage_rate(@id)
  end
  # 貫通率の取得
  def pierce
    return Data_Skill.pierce(@id)
  end
  # ダメージ分散度の取得
  def dispersity
    return Data_Skill.dispersity(@id)
  end
  # スキル属性の取得
  def alignment
    return Data_Skill.alignment(@id)
  end
  # 使用時メッセージの取得
  def message
    return Data_Skill.message(@id)
  end
  # 説明文の取得
  def description
    return Data_Skill.description(@id)
  end
  # 追加効果の取得
  def effects
    return Data_Skill.effect(@id)
  end
  # 誤参照時のエラー回避
  def lost
    return false
  end
  # 体位変更の成功確率を取得
  def judge_rate
    return Data_Skill.judge_rate(@id)
  end
  # SEを取得
  def voice
    return Data_Skill.voice(@id)
  end
  # 画面エフェクトを取得
  def veffect
    return Data_Skill.veffect(@id)
  end
  # ダメージ値の算出(評価用)
  # 【計算式】
  # 主体能力値 * ダメージ倍率 * [(0 ~ 分散度) / 100] - 目標能力値 * 貫通率
  def damage_value(enemy = nil)
    case target
    when :selve
      man = current_subject
    when :opponent
      if enemy.nil?
        return nil
      else
        man = enemy
      end
    end
    case damage_type
    when :damage_org  then a = current_subjecttec; b = man.mnd
    when :damage_sp   then a = current_subject.atk; b = man.dfn
    when :damage_ep   then a = current_subject.tec; b = man.mnd
    when :recover_org then a = current_subject.tec; b = 0
    when :recover_sp  then a = current_subject.atk; b = 0
    when :recover_ep  then a = current_subject.tec; b = 0
    else
      a = 0
    end
    value = a.to_f * damage_rate.to_f * (rand(dispersity) / 100) - b * pierce
    return value.to_i
  end
end
