# -----------------------------------------------------
# class Spriteset_ExtraEnemy
# 戦闘外の攻撃パターンが存在しない敵のグラフィックを表示するスプライトセット
# =====================================================
class Spriteset_ExtraEnemy
  attr_reader :enemy_id
  FACE_NUM = 12
  WEAR_NUM = 48
  # オブジェクト初期化
  def initialize(enemy_id, state)
    # 服の状態を設定
    if state == []
      #stateが渡されなかった場合はシステム設定を参照（通常戦闘）
      @state = {
        glasses: $system.enemy_glasses,
        socks: $system.enemy_socks,
        wear: $system.enemy_wear,
        pants: $system.enemy_pants
      }
      @position = 0 # パターン１:0/パターン２:1
    else
      #stateが渡された場合はその配列を参照（ギャラリーからの戦闘）
      @state = {
        glasses: state[0],
        socks: state[1],
        wear: state[2],
        pants: state[3]
      }
      @position = state[4] # パターン１:0/パターン２:1
    end
    # 全パターンを読み込む画像の変数
    # 服着脱設定が2:自動でなかった場合、設定番号を直接指定し以後変更禁止
    # 服の状態(着衣:0/脱衣:1)
    if @state[:wear] == 2
      @wear = 0
      @chg_wear = true
    else
      @wear = @state[:wear]
      @chg_wear = false
    end
    # パンツ設定が2:自動でなかった場合、設定番号を直接指定し以後変更禁止
    # パンツの状態(着衣:0/脱衣:1)
    if @state[:pants] == 2
      @pant = 0
      @chg_pant = true
    else
      @pant = @state[:pants]
      @chg_pant = false
    end
    @sperm = 0 # 精液の状態(ナシ:0/アリ:1)
    @attack = 0 # 攻撃状態(0:待機/1:攻撃/2:射精)
    @expression = 0 # 表情の状態(0:/1:/2:/3:)
    # 設定により読み込む画像を変化させる変数
    @socks = @state[:socks] # 靴下の状態(アリ:0/ナシ:1)
    @glasses = @state[:glasses] # メガネの状態(アリ:0/ナシ:1)
    # その他変数初期化
    @enemy_id = enemy_id
    @image_index = 0 # 描画されるシーケンス中の進行インデックス(全画像同期用)
    @face_index = 0 # 顔レイヤー用の進行インデックス
    @frame_count = 0 # フレームカウンタ
    @loaded = false # 画像リロードのフラグ
    @sync = false
    @fps = 5 # fps
    # 画像フォルダ
    @directory = $game_directory + '/data/img/enemy/' + sprintf("%03d/", @enemy_id)
    @sprite = Sprite_Base.new(0, 0)
    init_images
  end
  # オブジェクトの解放処理
  def dispose
    dispose_images
    dispose_sprites
    @enemy_id = nil
    @position = nil
    @wear = nil
    @pant = nil
    @sperm = nil
    @attack = nil
    @expression = nil
    @image_index = nil
    @face_index = nil
    @frame_count = nil
    @loaded = nil
    @init_index = nil
    @sync = nil
    @directory = nil
  end
  # スプライトの解放
  def dispose_sprites
    @sprite.dispose
    @sprite.vanish
    @sprite = nil
  end
  # 画像の初期ロード中か？
  def initializing?
    return !@loaded
  end
  # 画像の初期ロード
  def init_images
    if @state[:glasses] == 0 && @state[:socks] == 0
      ptn = 1
    elsif @state[:glasses] == 1 && @state[:socks] == 0
      ptn = 2
    elsif @state[:glasses] == 0 && @state[:socks] == 1
      ptn = 3
    elsif @state[:glasses] == 1 && @state[:socks] == 1
      ptn = 4
    end
    @image = Pis.load(@directory + sprintf('%02d.pis', ptn))
    VEffect.end_draw_loading
    @loaded = true
  end
  # 画像の解放
  def dispose_images
    DisposeHelper.deep(@image)
    @image = nil
  end
  # 画像の最大枚数
  # ※目の画像はこの2倍の枚数
  def seq_num
    return 12
  end
  # 画像送りにかけるフレーム数
  def fps
    return @fps
  end
  # 画像送りにかけるフレーム数を変更
  def fps=(val)
    @fps = val
  end
  # 更新
  def update
    if @loaded
      update_sprites
      draw_sprites
    else
      init_images
    end
  end
  # スプライトの更新
  def update_sprites
    process_count
    begin
      @sprite.image = @image[@image_index + (@expression * FACE_NUM) + (@wear * WEAR_NUM)]
    rescue => err
      raise err
      p body_id
      exit
    end
  end
  # 画像の同期用カウントの更新
  def process_count
    @frame_count += 1
    if @frame_count >= fps
      process_index
      @sync = true
      @frame_count = 0
    else
      @sync = false
    end
  end
  # 画像インデックスの更新
  def process_index
    if $system.animation
      @image_index += 1
      @face_index  += 1
      @image_index = 0 if @image_index >= seq_num
      @face_index  = 0 if @face_index  >= seq_num * 2
    else
      @image_index = 0
      @face_index  = 0
    end
  end
  # スプライトの描画
  def draw_sprites
    @sprite.draw
  end
  # 表情を変更する
  def expression=(num = 0)
    if @expression != num
      @need_reload = true
      @expression = num
    end
  end
  # 服の状態を変更する
  def wear=(num = 0)
    if @wear != num && @chg_wear
      @wear = num
    end
  end
  def ox=(x)
    @sprite.x = x
  end
  def oy=(y)
    @sprite.y = y
  end
  def z=(z)
    @sprite.z = @sprite.z + z
  end
end
