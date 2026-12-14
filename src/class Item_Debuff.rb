#-----------------------------------------------------
# class Item_Debuff
# キャラクターに付与されたデバフのクラス。
# 単純な能力強化・弱体などに用いられる。
# デバフ効果は戦闘中に自動解除されることはない。
# 行動終了時の処理が行われない。
#-----------------------------------------------------
class Item_Debuff < Item_Base
  # 初期化
  # subject: 所持者へのアクセサ
  # ext: [バフID, value]の配列
  def initialize(id, value = 0, removable, auto)
    super(id, subject)
    @buff = Buff.new(id, value)
    @removable = removable.nil? ? true : removable
    @progressed_turn = auto.nil? ? 3 : auto
  end
  # 所持者の変更
  def subject=(subject)
    super
    @buff.subject = subject
  end
  # デバフ効果の適用
  def apply_effect
    @buff.apply_effect
  end
  # 除去可能なバフか？
  def removable?
    return @removable
  end
  # バフの取得
  def buff
    @buff
  end
  # ターンの経過処理
  def forward_turn(subject)
    @progressed_turn -= 1
    $player.turn_debuff(self) if subject.instance_of?(Game_Player)
  end
  # 十分なターン数が経過し、解除可能か？
  def removable_in_turn?
    @progressed_turn == 0
  end
  # 値の参照
  def value
    @buff.value
  end
end
