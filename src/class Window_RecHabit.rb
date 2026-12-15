#-----------------------------------------------------
# class Window_RecHabit
# 一般的なコマンド選択を行うウィンドウ。
# 縦表示。
#-----------------------------------------------------

class Window_RecHabit < Window_Command
  IconMargin = 439*Const::Scale
  IconSpacing = 4*Const::Scale
  # 初期化
  def initialize(x, y, width)
    @habit_level = 0
    super(x, y, width)
    create_habit_level
  end
  # ウィンドウの背景用Imageの生成
  def create_background
    @bgsprite = Sprite.new(0, 180*Const::Scale, Image.new(Const::AppWidth, 180*Const::Scale, [242, 0, 0, 0]))
  end
  # 状態異常アイコンのロード
  def load_state_icons
    @icons = []
    Data_State.number.times{|i|
      @icons[i] = Image.load($game_directory + "/data/img/state/" + i.to_s + ".png")
    }
  end
  # 敗けグセ数設定ウィンドウの作成
  def create_habit_level
    @icon = Image.load($game_directory + "/data/img/state/0.png")
    @icon_sprites = []
    3.times{|n|
      @icon_sprites[n] = Sprite_Base.new((IconSpacing + @icon.width*Const::Scale) * n + IconMargin, 279*Const::Scale)
      @icon_sprites[n].image = @icon
      @icon_sprites[n].alpha = 63
      @icon_sprites[n].z = 3
    }
    @level_sprite = Sprite.new(413*Const::Scale,248*Const::Scale,Image_Message.new(260, 120))
    @level_sprite.z = 3
    @level_sprite.image.default_size = 18
    @level_sprite.image.draw_text(0, 0, "Set Losing Habit: Left/Right", nil, :mplus)
    @level_sprite.image.draw_text(8, 42, "◀　　　　　　　▶", nil, :mplus)
    @level_sprite.image.draw_text(8, 84, "Line Pattern: 1", nil, :mplus)
  end
  # セリフ分岐敗けグセ数の取得
  def brunch_level(val)
    @brunch_level = val
  end
  # 敗けグセ数の変更(値が与えられなかったら加算)
  def chg_habit(num = nil)
    $player.remove_all_state
    @icon_sprites.each{|spr| spr.alpha = 63}
    if num.nil?
      @habit_level += 1
      @habit_level = 0 if @habit_level > 3
    else
      @habit_level = num
    end
    @habit_level.times{|n|
      @icon_sprites[n].alpha = 255
      $player.add_state(0)
    }
    @level_sprite.image.clear
    @level_sprite.image.draw_text(0, 0, "Set Losing Habit: Left/Right", nil, :mplus)
    @level_sprite.image.draw_text(8, 42, "◀　　　　　　　▶", nil, :mplus)
    if @habit_level < @brunch_level
      @level_sprite.image.draw_text(8, 84, "Line Pattern: 1", nil, :mplus)
    else
      @level_sprite.image.draw_text(8, 84, "Line Pattern: 2", nil, :mplus)
    end
  end
  # 行の高さ
  def line_height
    return 19
  end
  # 縦に項目が並ぶときの空白の幅
  def padding_y
    return 26
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    text = index == @index ? "\\C[3]" + command_name(index) : command_name(index)
    draw_text(rect_x-7, rect_y-2, text, @width, :mplus)
  end
  # 選択を取得
  def id
    return index
  end
  # 選択中の画像を取得
  def item
    return @list[index][:key]
  end
  # モードを取得
  def get_mode
    return command_name(index)
  end
  # カーソル移動処理
  def process_cursor_move
    last_index = @index
    # 単押し
    cursor_down  if Key.push?(:down)
    cursor_up    if Key.push?(:up)
    cursor_right if Key.push?(:right)
    cursor_left  if Key.push?(:left)
    cursor_pageup if Key.push?(:page_up)
    cursor_pagedown if Key.push?(:page_down)
    Audio.play_cursor if @index != last_index
  end
  # カーソルを右に移動
  def cursor_right
    num = @habit_level + 1
    num = 3 if num > 3
    chg_habit(num)
  end
  # カーソルを左に移動
  def cursor_left
    num = @habit_level - 1
    num = 0 if num < 0
    chg_habit(num)
  end
  # 更新
  def update
    super
    if active?
      @icon_sprites.each{|spr| spr.draw }
      @level_sprite.draw
      self.z = 2
    end
  end
  # 解放
  def dispose
    super
    @icon_sprites.each{|spr|
      spr.dispose
      spr.vanish
    }
    @level_sprite.image.dispose
    @level_sprite.vanish
    @icon_sprites = nil
    @level_sprite = nil
  end
end
