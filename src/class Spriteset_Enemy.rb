# -----------------------------------------------------
# class Spriteset_Enemy
# 戦闘において敵のグラフィックを表示するスプライトセット
# =====================================================
#   image_sperm;精液レイヤー (24~26)
#   image_wear;服レイヤー (27~38)
#   image_pants;パンツレイヤー (39~44)
#   image_face;顔レイヤー(00~23)
#   image_body;身体レイヤー(45~56)
#------------------------------------------------------
class Spriteset_Enemy
  # パターン１つに対する読み込むPIS数の定数
  PATTERN_SET_NUM = 57
  # 部位ごとの最初の整理番号の定数
  SPERM_NUM = 24
  WEAR_NUM = 27
  PANTS_NUM = 39
  BODY_NUM = 45
  attr_reader :enemy_id
  attr_reader :position
  attr_reader :sperm
  attr_reader :image_index
  attr_reader :face_index
  attr_reader :sync       # 外部同期用フラグ/書き込み禁止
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
    @init_index = 0
    @sync = false
    @fps = 5 # fps
    # 画像フォルダ
    @directory = $game_directory + '/data/img/enemy/' + sprintf("%03d/", @enemy_id)
    # レイヤーの順番を読み込む
    # エクストライベントの場合エラーを吐くのでData_Extraから参照
    begin
      create_sprites(Data_Enemy.layer(enemy_id))
    rescue
      Data_Extra.all.each{|dat| create_sprites(dat[:layer]) if dat[:id] == enemy_id}
    end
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
  # スプライトの生成
  # wip zは何かしらのバイナリを参照する
  def create_sprites(layer)
    # 身体レイヤー
    @sprite_body = Sprite_Base.new(0, 0)
    @sprite_body.z = layer[0]
    # 顔レイヤー
    @sprite_face = Sprite_Base.new(0, 0)
    @sprite_face.z = layer[1]
    # パンツレイヤー
    @sprite_pants = Sprite_Base.new(0, 0)
    @sprite_pants.z = layer[2]
    # 服レイヤー
    @sprite_wear = Sprite_Base.new(0, 0)
    @sprite_wear.z = layer[3]
    # 精液レイヤー
    @sprite_sperm = Sprite_Base.new(0, 0)
    @sprite_sperm.z = layer[4]
  end
  # 全体のzを変更（加算処理）
  def z=(z)
    @sprite_body.z  = @sprite_body.z  + z
    @sprite_face.z  = @sprite_face.z  + z
    @sprite_pants.z = @sprite_pants.z + z
    @sprite_wear.z  = @sprite_wear.z  + z
    @sprite_sperm.z = @sprite_sperm.z + z
  end
  # スプライトの解放
  def dispose_sprites
    @sprite_body.dispose
    @sprite_body.vanish
    @sprite_face.dispose
    @sprite_face.vanish
    @sprite_pants.dispose
    @sprite_pants.vanish
    @sprite_wear.dispose
    @sprite_wear.vanish
    @sprite_sperm.dispose
    @sprite_sperm.vanish
    @sprite_body = nil
    @sprite_face = nil
    @sprite_pants = nil
    @sprite_wear = nil
    @sprite_sperm = nil
  end
  # 画像の初期ロード中か？
  def initializing?
    return !@loaded
  end
  # 画像の初期ロード
  # 0;身体
  # 1;パンツ
  # 2;服
  # 3;精液
  # 4;顔
  def init_images
    case @init_index
    when 0
      # 身体
      @image_body = []
      @image_body[0] = [] # [0]...パターン１
      @image_body[1] = [] # [1]...パターン２
      (0..5).each{|idx|
        begin
          @image_body[0][idx] = Pis.load(@directory + sprintf('%03d.pis', EnemyGraphic.compensate(@enemy_id, idx + BODY_NUM + (@socks * 6))))
        rescue
          @image_body[0][idx] = nil
        end
        begin
          @image_body[1][idx] = Pis.load(@directory + sprintf('%03d.pis', EnemyGraphic.compensate(@enemy_id, idx + BODY_NUM + (@socks * 6) + PATTERN_SET_NUM)))
        rescue
          @image_body[1][idx] = nil
        end
      }
    when 1
      # パンツ
      @image_pants = []
      @image_pants[0] = [] # [0]...パターン１
      @image_pants[1] = [] # [1]...パターン２
      (0..5).each{|idx|
        begin
          @image_pants[0][idx] = Pis.load(@directory + sprintf('%03d.pis', idx + PANTS_NUM))
        rescue
          @image_pants[0][idx] = nil
        end
        begin
          @image_pants[1][idx] = Pis.load(@directory + sprintf('%03d.pis', idx + PANTS_NUM + PATTERN_SET_NUM))
        rescue
          @image_pants[1][idx] = nil
        end
      }
    when 2
      # 服
      @image_wear = []
      @image_wear[0] = [] # [0]...パターン１
      @image_wear[1] = [] # [1]...パターン２
      (0..5).each{|idx|
        begin
          @image_wear[0][idx] = Pis.load(@directory + sprintf('%03d.pis', EnemyGraphic.compensate(@enemy_id, idx + WEAR_NUM + (@socks * 6))))
        rescue
          @image_wear[0][idx] = nil
        end
        begin
          @image_wear[1][idx] = Pis.load(@directory + sprintf('%03d.pis', EnemyGraphic.compensate(@enemy_id, idx + WEAR_NUM + (@socks * 6) + PATTERN_SET_NUM)))
        rescue
          @image_wear[1][idx] = nil
        end
      }
    when 3
      # 精液
      @image_sperm = []
      @image_sperm[0] = [] # [0]...パターン１
      @image_sperm[1] = [] # [1]...パターン２
      (0..2).each{|idx|
        begin
          @image_sperm[0][idx] = Pis.load(@directory + sprintf('%03d.pis', idx + SPERM_NUM))
        rescue
          @image_sperm[0][idx] = nil
        end
        begin
          @image_sperm[1][idx] = Pis.load(@directory + sprintf('%03d.pis', idx + SPERM_NUM + PATTERN_SET_NUM))
        rescue
          @image_sperm[1][idx] = nil
        end
      }
    when 4
      load_image_face
    else
      VEffect.end_draw_loading
      @loaded = true
    end
    @init_index += 1
  end
  # 画像のリロード
  def load_images
    load_image_face
    @need_reload = false
  end
  # 顔レイヤーのロード
  def load_image_face
    DisposeHelper.deep(@image_face)      # ← 深い入れ子が来ても確実にdispose
    @image_face = nil
    @image_face = Pis.load(
      @directory + sprintf(
        '%03d.pis',
        EnemyGraphic.compensate(
          @enemy_id,
          @glasses * 12 + @position * PATTERN_SET_NUM + @attack * 4 + @expression
        )
      )
    )
  end
  # 画像の解放
  def dispose_images
    DisposeHelper.deep(@image_body)
    DisposeHelper.deep(@image_pants)
    DisposeHelper.deep(@image_wear)
    DisposeHelper.deep(@image_sperm)
    DisposeHelper.deep(@image_face)
    @image_body = @image_pants = @image_wear = @image_sperm = @image_face = nil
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
    load_images if @need_reload
    process_count
    # image番号取得
    # EnemyGraphicから読み込む画像の番号を取得し、
    # パターン１つのPIS数とレイヤーの最初の番号を引く
    # →image配列の番号になる
    # 身体番号
    body_id = EnemyGraphic.compensate(
      @enemy_id,
      BODY_NUM + @wear * 3 + @attack + @position * PATTERN_SET_NUM
    ) - @position * PATTERN_SET_NUM - BODY_NUM
    # パンツ番号
    pants_id = EnemyGraphic.compensate(
      @enemy_id,
      PANTS_NUM + @wear * 3 + @attack + @position * PATTERN_SET_NUM
    ) - @position * PATTERN_SET_NUM - PANTS_NUM
    # 服番号
    wear_id = EnemyGraphic.compensate(
      @enemy_id,
      WEAR_NUM + @wear * 3 + @attack + @position * PATTERN_SET_NUM
    ) - @position * PATTERN_SET_NUM - WEAR_NUM
    # 精液番号
    sperm_id = EnemyGraphic.compensate(
      @enemy_id,
      SPERM_NUM + @attack + @position * PATTERN_SET_NUM
    ) - @position * PATTERN_SET_NUM - SPERM_NUM
    begin
      @sprite_body.image = @image_body[@position][body_id][@image_index]
    rescue
      p sprintf("body　pos:%d　id:%d　index:%d", @position, body_id, @image_index)
      exit
    end
    begin
      @sprite_pants.image = @image_pants[@position][pants_id][@image_index]
    rescue
      p sprintf("pants　pos:%d　id:%d　index:%d", @position, pants_id, @image_index)
      exit
    end
    begin
      @sprite_wear.image = @image_wear[@position][wear_id][@image_index]
    rescue
      p sprintf("wear　pos:%d　id:%d　index:%d", @position, wear_id, @image_index)
      exit
    end
    begin
      @sprite_sperm.image = @image_sperm[@position][sperm_id][@image_index]
    rescue
      p sprintf("sperm　pos:%d　id:%d　index:%d", @position, sperm_id, @image_index)
      exit
    end
    begin
      @sprite_face.image = @image_face[@face_index]
    rescue
      p sprintf("face　index:%d", @face_index)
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
    @sprite_body.draw
    @sprite_face.draw
    @sprite_pants.draw if @pant == 0
    @sprite_wear.draw
    @sprite_sperm.draw if @sperm == 1
  end
  # 体位の変更
  def position=(position)
    if @position != position
      @need_reload = true
      @position = position
    end
  end
  # 待機状態に戻す
  def stand
    if @attack != 0
      @need_reload = true
      @attack = 0
    end
  end
  # 攻撃状態にする
  def attack=(num = 1)
    if @attack != num
      @need_reload = true
      @attack = num
    end
  end
  # 表情を変更する
  def expression=(num = 0)
    if @expression != num
      @need_reload = true
      @expression = num
    end
  end
  # 攻撃状態と表情を同期して変更する
  def attack_expression=(num = 1)
    if (@attack != num) || (@expression != num)
      @need_reload = true
      case num
      when 0
        @expression = BattleManager.break_wear? ? 2 : 0
      when 1
        @expression = 1
      end
      @attack = num
    end
  end
  # 服の状態を変更する
  def wear=(num = 0)
    if @wear != num && @chg_wear
      @wear = num
    end
  end
  # パンツの状態を変更する
  def pant=(num = 0)
    if @pant != num && @chg_pant
      @pant = num
    end
  end
  # 精液の状態を変更する
  def sperm=(num = 0)
    if @sperm != num
      @sperm = num
    end
  end
  # トドメの一撃変更
  def finish_strike
    self.attack = 2 #射精モーション
    @fps = 8 #低速
    #ループを最初から
    @image_index = 0
    @face_index = 0
  end
  def ox=(x)
    @sprite_body.x = x
    @sprite_pants.x = x
    @sprite_wear.x = x
    @sprite_sperm.x = x
    @sprite_face.x = x
  end
  def oy=(y)
    @sprite_body.y = y
    @sprite_pants.y = y
    @sprite_wear.y = y
    @sprite_sperm.y = y
    @sprite_face.y = y
  end
end
