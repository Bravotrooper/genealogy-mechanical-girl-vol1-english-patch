#-----------------------------------------------------
# class Buff
# キャラクターに付与されるバフのクラス。
# 状態異常のクラス(class State)やデバフのクラス(class Debuff)でラップされる
# ====================================================
# 機能説明         /
#  1:HP最大値の増減 / 変化量(Integer[%])
#  2:SP最大値の増減 / 変化量(Integer[%])
#  3:TEC値の増減   / 変化量(Integer[%])
#  4:MND値の増減   / 変化量(Integer[%])
#  5:AGI値の増減   / 変化量(Integer[%])
#  6:LUK値の増減   / 変化量(Integer[%])
#  7:ATK値の増減   / 変化量(Integer[%])
#  8:DFN値の増減   / 変化量(Integer[%])
#  9:HP自動ダメージ  MHPに対する割合(Integer[%])
# 10:SP自動ダメージ/ MSPに対する割合(Integer[%])
# 11:スキル封印    / スキルID(Integer)
# 12:会心率        / 会心発生率の増加量(Integer[%])
#-----------------------------------------------------
class Buff
  attr_reader :id
  attr_reader :value
  # id:        :effect 参照
  # value:     バフの基礎値
  # subject:   class Actor
  def initialize(id, value, subject = nil)
    @id = id
    @value = value
    @subject = subject
  end
  # 所持者の変更
  def subject=(subject)
    @subject = subject
  end
  # 主体(subject)の基礎パラメータに影響を与える効果を適用
  def affect_base_param
    case @id
    when 1 then key = :mhp # MHP
    when 2 then key = :msp # MSP
    when 3 then key = :tec # TEC
    when 4 then key = :mnd # MND
    when 5 then key = :agi # AGI
    when 6 then key = :luk # LUK
    when 7 then key = :atk # ATK
    when 8 then key = :dfn # DFN
    else
      return false
    end
    apply = @subject.instance_of?(Game_Player) ? $player : $enemy
    value = @value / 100.0 * apply.base_key(key)
    if 0 < value.abs && value.abs < 1
      apply.gain[key] += -1 if value < 0
      apply.gain[key] += 1 if value > 0
    else
      apply.gain[key] += value.to_i
    end
  end
  # 自動回復の分散値
  def dispersity
    return 2
  end
  # HP自動回復量の取得
  def get_hp_recover
    return false if @id != 9
    return @subject.mhp * (@value + rand(dispersity)) / 100.0
  end
  # SP自動回復量の取得
  def get_sp_recover
    return false if @id != 10
    return @subject.msp * (@value + rand(dispersity)) / 100.0
  end
  # 封印スキルIDの取得
  def sealed_skill_id
    return false if @id != 11
    return @value
  end
  # 会心率増加量の取得
  def critical_rate
    return false if @id != 12
    return @value
  end
end
