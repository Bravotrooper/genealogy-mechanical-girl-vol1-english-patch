# -----------------------------------------------------
# module EnemyPos
# 戦闘における体位データ
# =====================================================
# module Data_Enemyのデータ量が多すぎるため分別。
# のちほど統合予定。
# データ打ち込み時は敵リストと照らし合わせること。
#------------------------------------------------------
module EnemyPos
  # 体位データ
  # index:ID
  # name: String
  # type: Array/Nil...攻撃可能な部位を配列で指定。無制限の場合はnilを指定。
  # 敵の取り得る体位ID
  # index_1: enemy_id
  # index_2: 体位インデックス(敵のPISを参照のこと)
  # Hash# pos:体位ID, bond:Array/Nil(ユールが使用不可になるスキルタイプシンボル)
  # アイテム参照基本処理
  def self.pos_basic(id)
    position = nil
    f = open($game_directory + '/data/bin/enepos/%03d' % id + ".position")
    position = f.read
    f.close
    return position.split("\n")
  end
  # アイテム参照基本処理
  def self.enemy_basic(id)
    enemy = nil
    f = open($game_directory + '/data/bin/enepos/%03d' % id + ".enepos")
    enemy = f.read
    f.close
    return enemy.split("\n")
  end
   # IDに対応する体位の名前を取得
  def self.position_name(id)
    return pos_basic(id)[0]
  end
  # IDに対応する体位の攻撃可能部位を取得
  def self.enable_target(id)
    targets = []
    pos_basic(id)[1].split(",").each{|target| targets << target.to_sym}
    return targets
  end
  # 敵IDの体位インデックスのサイズを取得
  def self.max_position_size(id)
    return enemy_basic(id).size
  end
  # 敵IDと体位インデックスに対応する体位IDを取得
  def self.enemy_pos(enemy_id, num = 0)
    return enemy_basic(enemy_id)[num].to_i
  end
  # 敵IDと体位インデックスに対応する攻撃可能部位を取得
  def self.enable_enemy_target(enemy_id, num = 0)
    return []
  end
  # 戦闘において、スキルが使用可能かどうかを返す
  def self.enable_skill?(skill, enemy_id)
    return true if skill.alignment.nil?
    pos_idx = BattleManager.force? ? 0 : BattleManager.position_index
    position = enemy_pos(enemy_id, pos_idx)
    active_part = enable_target(position)
    enable_enemy_target(enemy_id, pos_idx).each{|disable_part|
      active_part.delete(disable_part)
    }
    return active_part.include?(skill.alignment)
  end
end
