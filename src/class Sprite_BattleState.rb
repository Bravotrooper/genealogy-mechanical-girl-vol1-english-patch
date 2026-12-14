#-----------------------------------------------------
# class Sprite_BattleState
# 状態異常アイコンを描画するスプライトクラス（戦闘用）
#-----------------------------------------------------

class Sprite_BattleState < Sprite_State
  # 状態異常アイコンをセット
  def set_states
    return if @subject.nil?
    x = 0
    y = 0
    num = 0
    canvas.clear
    @subject.states.each{|state|
      break if num >= item_max || state.icon.nil?
      icon = @icons[state.icon]
      next if icon.nil?
      canvas.copy_rect(x, y, icon)
      x += icon.width
      num += 1
    }
  end
end
