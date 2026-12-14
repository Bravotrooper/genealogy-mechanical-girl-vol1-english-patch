# -----------------------------------------------------
# module EnemyGraphic
# 敵のグラフィックを描画するときの状態を識別するデータ群、並びにモジュール
#------------------------------------------------------

module EnemyGraphic
  @cache = {}
  # アイテム参照基本処理
  def self.basic(id)
    @cache[id] ||= File.read("#{$game_directory}/data/bin/enegra/%03d.enegra" % id).lines
  end
  def self.compensate(enemy_id, id)
    return basic(enemy_id)[id].to_i
  end
end
