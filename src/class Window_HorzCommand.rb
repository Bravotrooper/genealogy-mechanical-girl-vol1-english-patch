#-----------------------------------------------------
# class Window_HorzCommand
# Window_Commandを継承して横に表示する
#-----------------------------------------------------

class Window_HorzCommand < Window_Command
  # 初期化
  def initialize(x, y)
    clear_command_list
    make_command_list
    super(x, y)
    refresh
  end
  # 桁数の取得
  def col_max
    return @list.size
  end
  # １項目あたりの幅を取得
  def item_width
    130
  end
  # ウィンドウ幅の取得
  def window_width
    return item_width if item_max <= 0
    item_max * item_width + (item_max + 1) * padding_x + spacing_x
  end
  # ウィンドウ高さの取得
  def window_height
    item_height + spacing_y + padding_y
  end
  # コマンドリストの要素数に合わせて幅を調整しリフレッシュ
  def refresh_with_commandsize
    @width = window_width
    refresh
  end
end
