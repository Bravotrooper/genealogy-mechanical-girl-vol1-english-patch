#-----------------------------------------------------
# class Window_Option
# メニュー画面のオプションカテゴリを表示するウィンドウクラス。
#-----------------------------------------------------

class Window_Option < Window_HorzCommand
  # １項目あたりの幅を取得
  def item_width
    150
  end
  # 行の高さ
  def line_height
    return 20
  end
  # 横に項目が並ぶときの空白の幅
  def padding_x
    return 0
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    @rect_x_set << @x + 71 + (rect_x * Const::Scale)
    draw_text(rect_x, rect_y - 6, command_name(index), item_width, :mplus)
  end
  # ウィンドウの状態更新(@cursorのvisible変更を止めるためのダミー)
  def update_stat
  end
  # リフレッシュ
  def refresh
    @rect_x_set = []
    super
    create_line
    @cursor.visible = false
  end
  # コマンド下線を作成
  def create_line
    return unless @sprite_line.nil?
    @sprite_line = Sprite_Base.new(0, @y + (line_height + 10) * Const::Scale)
    @sprite_line.image = Image.new(51,5)
    @sprite_line.image.line(0, 0, 51, 0, C_WHITE)
  end
  # 更新
  def update
      update_forcas if @forcus_start
      super
    @sprite_line.draw if @dp_line
  end
  # ラインの表示設定
  def dp_line=(bool)
    @dp_line = bool
  end
  # カーソルの更新
  def update_cursor
    @forcus_cnt = 1
    @forcus_start = true
  end
  # フォーカスの更新
  def update_forcas
    @forcus_cnt += Const::UISetupSpeed * 2
    if @sprite_line.x < @rect_x_set[index]
      # line xが移動先xより左のとき
      if @sprite_line.x + @forcus_cnt >= @rect_x_set[index]
        @sprite_line.x = @rect_x_set[index]
        @forcus_start = false
      else
        @sprite_line.x = @sprite_line.x + @forcus_cnt
      end
    else
      # line xが移動先xより右のとき
      if @sprite_line.x - @forcus_cnt <= @rect_x_set[index]
        @sprite_line.x = @rect_x_set[index]
        @forcus_start = false
      else
        @sprite_line.x = @sprite_line.x - @forcus_cnt
      end
    end
  end
  # ヘルプテキスト更新
  def update_help
    case index
    when 0; @help_window.set_item("Specify and change a character's clothing,\nsuch as glasses and thigh-highs.")
    when 1; @help_window.set_item("Change game settings,\nsuch as volume and animations.")
    when 2; @help_window.set_item("Change the control key assignments.")
    when 3; @help_window.set_item("Change the battle difficulty.")
    end
  end
end
