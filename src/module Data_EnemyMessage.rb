#-----------------------------------------------------
# Data_EnemyMessage
# 戦闘における敵のメッセージのデータ。
#-----------------------------------------------------
module Data_EnemyMessage
  # アイテム参照基本処理
  def self.basic(id)
    data = nil
    f = open($game_directory + '/data/bin/enemes/%03d.' % id + self.ext(id))
    data = f.read
    data = data.split("\n")
    f.close
    message = {}
    # 戦闘開始時
    message[:start] = message_edit(data[0].split("\t"))
    # ORGが50%を切る
    message[:half] = message_edit(data[1].split("\t"))
    # ORGが20%を切る
    message[:twenty] = message_edit(data[2].split("\t"))
    # あきらめる
    message[:giveup] = message_edit(data[3].split("\t"))
    # ターン１-攻撃時
    message[:attack1] = message_edit(data[4].split("\t"))
    # ターン１-コマンド失敗
    message[:miss1] = message_edit(data[5].split("\t"))
    # ターン２-攻撃時
    message[:attack2] = message_edit(data[6].split("\t"))
    # ターン２-コマンド失敗
    message[:miss2] = message_edit(data[7].split("\t"))
    # ターン３-攻撃時
    message[:attack3] = message_edit(data[8].split("\t"))
    # ターン３-コマンド失敗
    message[:miss3] = message_edit(data[9].split("\t"))
    # ターン４-攻撃時
    message[:attack4] = message_edit(data[10].split("\t"))
    # ターン４-コマンド失敗
    message[:miss4] = message_edit(data[11].split("\t"))
    # ターン５-攻撃時
    message[:attack5] = message_edit(data[12].split("\t")) unless data[12].nil?
    # ターン５-コマンド失敗
    message[:miss5] = message_edit(data[13].split("\t")) unless data[12].nil?
    # ターン６-攻撃時
    message[:attack6] = message_edit(data[14].split("\t")) unless data[12].nil?
    # ターン６-コマンド失敗
    message[:miss6] = message_edit(data[15].split("\t")) unless data[12].nil?
    return message
  end
  def self.message_edit(messagies)
    sentence = []
    messagies.each{|message|
      message.gsub!("\\n", "\n") if message.include?("\\n")
      sentence << message
    }
    return sentence
  end
  # メッセージデータへのアクセス
  def self.data(id)  # 体位毎のメッセージ表示位置
    return basic(id)
  end
  # 顔グラフィックのアドレス
  def self.image_path(id)
    Dir.glob($game_directory + '/data/img/faces/**/*').each{|file|
      return file if file.include?('%03d.pis' % id)
    }
  end
  # 拡張子条件分岐（敗けグセ参照）
  def self.ext(id)
    cnt = 0
    $player.states.each{|state| cnt = cnt += 1 if state.icon == 0 }
    return cnt < Data_Enemy.habit(id) ? "normal" : "habit"
  end
  # 顔グラフィックをImageオブジェクトで取得
  def self.image(id)
    begin
      image = self.image_path(id)
    rescue
      image = nil
    end
    return image
  end
  # 戦闘開始時のメッセージを取得
  def self.start(id)
    cmd = self.data(id)[:start]
    dat = {}
    dat[:face] = cmd[0].to_i
    dat[:message] = cmd[1..-1]
    dat[:message] = dat[:message][rand(dat[:message].size - 1)]
    return dat
  end
  # ORGが50%メッセージを取得
  def self.half(id)
    cmd = self.data(id)[:half]
    dat = {}
    dat[:face] = cmd[0].to_i
    dat[:message] = cmd[1..-1]
    dat[:message] = dat[:message][rand(dat[:message].size - 1)]
    return dat
  end
  # ORGが20%メッセージを取得
  def self.twenty(id)
    cmd = self.data(id)[:twenty]
    dat = {}
    dat[:face] = cmd[0].to_i
    dat[:message] = cmd[1..-1]
    dat[:message] = dat[:message][rand(dat[:message].size - 1)]
    return dat
  end
  # あきらめるメッセージを取得
  def self.giveup(id)
    cmd = self.data(id)[:giveup]
    dat = {}
    dat[:face] = cmd[0].to_i
    dat[:message] = cmd[1..-1]
    dat[:message] = dat[:message][rand(dat[:message].size - 1)]
    return dat
  end
  # 攻撃時のメッセージを取得
  def self.attack(id)
    symbol = "attack" + BattleManager.turn.to_s
    cmd = self.data(id)[symbol.to_sym]
    dat = {}
    dat[:face] = cmd[0].to_i
    dat[:message] = cmd[1..-1]
    dat[:message] = dat[:message][rand(dat[:message].size)]
    return dat
  end
  # コマンド失敗を取得
  def self.miss(id)
    symbol = "miss" + BattleManager.turn.to_s
    cmd = self.data(id)[symbol.to_sym]
    dat = {}
    dat[:face] = cmd[0].to_i
    dat[:message] = cmd[1..-1]
    dat[:message] = dat[:message][rand(dat[:message].size)]
    return dat
  end
end
