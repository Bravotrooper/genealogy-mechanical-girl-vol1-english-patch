#-----------------------------------------------------
# Sprite_Phase
# マップ画面で現在値のマップ名を表示するスプライト
# @in_battle=true で戦闘画面用に変更
#-----------------------------------------------------

class Sprite_Phase < Sprite_Base
  FontSize = 18
  LogWidth = 180
  LogHeight = 35
  LogWidthDeco = 10
  RndDrawTime = 70
  # 初期化
  def initialize(x, y, scene = :map)
    super(x, y)
    @in_battle = scene == :battle
    @bg = Sprite_Base.new(x, 5)
    @bg.image = Image.new(LogWidth, LogHeight)
    @bg.image.box_fill(LogWidthDeco * 2 + LogHeight, 0, LogWidth, LogHeight, Const::BgColor)
    @bg.image.triangle_fill(LogWidthDeco * 2, 0, LogWidthDeco * 2 + LogHeight, 0, LogWidthDeco * 2 + LogHeight, LogHeight, Const::BgColor)
    @bg.image.triangle_fill(LogWidthDeco, 0, LogHeight, LogHeight, LogHeight + LogWidthDeco, LogHeight, Const::BgColor)
    @bg.image.triangle_fill(0, 0, LogWidthDeco, 0, LogHeight, LogHeight, Const::BgColor)
    @bg.z = 110
    self.image = Image_Message.new(LogWidth, LogHeight, :gotika)
    self.image.default_size = FontSize
    self.z = 120
    if @in_battle
      @rnd_draw_cnt = RndDrawTime
      draw_message
    else
      draw_start
    end
  end
  # 描画時X偏差
  def spacing_x
    return 80
  end
  # 描画時Y偏差
  def spacing_y
    return @in_battle ? 7 : 14
  end
  # ランダム文字描画
  def rnd_draw
    clear_text
    text = case @rnd_draw_cnt / 10
    when 0,1 ;('A'..'Z').to_a.shuffle[0..4].join + '-' + rand(10).to_s
    when 2 ; 'P' + ('A'..'Z').to_a.shuffle[0..3].join + '-' + rand(10).to_s
    when 3 ; 'PH' + ('A'..'Z').to_a.shuffle[0..2].join + '-' + rand(10).to_s
    when 4 ; 'PHA' + ('A'..'Z').to_a.shuffle[0..1].join + '-' + rand(10).to_s
    when 5 ; 'PHAS' + ('A'..'Z').to_a.shuffle[0] + '-' + rand(10).to_s
    when 6 ; 'PHASE-' + rand(10).to_s
    end
    self.image.draw_text(spacing_x, spacing_y, text)
    @rnd_draw_cnt += 1
    draw_message if @rnd_draw_cnt >= RndDrawTime
  end
  # メッセージの描画
  def draw_message
    clear_text
    # マップ中
    unless @in_battle
      if $player.chapter == 0
        chap = [0, 0]
      else
        chap = Data_Enemy.chapter($player.chapter - 1)
      end
      self.image.draw_text(spacing_x, spacing_y, ('PHASE-' + chap[0].to_s))
    else
      chap = Data_Enemy.chapter(BattleManager.enemy_id)
      self.image.draw_text(spacing_x, spacing_y, ('PHASE-' + chap[0].to_s))
      self.image.draw_text(spacing_x, spacing_y + 15, ('Turn-' + BattleManager.turn.to_s))
    end
  end
  # メッセージのクリア
  def clear_text
    self.image.fill([0, 0, 0, 0])
  end
  # 描画開始（描画カウントを０にリセット）
  def draw_start
    @rnd_draw_cnt = 0
  end
  # 戦闘設定変更
  def in_battle
    @in_battle = true
  end
  # X座標を変更（@bg反映）
  def x=(x)
    super(x)
    @bg.x = x
  end
  # 表示／非表示（@bg反映）
  def visible=(bool)
    super(bool)
    @bg.visible = bool
  end
  # 更新処理
  def update
    rnd_draw if @rnd_draw_cnt < RndDrawTime
    super
    self.draw
    @bg.draw
  end
  # 解放
  def dispose
    super
    @bg.image.dispose
    @bg.dispose
    @bg.vanish
    @bg = nil
    @map_id = nil
  end
end
