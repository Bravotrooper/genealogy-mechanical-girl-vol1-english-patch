#-----------------------------------------------------
# class Spriteset_QTE
# バトル画面の連打を設定するウィンドウクラス。
#-----------------------------------------------------
class Spriteset_QTE < Spriteset_BattleSystem
  # 戦闘システムのキャプション
  def system_cap
    return "Select + Confirm"
  end
end
