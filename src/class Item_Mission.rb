#-----------------------------------------------------
# class Item_Mission
# スキルのクラス。
#-----------------------------------------------------
class Item_Mission < Item_Use
  # 初期化
  def initialize(id)
    super(id)
  end
  # ミッション名の取得
  def name
    return Data_SubMission.name(@id)
  end
  # ミッションの説明の取得
  def description
    return Data_SubMission.description(@id)
  end
end
