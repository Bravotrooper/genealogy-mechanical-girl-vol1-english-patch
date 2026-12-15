# -----------------------------------------------------
# module Data_EnemyRecollect
# 敗北回想メッセージとコマンドのデータ群、並びにモジュール
#------------------------------------------------------

module Data_EnemyRecollect
  # アイテム参照基本処理
  def self.basic(id)
    data = nil
    f = open($game_directory + '/data/bin/recollect/%03d' % id + ".basic")
    data = f.read
    f.close
    return data.split("\n")
  end
  def self.data(enemy_id)
    command = []
    command_flg = false
    sound_flg = false
    face_flg = false
    effects = nil
    sound = nil
    basic(enemy_id).each{|line|
      line = line.split("\t")
      case line[0]
      when "command"
        command_flg = true
        effects = []
        line.shift
        line.each{|effect| effects << effect.to_sym}
      when "sound"
        sound_flg = true
        line.shift
        sound = [line[0], line[1]]
      when "message"
        line.shift
        line[0] = "" if line[0] == "nil"
        line[1].gsub!("\\n", "\n") if line[1].include?("\\n")
        if command_flg
          if sound_flg
            command << {:command => effects, :sound => sound, :name => line[0], :message => line[1], :face => line[2]}
          else
            command << {:command => effects, :name => line[0], :message => line[1], :face => line[2]}
          end
        else
          if sound_flg
            command << {:sound => sound, :name => line[0], :message => line[1], :face => line[2]}
          else
            command << {:name => line[0], :message => line[1], :face => line[2]}
          end
        end
        command_flg = false
        sound_flg = false
        face_flg = false
        effects = nil
        sound = nil
      end
    }
    return command
  end
end
