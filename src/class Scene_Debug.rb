#-----------------------------------------------------
# Scene_Debug
# バトルのシーンクラス
#-----------------------------------------------------
class Scene_Debug < Scene_Base
  # 初期化
  def initialize(*ext)
    super
    @load_cnt = 1
    @spriteset_enemy = Spriteset_Enemy.new(7,[])
  end
  # 更新
  def update
    @spriteset_enemy = Spriteset_Enemy.new(7,[])
    @load_cnt += 1
    p @load_cnt
    @spriteset_enemy.update
  end
end
