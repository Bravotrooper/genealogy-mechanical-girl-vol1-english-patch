#-----------------------------------------------------
# Data_Extra
# エクストラシーンの情報を保有するモジュール。
#-----------------------------------------------------
module Data_Extra
  # name:    キャラクタ名
  # play:    プレイ内容
  # description: 説明
  # system:   システム(symbo l...イラスト:illust;CGのみ:cg,回想あり:rec,戦闘あり:battle)
  # id: 読み込む画像データID
  # layer: レイヤー指定(身体,顔,パンツ,服,精液)
  # chapter: チャプター番号,チャプターパート番号
  # bgm: 戦闘BGM
  # アイテム参照基本処理
  def self.basic(id)
    data = nil
    f = open($game_directory + '/data/bin/extra/%03d' % id + ".enemy")
    data = f.read
    f.close
    return data.split("\n")
  end
  def self.all
    ids = []
    enemies = []
    self.number.times{|i|
      data = self.basic(i)
      enemies << {play: data[1], system: data[3].to_sym, id: data[4].to_i, layer: data[5].split(",").map(&:to_i)}
    }
    return enemies
  end
  def self.number
    return Dir.glob('data/bin/extra/*.enemy').count
  end
  def self.name(id)
    return basic(id)[0]
  end
  def self.play(id)
    return basic(id)[1]
  end
  def self.description(id)
    desc = basic(id)[2]
    desc.gsub!("\\n", "\n") if desc.include?("\\n")
    return desc
  end
  def self.system(id)
    return basic(id)[3].to_sym
  end
  def self.id(id)
    return basic(id)[4].to_i
  end
  def self.layer(id)
    return basic(id)[5].split(",").map(&:to_i)
  end
  def self.chapter(id)
    return basic(id)[6].split(",").map(&:to_i)
  end
  def self.bgm(id)
    return basic(id)[7]
  end
end
