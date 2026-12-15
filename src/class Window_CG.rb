#-----------------------------------------------------
# class Window_CG
# 回想部屋のCGを表示するウィンドウクラス
#-----------------------------------------------------

class Window_CG < Window_Command
  # 初期化
  def initialize(x, y)
    @pattern = 1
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
      select(@index - 8)
    end
  end
  # カーソルを上に移動
  def cursor_up
    if row + 1 > 1
      select(@index - col_max)
    else
      select(@index + 8)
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
    case index
    # 待機
    when 0
      @spriteset.attack = 0
      @spriteset.expression = 0
    when 1
      @spriteset.attack = 0
      @spriteset.expression = 1
    when 2
      @spriteset.attack = 0
      @spriteset.expression = 2
    when 3
      @spriteset.attack = 0
      @spriteset.expression = 3
    # 攻撃
    when 4
      @spriteset.attack = 1
      @spriteset.expression = 0
    when 5
      @spriteset.attack = 1
      @spriteset.expression = 1
    when 6
      @spriteset.attack = 1
      @spriteset.expression = 2
    when 7
      @spriteset.attack = 1
      @spriteset.expression = 3
    # 射精
    when 8
      @spriteset.attack = 2
      @spriteset.expression = 0
    when 9
      @spriteset.attack = 2
      @spriteset.expression = 1
    when 10
      @spriteset.attack = 2
      @spriteset.expression = 2
    when 11
      @spriteset.attack = 2
      @spriteset.expression = 3
    end
  end
  # パターンの変更
  def chg_pattern
    @pattern += 1
    @pattern = 1 if @pattern > 2
    @spriteset.position = @pattern - 1
  end
  # ヘルプウィンドウの更新
  def update_help
    case index
    when 0; @help_window.set_text("Standby 1" + "\nPattern-" + @pattern.to_s)
    when 1; @help_window.set_text("Standby 2" + "\nPattern-" + @pattern.to_s)
    when 2; @help_window.set_text("Standby 3" + "\nPattern-" + @pattern.to_s)
    when 3; @help_window.set_text("Standby 4" + "\nPattern-" + @pattern.to_s)
    when 4; @help_window.set_text("Attack 1" + "\nPattern-" + @pattern.to_s)
    when 5; @help_window.set_text("Attack 2" + "\nPattern-" + @pattern.to_s)
    when 6; @help_window.set_text("Attack 3" + "\nPattern-" + @pattern.to_s)
    when 7; @help_window.set_text("Attack 4" + "\nPattern-" + @pattern.to_s)
    when 8; @help_window.set_text("Ejac 1" + "\nPattern-" + @pattern.to_s)
    when 9; @help_window.set_text("Ejac 2" + "\nPattern-" + @pattern.to_s)
    when 10; @help_window.set_text("Ejac 3" + "\nPattern-" + @pattern.to_s)
    when 11; @help_window.set_text("Ejac 4" + "\nPattern-" + @pattern.to_s)
    end
  end
  # スプライトの取得
  def spriteset=(spriteset)
    @spriteset = spriteset
  end
  # 決定/キャンセル処理、コンソール表示／非表示を追加
  def process_handling
    super
    return call_handler(:console) if Key.push?(:ui)
    return call_handler(:fps) if Key.push?(:skip)
    return call_handler(:sperm) if Key.push?(:log)
  end
end
