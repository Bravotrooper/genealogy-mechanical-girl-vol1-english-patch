#-----------------------------------------------------
# class Window_MenuCommand
# メニュー画面のコマンドを作成するウィンドウクラス。
#-----------------------------------------------------

class Window_MenuCommand < Window_Command
  # 初期化
  def initialize(x, y, width)
    super(x, y, width)
    create_spriteset
    sub_name_sprite
  end
  # 素材のフォルダパス
  def material_path
    return $game_directory + '/data/img/menu/'
  end
  # スプライトセットの生成
  def create_spriteset
    @spriteset = {}
    @spriteset[:save] = Sprite_Base.new(@x, 0)
    @spriteset[:save].image = Image.load(material_path + 'SAVE.png')
    @spriteset[:save].image = @spriteset[:save].image.change_hls(0, -60, 0) if $shortcut_key == 3
    @spriteset[:option] = Sprite_Base.new(@x, 0)
    @spriteset[:option].image = Image.load(material_path + 'OPTION.png')
    @spriteset[:phase] = Sprite_Base.new(@x, 0)
    @spriteset[:phase].image = Image.load(material_path + 'PHASE.png')
    @spriteset[:phase].image = @spriteset[:phase].image.change_hls(0, -60, 0) if $shortcut_key == 3
    @spriteset[:tuto] = Sprite_Base.new(@x, 0)
    @spriteset[:tuto].image = Image.load(material_path + 'TUTORIAL.png')
    @spriteset[:tuto].image = @spriteset[:tuto].image.change_hls(0, -60, 0) if $shortcut_key == 3
    @spriteset[:exit] = Sprite_Base.new(@x, 0)
    @spriteset[:exit].image = Image.load(material_path + 'EXIT.png')
    @spriteset[:exit].image = @spriteset[:exit].image.change_hls(0, -60, 0) if $shortcut_key == 3
  end
  # コマンドのルビのスプライトを設定
  def sub_name_sprite
    @bg_sprites = [] if @bg_sprites.nil?
    5.times{|i|
      @bg_sprites[i] = Sprite_Base.new(0, 0)
      @bg_sprites[i].image = Image_Message.new(@width, 20, :gotika)
      @bg_sprites[i].image.default_size = ruby_size
    }
  end
  # コマンド下線を作成
  def create_line
    return unless @sprite_line.nil?
    @sprite_line = Sprite_Base.new(0, @width)
    @sprite_line.image = Image.new(@x + @width,5)
    @sprite_line.image.line(0, 0, @x + @width, 0, C_WHITE)
  end
  # 行の高さ
  def line_height
    return 60
  end
  # ルビのサイズ
  def ruby_size
    return 13
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    return unless item_max == 5
    @spriteset[@list[index][:key]].y = @y + rect_y * Const::Scale
    @bg_sprites[index].x = @x + rect_x + @spriteset[@list[index][:key]].scale_w - (Fonts.get_width(ruby_size, :gotika, command_name(index)) * Const::Scale) - 3
    @bg_sprites[index].y = @y + (rect_y * Const::Scale) + @spriteset[@list[index][:key]].scale_h + 4
    @bg_sprites[index].image.draw_text(0, 0, command_name(index), nil, :gotika)
  end
  # ウィンドウの状態更新(@cursorのvisible変更を止めるためのダミー)
  def update_stat
  end
  # リフレッシュ
  def refresh
    super
    create_line
    @cursor.visible = false
  end
  # 更新
  def update
    if active?
      super
    end
    update_forcas if @forcus_start
    @spriteset.each{|k, sprite| sprite.draw}
    @bg_sprites.each{|sprite| sprite.draw}
    @sprite_line.draw
  end
  # カーソルの更新
  def update_cursor
    return if @sprite_line.y == @bg_sprites[index].y - 2
    @sprite_line.x = -@width*Const::Scale
    @bg_sprites.each{|sprite| sprite.alpha = 0}
    @forcus_cnt = 1
    @forcus_start = true
  end
  # フォーカスの更新
  def update_forcas
    @forcus_cnt += Const::UISetupSpeed * 2
    @sprite_line.y = @bg_sprites[index].y - 2
    if @sprite_line.x + @forcus_cnt >= @x + @spriteset[@list[index][:key]].scale_w - ((@x + @width) * Const::Scale)
      @sprite_line.x = @x + @spriteset[@list[index][:key]].scale_w - ((@x + @width) * Const::Scale)
      @bg_sprites[index].alpha = 255
      @forcus_start = false
    else
      @sprite_line.x = @sprite_line.x + @forcus_cnt
      @bg_sprites[index].alpha = @bg_sprites[index].alpha + @forcus_cnt
    end
  end
  # ヘルプテキスト更新
  def update_help
    case index
    when 0; @help_window.set_item("Saves your current progress.")
    when 1; @help_window.set_item("Adjust clothing status, difficulty,\nand other settings.")
    when 2; @help_window.set_item("Check your current scenario progress.")
    when 3; @help_window.set_item("View explanatory images for each battle system.")
    when 4; @help_window.set_item("Quit the game.")
    end
  end
  # 可視状態の変更
  def visible=(bool)
    super
    @spriteset.each{|k, spr| spr.visible = bool }
    @sprite_line.visible = bool
    @bg_sprites.each{|spr| spr.visible = bool }
  end
end
