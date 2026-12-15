#-----------------------------------------------------
# class Spriteset_Subtitle
# チャプター移行時のサブタイトルを表示するスプライトセットクラス。
#-----------------------------------------------------
class Spriteset_Subtitle
  FadeTime = 30
  RndDrawTime = 40
  HoldTime = 90
  # 初期化
  def initialize
    @active = false
    @bg = Sprite_Base.new(0, 0)
    @bg.image = Image_Message.new(Const::AppWidth, Const::AppHeight, :gotika, C_BLACK)
    @bg.image.default_size = 16
    @bg.image.draw_text(24, 2, "p.d.creations")
    @bg.image.draw_text(674, 519, "Riona's milking laboratory")
    @bg.image.line(0, 18, 183, 18, C_WHITE)
    @bg.image.line(183, 18, 193, 8, C_WHITE)
    @bg.image.line(193, 8, Const::AppWidth, 8, C_WHITE)
    @bg.image.line(0, 531, Const::AppWidth, 531, C_WHITE)
    @bg.alpha = 0
    @bg.z = 1000
    @phase = Sprite_Base.new(0, Const::AppHeight/2 - 60)
    @phase.image = Image_Message.new(Const::AppWidth, 20, :gotika)
    @phase.image.default_size = 20
    @phase.z = @bg.z + 1
    @title = Sprite_Base.new(0, Const::AppHeight/2 - 30)
    @title.image  = Image_Message.new(Const::AppWidth, 60, :tanugo)
    @title.image.default_size = 32
    @title.z = @bg.z + 1
    @rnd_draw_cnt = RndDrawTime
  end
  # フェーズの情報を設定
  def phase_set
    if $player.chapter == 0
      @chapter_num = [0, 0]
      @chapter_name = "Prologue"
    else
      @chapter_num = Data_Enemy.chapter($player.chapter - 1)
      @chapter_name = Data_Enemy.title($player.chapter - 1)
    end
    @name_draw_cnt = @chapter_name.length * 5
  end
  # 表示開始
  def display_start
    phase_set
    @active = true
    @phase.alpha = 255
    @title.alpha = 255
    @hold_cnt = HoldTime
    @fade_mode = :in
    @rnd_draw_cnt = 0
    @title_length = 0
  end
  # フェード処理
  def fade
    case @fade_mode
    when :in
      @bg.alpha = @bg.alpha + (255.0 / FadeTime)
      if @bg.alpha >= 255
        @bg.alpha = 255
        @fade_mode = nil
      end
    when :out
      @phase.alpha = @phase.alpha - (255.0 / FadeTime)
      @title.alpha = @title.alpha - (255.0 / FadeTime)
      @bg.alpha = @bg.alpha - (255.0 / FadeTime)
      if @bg.alpha <= 0
        @phase.alpha = 0
        @title.alpha = 0
        @bg.alpha = 0
        @phase.image.clear
        @title.image.clear
      @fade_mode = nil
        @active = false
      end
    end
  end
  # ランダム文字描画
  def rnd_draw
    @phase.image.clear
    text = case @rnd_draw_cnt / 5
    when 0,1 ;('a'..'z').to_a.shuffle[0..4].join + rand(10).to_s + '-' + rand(10).to_s
    when 2 ; 'p' + ('a'..'z').to_a.shuffle[0..3].join + rand(10).to_s + '-' + rand(10).to_s
    when 3 ; 'ph' + ('a'..'z').to_a.shuffle[0..2].join + rand(10).to_s + '-' + rand(10).to_s
    when 4 ; 'pha' + ('a'..'z').to_a.shuffle[0..1].join + rand(10).to_s + '-' + rand(10).to_s
    when 5 ; 'phas' + ('a'..'z').to_a.shuffle[0] + rand(10).to_s + '-' + rand(10).to_s
    when 6 ; 'phase' + rand(10).to_s + '-' + rand(10).to_s
    when 7 ; 'phase' + @chapter_num[0].to_s + '-' + rand(10).to_s
    when 8 ; 'phase' + @chapter_num[0].to_s + '-' + @chapter_num[1].to_s
    end
    @phase.image.draw_text(0, 0, text, 960)
    @rnd_draw_cnt += 1
  end
  # サブタイトル順番描画
  def name_draw
    @title.image.clear
    text = ""
    (@title_length / 5).times{|n| text = text + @chapter_name[n]}
    @title.image.draw_text(0, 0, text, 960)
    @title_length += 1
  end
  # 一括描画
  def bunch_draw
    @bg.alpha = 255
    @fade_mode = nil
    @rnd_draw_cnt = RndDrawTime + 1
    @title_length = @name_draw_cnt + 1
    clear_text
    @phase.image.draw_text(0, 0, 'phase' + @chapter_num[0].to_s + '-' + @chapter_num[1].to_s, 960)
    @title.image.draw_text(0, 0, @chapter_name, 960)
  end
  # 更新
  def update
    return unless @active
    bunch_draw if Key.push?(:ok) && @hold_cnt != 0
    fade
    rnd_draw if @rnd_draw_cnt <= RndDrawTime && @fade_mode.nil?
    name_draw if @title_length <= @name_draw_cnt && @rnd_draw_cnt >= RndDrawTime
    if @title_length >= @name_draw_cnt
      if @hold_cnt > 0
        @hold_cnt = 0 if Key.push?(:ok)
        @hold_cnt -= 1
      else
        @fade_mode = :out
      end
    end
    @bg.draw
    @phase.draw
    @title.draw
  end
  # メッセージのクリア
  def clear_text
    @phase.image.clear
    @title.image.clear
  end
  # アクティブ状態へのアクセス
  def active?
    return @active
  end
end
