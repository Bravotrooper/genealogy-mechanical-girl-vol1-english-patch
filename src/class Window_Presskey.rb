#-----------------------------------------------------
# class Window_Presskey
# タイトル画面のコマンドを作成するウィンドウクラス。
#-----------------------------------------------------

class Window_Presskey < Window_Command
  # 行の高さ
  def line_height
    return 18
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    draw_text(0, rect_y, "\\C[1]" + command_name(index), nil, :mplus)
  end
  # コマンド下線を作成
  def create_line
    return unless @sprite_line.nil?
    @sprite_line = Sprite_Base.new(@x + 5, @y + line_height + 16)
    @sprite_line.image = Image.new(350,5)
    @sprite_line.image.line(0, 0, 194, 0, C_BLACK)
    @sprite_line.image.line(200, 0, 350, 0, C_BLACK)
  end
  # 更新
  def update
    setup if action_setup?
    super
    @sprite_line.draw
  end
  # セットアップ処理
  def setup
    @ui_setup_cnt = 1 if @ui_setup_cnt.nil?
    @ui_setup_cnt += Const::UISetupSpeed
    if self.alpha + @ui_setup_cnt >= 255
      self.alpha = 255
      @action_setup = false
      active
    else
      self.alpha = self.alpha + @ui_setup_cnt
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
  # リフレッシュ
  def refresh
    super
    create_line
    @cursor.visible = false
  end
  # ウィンドウの状態更新(@cursorのvisible変更を止めるためのダミー)
  def update_stat
  end
  # 可視状態の変更
  def visible=(bool)
    super
    @sprite_line.visible = bool
  end
  # 透明度の取得
  def alpha
    return @font_sprite.alpha
  end
  # 透明度の変更
  def alpha=(val)
    @font_sprite.alpha = val
    @sprite_line.alpha = val
  end
  # 解放
  def dispose
    super
    @sprite_line.image.dispose
    @sprite_line.dispose
    @sprite_line.vanish
    @sprite_line = nil
  end
end
