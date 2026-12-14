# -----------------------------------------------------
# class Action
# 戦闘行動を管理するクラスオブジェクト
#-----------------------------------------------------
class Action
  attr_reader :subject
  # 初期化
  def initialize(subject, item = nil)
    @subject = subject
    @item = item
  end
  # 速さの取得
  def speed
    speed = @subject.agi + rand(5 + @subject.agi / 4)
    speed += @item.speed * @subject.limit_agi / 100  if @item
    return speed
  end
  # ターゲットの取得
  def target
    return @subject if @item.nil?
    case @item.target
    when :selve
      return @subject
    when :opponent
      return $enemy  if @subject.instance_of?(Game_Player)
      return $player if @subject.instance_of?(Enemy)
    end
  end
  # アイテムオブジェクトの取得
  def item
    return @item
  end
  # スキル発動時メッセージの取得(敵用)
  def message
    return if !@subject.instance_of?(Enemy) || !@item.instance_of?(Item_Skill)
    return Data_EnemyMessage.skill($enemy.id, @item.id)
  end
end
