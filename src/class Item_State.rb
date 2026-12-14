#-----------------------------------------------------
# class Item_State
# キャラクターに付与されたステートのクラス。
# ターンの経過情報をもち、自動解除されうる。
#-----------------------------------------------------
class Item_State < Item_Base
  # 初期化
  # subject: 所持者へのアクセサ
  # ext: [バフID, value]の配列
  def initialize(id)
    @id = id
    super(id, name)
    set_buffs
    @progressed_turn = auto
  end
  # バフのセット
  def set_buffs
    @buffs = effects.collect{|effect| Buff.new(effect[0], effect[1])}
  end
  # 所持者の変更
  def subject=(subject)
    super
    @buffs.each{|buff| buff.subject = subject}
  end
  # バフの取得
  def buffs
    @buffs
  end
  # 経過したターンの取得
  def get_turn
    @progressed_turn
  end
  # ターンの経過処理
  def forward_turn(subject)
    @progressed_turn -= 1
    $player.turn_state(self) if subject.instance_of?(Game_Player)
  end
  # 十分なターン数が経過し、解除可能か？
  def removable_in_turn?
    @progressed_turn == 0
  end
  # 解除可能か？
  # ※解除不可条件を追加予定
  def removable?
    removable_in_turn?
  end
  # 名前の取得
  def name
    return Data_State.name(@id)
  end
  def icon
    return Data_State.icon(@id)
  end
  def restrict?
    return Data_State.restrict(@id)
  end
  def term_1
    return Data_State.term_1(@id)
  end
  def auto
    return Data_State.auto(@id)
  end
  def comrade
    return Data_State.comrade(@id)
  end
  def enemy
    return Data_State.enemy(@id)
  end
  def continuity
    return Data_State.continuity(@id)
  end
  def remove
    return Data_State.remove(@id)
  end
  def effects
    return Data_State.effects(@id)
  end
end
