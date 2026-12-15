#-----------------------------------------------------
# class Window_IllustView
# 回想部屋のCGを表示するウィンドウクラス
#-----------------------------------------------------

class Window_IllustView < Window_Command
  # 初期化
  def initialize(x, y)
    @zoom_level = 1.0
    super(x,y)
  end
  # 桁数の取得
  def col_max
    return 4
  end
  # カーソルを下に移動
  def cursor_down
    if row < row_max - 1
      select(@index + col_max)
    else
      select(@index - 4)
    end
  end
  # カーソルを上に移動
  def cursor_up
    if row + 1 > 1
      select(@index - col_max)
    else
      select(@index + 4)
    end
  end
  # カーソルを右に移動
  def cursor_right
    if column + 1 < col_max
      select(@index + 1)
    else
      select(@index - 3)
    end
  end
  # カーソルを左に移動
  def cursor_left
    if column + 1 > 1
      select(@index - 1)
    else
      select(@index + 3)
    end
  end
  # 更新
  def update
    super
    @scene.chg_pattern = index
  end
  # ヘルプウィンドウの更新
  def update_help
    case index
    when 0; @help_window.set_text("　Standby\nExpr. 1")
    when 1; @help_window.set_text("　Standby\nExpr. 2")
    when 2; @help_window.set_text("　Standby\nExpr. 3")
    when 3; @help_window.set_text("　Standby\nExpr. 4")
    when 4; @help_window.set_text("　Attack\nExpr. 1")
    when 5; @help_window.set_text("　Attack\nExpr. 2")
    when 6; @help_window.set_text("　Attack\nExpr. 3")
    when 7; @help_window.set_text("　Attack\nExpr. 4")
    end
  end
  # スプライトの取得
  def scene=(scene)
    @scene = scene
  end
  # 決定/キャンセル処理、コンソール表示／非表示を追加
  def process_handling
    if @zoom_level <= 1.0
      super
    end
    return call_handler(:console) if Key.push?(:ui)
  end
  # ズームレベルの取得
  def set_zoom_level=(level)
    @zoom_level = level
  end
  # 決定ハンドラの呼び出し（ダミー）
  def process_ok
  end
end
