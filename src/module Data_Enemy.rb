#-----------------------------------------------------
# Data_Enemy
# 敵の情報を保有するモジュール。
#-----------------------------------------------------
module Data_Enemy
  # name:    キャラクタ名
  # title:   サブタイ名
  # play:    プレイ内容
  # description: 説明
  # sytem:   戦闘システム(symbol...mash,hold,cmd,qte)
  # layer: レイヤー指定(身体,顔,パンツ,服,精液)
  # chapter: チャプター番号,チャプターパート番号
  # bgm: 戦闘BGM
  # habit:  セリフ分岐敗けグセ数
  # time:  入力受付時間
  # アイテム参照基本処理
  def self.basic(id)
    data = nil
    f = open($game_directory + '/data/bin/enemy/%03d' % id + ".enemy")
    data = f.read
    f.close
    return data.split("\n")
  end
  def self.all
    ids = []
    enemies = []
    Dir.glob('data/bin/enemy/*.enemy').each{|file|
      file.slice!("data/bin/enemy/")
      file.slice!(".enemy")
      ids << file.to_i
    }
    ids.each{|id|
      enemies << {id: id(id), name: list_name(id), description: description(id)}
    }
    return enemies
  end
  def self.number
    return Dir.glob('data/bin/enemy/*.enemy').count
  end
  def self.id(id)
    return id
  end
  def self.name(id)
    return basic(id)[0]
  end
  def self.title(id)
    return basic(id)[1]
  end
  def self.play(id)
    return basic(id)[2]
  end
  def self.description(id)
    desc = basic(id)[3]
    desc.gsub!("\\n", "\n") if desc.include?("\\n")
    return desc
  end
  def self.system(id)
    return basic(id)[4].to_sym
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
  def self.habit(id)
    return basic(id)[8].to_i
  end
  def self.time(id)
    return basic(id)[9].to_i
  end
  # 例外チャプター置き換え番号
  def self.exp_chapter
    return [[16,4]]
  end
end
