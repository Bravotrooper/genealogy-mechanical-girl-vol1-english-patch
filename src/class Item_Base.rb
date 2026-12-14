#-----------------------------------------------------
# class Item_Base
# キャラクターが所持・廃棄しうるオブジェクトのクラス。
# 適用先は以下
# ・アイテム(class Item_Use)
# ・デバフ(class Item_Debuff)
# ・状態異常(class Item_State)
# ・プラグイン(class Item_Plugin)
# ・スキル(class Item_Skill)
#-----------------------------------------------------
class Item_Base
  # 公開インスタンス変数
  attr_reader :id
  # 初期化
  # subject: 所持者へのアクセサ
  def initialize(id, name, description = '', subject = nil)
    @id = id
    @name = name
    @description = description
    @subject = subject
  end
  # 名前の取得
  def name
    @name
  end
  # 説明文の取得
  def description
    @description
  end
  # 所持者の取得
  def subject
    @subject
  end
  # 所持者の変更
  def subject=(subject)
    @subject = subject
  end
end
