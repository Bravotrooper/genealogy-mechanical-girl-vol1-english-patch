#-----------------------------------------------------
# Data_State
# ステート情報を保有するクラス。
#-----------------------------------------------------

module Data_State
  # name:       名前(String)
  # icon:       アイコンナンバー
  # restrict:   行動制約、行動の不可(true/false)
  # term_1:     解除条件1、戦闘終了時に解除(true/false)
  # auto:       自動解除にかかるターン数(-1以下で永続)
  # comrade:    付加時のメッセージ(味方)
  # enemy:      付加時のメッセージ(敵)
  # continuity: 継続時のメッセージ
  # remove:     解除時のメッセージ
  # effect:     class Buffに渡される引数の配列
  # duplication:重複可能か
  # 体位変更時に解除するステートか？
  def self.pos_uniq
    return []
  end
  def self.pos_uniq?(id)
    return pos_uniq.include?(id)
  end
  # ステートの総数を取得
  def self.number
    return Dir.glob('data/bin/state/*.state').count
  end
  # アイテム参照基本処理
  def self.basic(id)
    item = nil
    f = open($game_directory + '/data/bin/state/%03d' % id + ".state")
    item = f.read
    f.close
    return item.split("\n")
  end
  def self.name(id)
    return basic(id)[0]
  end
  def self.icon(id)
    icon = basic(id)[1]
    return icon == "nil" ? nil : icon.to_i
  end
  def self.restrict(id)
    return basic(id)[2] == "true"
  end
  def self.term_1(id)
    return basic(id)[3] == "true"
  end
  def self.auto(id)
    return basic(id)[4].to_i
  end
  def self.comrade(id)
    return basic(id)[5]
  end
  def self.enemy(id)
    return basic(id)[6]
  end
  def self.continuity(id)
    return basic(id)[7]
  end
  def self.remove(id)
    return basic(id)[8]
  end
  def self.effects(id)
    data = basic(id)[9]
    data.slice!("[[")
    data.slice!("]]")
    data = data.split("],[")
    effects = []
    data.each{|effect|
      pram = effect.split(",")
      effects << [pram[0].to_i, pram[1].to_i]
    }
    return effects
  end
  def self.duplication(id)
    return basic(id)[10] == "true"
  end
end
