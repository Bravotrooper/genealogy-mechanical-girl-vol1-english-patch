#-----------------------------------------------------
# class Window_Title
# タイトル画面のコマンドを作成するウィンドウクラス。
#-----------------------------------------------------

class Window_Title < Window_Command
  # 行の高さ
  def line_height
    return 18
  end
  # ルビのサイズ
  def ruby_size
    return 10
  end
  # １項目あたりの高さを取得
  def item_height
    return 32
  end
  # 縦に項目が並ぶときの空白の幅
  def padding_y
    return 10
  end
  # 項目の描画（文字描画無し、内容を格納）
  def draw_item(index,rect_x, rect_y)
    @sub_name_set << [
      command_name(index).split('.'),
      rect_y * Const::Scale + @y
    ]
  end
  # リフレッシュ
  def refresh
    @sub_name_set = []
    super
    name_sprite
    sub_name_sprite
    create_line
    @cursor.visible = false
  end
  # コマンドのスプライトを設定
  def name_sprite
    @name_sprites = [] if @name_sprites.nil?
    @sub_name_set.each_with_index{|name, i|
      next if @name_sprites[i].instance_of?(Sprite_Base)
      @name_sprites[i] = Sprite_Base.new(Const::AppWidth, name[1])
      @name_sprites[i].image = Image_Message.new(@width, line_height, :mplus)
      @name_sprites[i].image.default_size = line_height
      @name_sprites[i].image.draw_text(0, 0, "\\C[1]" + name[0][0])
    }
  end
  # コマンドのルビのスプライトを設定
  def sub_name_sprite
    @bg_sprites = [] if @bg_sprites.nil?
    @sub_name_set.each_with_index{|name, i|
      next if @bg_sprites[i].instance_of?(Sprite_Base)
      @bg_sprites[i] = Sprite_Base.new(@x, name[1] + item_height)
      @bg_sprites[i].image = Image_Message.new(@width, 20, :mplus)
      @bg_sprites[i].image.default_size = ruby_size
      @bg_sprites[i].image.draw_text(2, 1, "\\C[1]" + name[0][1])
      @bg_sprites[i].alpha = 0 unless i == 0
    }
  end
  # コマンド下線を作成
  def create_line
    return unless @sprite_line.nil?
    @sprite_line = Sprite_Base.new(Const::AppWidth, @y + item_height)
    @sprite_line.image = Image.new(@width,5)
    @sprite_line.image.line(0, 0, @width, 0, C_BLACK)
  end
  # 更新
  def update
    if active?
      setup if action_setup?
      update_forcas if @forcus_start
      super
      @name_sprites.each{|spr| spr.draw}
      @bg_sprites.each{|spr| spr.draw}
      @sprite_line.draw
    end
  end
  # セットアップ処理
  def setup
    @ui_setup_cnt = 1 if @ui_setup_cnt.nil?
    @phase = 0 if @phase.nil?
    @ui_setup_cnt += Const::UISetupSpeed
    if @name_sprites[@phase].x - @ui_setup_cnt <= @x
      @name_sprites[@phase].x = @x
      if @phase < item_max - 1
        @ui_setup_cnt = 1
        @phase += 1
      else
        @action_setup = false
      end
    else
      @name_sprites[@phase].x = @name_sprites[@phase].x - @ui_setup_cnt
    end
  end
  # セットアップ処理開始
  def setup_start
    @action_setup = true
  end
  # セットアップ中か？
  def action_setup?
    return @action_setup
  end
  # ウィンドウの状態更新(@cursorのvisible変更を止めるためのダミー)
  def update_stat
  end
  # カーソルの更新
  def update_cursor
    @sprite_line.x = Const::AppWidth
    @bg_sprites.each{|sprite| sprite.alpha = 0}
    @forcus_cnt = 1
    @forcus_start = true
  end
  # フォーカスの更新
  def update_forcas
    @forcus_cnt += Const::UISetupSpeed * 2
    @sprite_line.y = @sub_name_set[index][1] + item_height + 1
    if @sprite_line.x - @forcus_cnt <= @x
      @sprite_line.x = @x
      @bg_sprites[index].alpha = 255
      @forcus_cnt = 1
      @forcus_start = false
    else
      @sprite_line.x = @sprite_line.x - @forcus_cnt
      @bg_sprites[index].alpha = @bg_sprites[index].alpha + @forcus_cnt
    end
  end
  # 解放
  def dispose
    @name_sprites.each{|spr|
      spr.image.dispose
      spr.dispose
      spr.vanish
    }
    @bg_sprites.each{|spr|
      spr.image.dispose
      spr.dispose
      spr.vanish
    }
    @font_sprite.image.dispose
    @font_sprite.vanish
    @sprite_line.image.dispose
    @sprite_line.dispose
    @sprite_line.vanish
    @sub_name_set = nil
    @name_sprites = nil
    @bg_sprites = nil
    @font_sprite = nil
    @sprite_line = nil
    @cursor.dispose
    @cursor = nil
    @handler = nil
  end
end
