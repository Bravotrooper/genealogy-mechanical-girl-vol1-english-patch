#-----------------------------------------------------
# class Enemy
# Scene_Battle,Battle_Managerで使用される敵のクラス。
#-----------------------------------------------------

class Enemy < Actor
  # 定数
  RateNormal = 1.0
  RateEasy = 0.85
  RateVEasy = 0.7
  RateSpeed = 0.3
  RateSkip = 0.1
  # 公開インスタンス変数
  attr_reader :id
  # 初期化
  def initialize(id)
    @id = id
    super()
    # remove_all_debuff
    init_stats
    # init_skills
    recovery_hp
    # recovery_sp
    # remove_all_state
  end
  # HPダメージメッセージ
  def message_damage_hp(val = 0)
    case val <=> 0
    when -1
      return sprintf(Vocab::EnemyRecovery, @name, 'ORG', val)
    when 0
      return sprintf(Vocab::EnemyNoDamage, @name)
    when 1
      return sprintf(Vocab::EnemyDamage, @name, val)
    end
  end
  # SPダメージメッセージ
  def message_damage_sp(val = 0)
    case val <=> 0
    when -1
      return sprintf(Vocab::EnemyLoss, @name, 'SP', val)
    when 0
      return sprintf(Vocab::EnemyNoDamage, @name)
    when 1
      return sprintf(Vocab::EnemyLoss, @name, 'SP', val)
    end
  end
  # エネミーステータスの初期設定
  def init_stats
    @name = Data_Enemy.name(@id)
    # @mhp = (Data_Enemy.mhp(@id) * difficulty_rate).to_i
    # @msp = (Data_Enemy.msp(@id) * difficulty_rate).to_i
    # @tec = (Data_Enemy.tec(@id) * difficulty_rate).to_i
    # @mnd = (Data_Enemy.mnd(@id) * difficulty_rate).to_i
    # @agi = (Data_Enemy.agi(@id) * difficulty_rate).to_i
    # @luk = (Data_Enemy.luk(@id) * difficulty_rate).to_i
    # @atk = (Data_Enemy.atk(@id) * difficulty_rate).to_i
    # @dfn = (Data_Enemy.dfn(@id) * difficulty_rate).to_i
    # @hla_val = Data_Enemy.hla(@id)
    # @exp = Data_Enemy.exp(@id)
    # @weak = Data_Enemy.weak(@id)
    # @drop = Data_Enemy.drop(@id)
  end
  # 難易度によるパラメータ補正率を取得
  def difficulty_rate
    case $system.game_level
    when 0 then return RateNormal # NORMAL
    when 1 then return RateEasy   # EASY
    when 2 then return RateVEasy   # VERYEASY
    when 3 then return RateSpeed  # SPEED
    when 4 then return RateSkip  # SKIP
    else return RateVHard
    end
  end
  # アクションパターンの初期設定
  def init_skills
    Data_Enemy.skills(@id).each{|skill_id| learn_skill(skill_id)}
  end
  # アクションパターンの取得
  def pattern
    return Data_Enemy.pattern(@id)
  end
end
