#-----------------------------------------------------
# class Spriteset_Target
# バトル画面の照準を設定するウィンドウクラス。
#-----------------------------------------------------
class Spriteset_Target < Spriteset_BattleSystem
  MoveSpeed = 15
  MoveEdge = 263
  MeterMarginX = 281
  # コマンドの画像読み込み
  def cmd_images
    # 照準メータ背景
    @command_image[:meter_bk] = Sprite_Base.new(0, 324*Const::Scale)
    @command_image[:meter_bk].image = Image.load($game_directory + "/data/img/battle/target_meter.png")
    @command_image[:meter_bk].z = 100
    # 照準メータ
    @command_image[:meter] = Sprite_Base.new(target_position, 335.5*Const::Scale)
    @command_image[:meter].image = Image.new(target_length, 7)
    @command_image[:meter].image.box_fill(0, 0, target_length, 7, Const::Palette[:green])
    @command_image[:meter].z = 110
    # 照準ポインタ
    @command_image[:pointer] = Sprite_Base.new(MoveEdge, 312*Const::Scale)
    @command_image[:pointer].image = Image.load($game_directory + "/data/img/battle/target_pointer.png")
    @command_image[:pointer].z = 120
    @move_dir = :right
    @target_within = true
    @pointer_orig = @command_image[:pointer].image
    @meter_orig   = @command_image[:meter].image
    @tinted = {}
    @tinted[:pointer] = @pointer_orig.change_hls(-120, 0, 0)
    @tinted[:meter]   = @meter_orig.change_hls(-120, 0, 0)
  end
  # 戦闘システムのキャプション
  def system_cap
    return "Stop on Confirm!"
  end
  # 照準のセットアップ
  def target_setup
    unless @target_within
      @command_image[:pointer].image = @pointer_orig
      @command_image[:meter].image   = @meter_orig
      @target_within = true
    end
    @command_image[:pointer].x = MoveEdge
    @command_image[:meter].x   = target_position
  end
  # 照準の位置(ランダマイズ)
  def target_position
    return rand(540 - target_length) * Const::Scale + MeterMarginX
  end
  # 照準の長さ
  def target_length
    case $system.game_level
    when 0 ; return 79
    when 1 ; return 150
    when 2 ; return 541
    end
  end
  # 更新
  def update
    super
    @command_image.each{|key, image|
      image.update
      image.draw
    }
  end
  # ポインタの動作処理
  def moving_pointer
    if @move_dir == :right
      if @command_image[:pointer].x + MoveSpeed < 983
        @command_image[:pointer].x += MoveSpeed
      else
        @move_dir = :left
      end
    elsif @move_dir == :left
      if @command_image[:pointer].x - MoveSpeed > MoveEdge
        @command_image[:pointer].x -= MoveSpeed
      else
        @move_dir = :right
      end
    end
  end
  # ポインタが照準の範囲内か？
  def target_within?
    sw = @command_image[:pointer].scale_w rescue nil
    pw = sw || @command_image[:pointer].image.width
    p_x = @command_image[:pointer].x + pw / 2
    mw = @command_image[:meter].scale_w rescue nil
    mw = mw || @command_image[:meter].image.width
    left  = @command_image[:meter].x
    right = left + mw
    within = (left <= p_x && p_x <= right)
    # 毎回、キャッシュか元絵のどちらかを直接セット
    if within
      @command_image[:pointer].image = @pointer_orig
      @command_image[:meter].image   = @meter_orig
      @target_within = true
    else
      @command_image[:pointer].image = @tinted[:pointer]
      @command_image[:meter].image   = @tinted[:meter]
      @target_within = false
    end
    return @target_within
   end
  # 解放処理
  def dispose
    if @command_image
      @command_image[:pointer].image = @pointer_orig if @pointer_orig
      @command_image[:meter].image   = @meter_orig   if @meter_orig
      @command_image.each{|_, spr| spr.dispose}
    end
    # ★キャッシュは自前で破棄（この時点でどのスプライトにもアタッチされていない）
    if @tinted
      @tinted.each{|_, img| img.dispose if img && !img.disposed?}
    end
    @command_image = nil
    @tinted = nil
    @pointer_orig = nil
    @meter_orig = nil
    super
   end
end
