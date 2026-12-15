#-----------------------------------------------------
# Data_EnemyScene
# 戦闘における敵の行動のデータ。
# →敗北回想と同じシステムを採用
# messageとattackのコマンドを区切りにして実行
# :message仕様
# name,message,face
# :attack仕様
# mash ⇒ 1:ダメージ,2:スリップダメージ
# hold ⇒ 1:呼吸ダメージ,2:息止めダメージ（-で回復）
# cmd  ⇒ 1:ダメージ,2:スリップダメージ
# qte  ⇒ 1:ダメージ,2:スリップダメージ,3:名前,4:メッセージ,5:正解選択肢番号,6,難易度除外選択肢番号,7~:選択肢1~
#-----------------------------------------------------
module Data_EnemyScene
  # アイテム参照基本処理
  def self.basic(id, ext)
    data = nil
    command = []
    command_flg = false
    sound_flg = false
    face_flg = false
    effects = nil
    sound = nil
    f = open($game_directory + '/data/bin/enemes/%03d' % id + ext)
    data = f.read
    data = data.split("\n")
    f.close
    data.each{|line|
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
      when "attack"
        line.shift
        if command_flg
          if sound_flg
            command << {:command => effects, :sound => sound, :attack => line}
          else
            command << {:command => effects, :attack => line}
          end
        else
          if sound_flg
            command << {:sound => sound, :attack => line}
          else
            command << {:attack => line}
          end
        end
        command_flg = false
        sound_flg = false
        face_flg = false
        effects = nil
        sound = nil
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
      when "turn"
        if command_flg
          if sound_flg
            command << {:command => effects, :sound => sound, :turn => line}
          else
            command << {:command => effects, :turn => line}
          end
        else
          if sound_flg
            command << {:sound => sound, :turn => line}
          else
            command << {:turn => line}
          end
        end
        command_flg = false
        sound_flg = false
        face_flg = false
        effects = nil
        sound = nil
      when "finish"
        line.shift
        if command_flg
          if sound_flg
            command << {:command => effects, :sound => sound, :finish => line[0].to_sym}
          else
            command << {:command => effects, :finish => line[0].to_sym}
          end
        else
          if sound_flg
            command << {:sound => sound, :finish => line[0].to_sym}
          else
            command << {:finish => line[0].to_sym}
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
  # 戦闘シナリオ
  def self.scene(id)
    return self.basic(id, ".scene")
  end
  # トドメシナリオ
  def self.finish(id)
    h_cnt = 0
    $player.states.each{|state| h_cnt = h_cnt += 1 if state.icon == 0 }
    if BattleManager.turn == 1
      if h_cnt < Data_Enemy.habit(id)
        return self.basic(id, ".ejaci") # 通常-早漏
      else
        return self.basic(id, ".ejachi") # 敗けグセ-早漏
      end
    end
    case BattleManager.spriteset.enemy.position
    when 0
      if h_cnt < Data_Enemy.habit(id)
        return self.basic(id, ".ejac1") # 通常-パターン1
      else
        return self.basic(id, ".ejach1") # 敗けグセ-パターン1
      end
    when 1
      if h_cnt < Data_Enemy.habit(id)
        return self.basic(id, ".ejac2") # 通常-パターン2
      else
        return self.basic(id, ".ejach2") # 敗けグセ-パターン2
      end
    end
  end
end
