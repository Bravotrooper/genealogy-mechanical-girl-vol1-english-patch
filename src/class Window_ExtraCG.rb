#-----------------------------------------------------
# class Window_ExtraCG
# 回想部屋のCGを表示するウィンドウクラス
#-----------------------------------------------------

class Window_ExtraCG < Window_Command
  # 初期化
  def initialize(x, y)
    super(x,y)
  end
  # カーソルを下に移動（ダミー）
  def cursor_down
  end
  # カーソルを上に移動（ダミー）
  def cursor_up
  end
  # カーソルを右に移動
  def cursor_right
    if @index + 1 < item_max
      select(@index + 1)
    else
      select(0)
    end
  end
  # カーソルを左に移動
  def cursor_left
    if @index > 0
      select(@index - 1)
    else
      select(item_max)
    end
  end
  # 更新
  def update
    super
    case index
    # 待機
    when 0
      @spriteset.expression = 0
    when 1
      @spriteset.expression = 1
    when 2
      @spriteset.expression = 2
    when 3
      @spriteset.expression = 3
    end
  end
  # ヘルプウィンドウの更新
  def update_help
    @help_window.set_text("Expr " + (index+1).to_s + "\nPattern--")
  end
  # スプライトの取得
  def spriteset=(spriteset)
    @spriteset = spriteset
  end
  # 決定/キャンセル処理、コンソール表示／非表示を追加
  def process_handling
    return process_cancel if Key.push?(:cancel)
    return call_handler(:console) if Key.push?(:ui)
    return call_handler(:fps) if Key.push?(:skip)
    return call_handler(:sperm) if Key.push?(:log)
  end
end
