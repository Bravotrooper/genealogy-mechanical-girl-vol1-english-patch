#-----------------------------------------------------
# Game_System
# システムを管理するオブジェクトクラス。
# システム面での状態を保存。
# $systemに読み込ませて使用する。
# ⇒セーブデータと切り離し、すべてのデータに反映するよう改修
#-----------------------------------------------------

class Game_System
  # 公開インスタンス変数
  attr_accessor :bgm_volume               # BGM/BGS音量
  attr_accessor :se_volume                # ME/SE音量
  attr_accessor :lose_scene               # 敗北回想フラグ（1:アリ/2:ナシ/3:選択）
  attr_accessor :auto_message             # オートメッセージフラグ
  attr_accessor :message_speed            # 会話メッセージスピード（1:低速/2:中速/3:高速）
  attr_accessor :message_wait_speed       # メッセージ自動送り時の待ちスピード（1:低速/2:中速/3:高速）
  attr_accessor :game_level               # 難易度（0;VERYHARD/1:HARD/2:NORMAL/3:EASY/4:VERYEASY）
  attr_accessor :animation                # アニメーションフラグ
  attr_accessor :enemy_socks              # 敵の靴下表示（0:アリ,1:ナシ）
  attr_accessor :enemy_glasses            # 敵のメガネ表示（0:アリ,1:ナシ）
  attr_accessor :enemy_wear               # 敵の服着脱（0:着衣,1:脱ぎ,2:自動）
  attr_accessor :enemy_pants              # 敵のパンツ表示（0:着衣,1:脱ぎ,2:自動）
  attr_accessor :encount_enemies          # 遭遇した敵のリスト
  attr_accessor :already_system           #行ったことのある戦闘システム（敗け癖含む）
  attr_accessor :cursor_speed             # カーソルの移動速度
  attr_accessor :bind                     # キー配列
  attr_accessor :changeable_bgm           # BGMの変更可否
  attr_accessor :title_bg                 # タイトル画面の背景画像ID
  # 初期化
  def initialize
    @bgm_volume = 60
    @se_volume = 80
    @lose_scene = 3
    @auto_message = false
    @message_speed = 2
    @message_wait_speed = 2
    @game_level = 0
    @animation = true
    @enemy_socks = 0
    @enemy_glasses = 0
    @enemy_wear = 2
    @enemy_pants = 2
    @encount_enemies = $debug_mode ? [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,"ex00","ex01","ex02","ex03","ex04","ex05"] : []
    @already_system = []
    @cursor_speed = 2
    @changeable_bgm = true
    @title_bg = 0
    reset_keybind
  end
  # キーバインドのリセット
  def reset_keybind
    @bind = Key.default_keybind
  end
  # キーバインドの変更
  # 変更に失敗した場合falseを、成功した場合trueを返す
  def change_keybind(key, code)
    return false if !Key.display_char(code)
    key_haven = nil
    @bind.each{|k, bind|
      if bind == code
        key_haven = k
        break
      end
    }
    @bind[key_haven] = @bind[key] if !key_haven.nil?
    @bind[key] = code
    return true
  end
  # 難易度の配列
  def difficulties
    return ["NORMAL","EASY","VERYEASY"]
  end
end
