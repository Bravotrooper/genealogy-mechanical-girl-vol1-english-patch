#-----------------------------------------------------
# class Spriteset_Subtitle
# システム表示をするスプライトセットクラス。
# 戦闘システム,ターン
#-----------------------------------------------------
class Spriteset_Systemscreen
  attr_reader :screen_end
  FadeTime = 15
  RndDrawTime = 40
  HoldTime = 60
  FinHoldTime = 230
  # 初期化
  def initialize
    @screen_end = false
    @active = false
    @bg = Sprite_Base.new(0, 0)
    @bg.alpha = 0
    @bg.z = 1000
    @sys_bg_img = Image_Message.new(Const::AppWidth, Const::AppHeight, :gotika, [204, 0, 0, 0])
    @sys_bg_img.default_size = 16
    @sys_bg_img.draw_text(24, 2, "p.d.creations")
    @sys_bg_img.draw_text(674, 519, "Riona's milking laboratory")
    @sys_bg_img.line(0, 18, 183, 18, C_WHITE)
    @sys_bg_img.line(183, 18, 193, 8, C_WHITE)
    @sys_bg_img.line(193, 8, Const::AppWidth, 8, C_WHITE)
    @sys_bg_img.line(0, 531, Const::AppWidth, 531, C_WHITE)
    @turn_bg_img = Image_Message.new(Const::AppWidth, Const::AppHeight, :gotika)
    @turn_bg_img.default_size = 16
    @turn_bg_img.box_fill(0, 220, Const::AppWidth, 320, [204, 0, 0, 0])
    @turn_bg_img.line(0, 236, 183, 236, C_WHITE)
    @turn_bg_img.line(183, 236, 193, 226, C_WHITE)
    @turn_bg_img.line(193, 226, Const::AppWidth, 226, C_WHITE)
    @turn_bg_img.line(0, 314, Const::AppWidth, 314, C_WHITE)
    @turn_bg_img.draw_text(24, 222, "p.d.creations")
    @turn_bg_img.draw_text(674, 302, "Riona's milking laboratory")
    @text_sprite = Sprite_Base.new(0, Const::AppHeight/2 - 25)
    @text_sprite.image  = Image_Message.new(Const::AppWidth, 60, :gotika)
    @text_sprite.image.default_size = 50
    @text_sprite.z = @bg.z + 1
    @rnd_draw_cnt = RndDrawTime
    name_init
    system_set(:type)
  end
  # 一括表示を禁止する表示タイプか？
  def bunch_ban_type?
    return [:win,:lose].include?(@system_sym)
  end
  # message_windowのアクセス
  def message_window=(window)
    @message_window = window
  end
  # 戦闘システム名と情報の初期化
  def name_init
    @system = {}
    @system[:mash] = "MASHING"
    @system[:hold] = "TARGET"
    @system[:cmd] = "COMMMAND"
    @system[:qte] = "SELECT"
    @system[:last] = "LAST"
  end
  # 戦闘システムの情報を設定
  def system_set(sym)
    @system_sym = sym
    @text = case @system_sym
    when :type
      @hold_cnt = HoldTime
      @bg.image = @sys_bg_img
      @system[BattleManager.force?] + " BATTLE"
    when :turn
      @hold_cnt = HoldTime
      @bg.image = @turn_bg_img
      "TURN-" + BattleManager.turn.to_s
    when :win
      @hold_cnt = FinHoldTime
      @bg.image = @sys_bg_img
      @bg.z = 80
      ""
    when :lose
      @hold_cnt = FinHoldTime
      @bg.image = @sys_bg_img
      @bg.z = 80
      ""
    end
    @text_sx = (960 / 2) - (Fonts.get_width(50, :gotika, @text) / 2)
    @name_draw_cnt = @text.length * 3
  end
  # 表示開始
  def display_start
    @text_sprite.image.clear
    @screen_end = false
    @active = true
    @text_sprite.alpha = 255
    @fade_mode = :in
    @text_sprite_length = 0
  end
  # フェード処理
  def fade
    case @fade_mode
    when :in
      @message_window.deactive
      @bg.alpha = @bg.alpha + (255.0 / FadeTime)
      if @bg.alpha >= 255
        @bg.alpha = 255
        @fade_mode = nil
      end
    when :out
      # lose表示の場合はbgを残す
      @text_sprite.alpha = @text_sprite.alpha - (255.0 / FadeTime)
      @bg.alpha = @bg.alpha - (255.0 / FadeTime) unless @system_sym == :lose
      if @text_sprite.alpha <= 0
        @text_sprite.alpha = 0
        @bg.alpha = 0 unless @system_sym == :lose
        @fade_mode = nil
        @active = false
        @screen_end = true
        @message_window.active
      end
    end
  end
  # タイトル順番描画
  def name_draw
    @text_sprite.image.clear
    text = ""
    (@text_sprite_length / 3).times{|n| text = text + @text[n]}
    @text_sprite.image.draw_text(@text_sx, 0, text)
    Audio.play_type if !bunch_ban_type?
    @text_sprite_length += 1
  end
  # 一括描画
  def bunch_draw
    @bg.alpha = 255
    @fade_mode = nil
    @text_sprite_length = @name_draw_cnt + 1
    @text_sprite.image.clear
    @text_sprite.image.draw_text(0, 0, @text, 960)
    @fade_mode = :out
    @hold_cnt = 0
  end
  # 更新
  def update
    @bg.draw
    @text_sprite.draw
    return unless @active
    bunch_draw if Key.push?(:ok) && @hold_cnt != 0 && !bunch_ban_type?
    fade
    name_draw if @text_sprite_length <= @name_draw_cnt && @fade_mode.nil?
    if @text_sprite_length >= @name_draw_cnt
      if @hold_cnt > 0
        @hold_cnt -= 1
      else
        if @system_sym == :win
          # win表示の場合はフェードアウト処理せず強制終了
          @fade_mode = nil
          @screen_end = true
        else
          @fade_mode = :out
        end
      end
    end
  end
  # 解放
  def dispose
    @bg.image.dispose
    @bg.dispose
    @bg.vanish
    @bg = nil
    @text_sprite.image.dispose
    @text_sprite.dispose
    @text_sprite.vanish
    @text_sprite = nil
    @system = nil
  end
  # アクティブ状態へのアクセス
  def active?
    return @active
  end
end
