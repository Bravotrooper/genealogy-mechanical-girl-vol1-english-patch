#-----------------------------------------------------
# class Window_Command
# 一般的なコマンド選択を行うウィンドウ。
# 縦表示。
#-----------------------------------------------------

class Window_Command < Window_Selectable
  # 初期化
  def initialize(x, y, width = window_width, none_updown = false)
    clear_command_list
    make_command_list
    super(x, y, width, window_height, none_updown)
    refresh
  end
  # ウィンドウ幅の取得
  def window_width
    return 160
  end
  # ウィンドウ高さの取得
  def window_height
    visible_line_number * item_height + (visible_line_number + 1) * padding_y + spacing_y
  end
  # コマンドリストの要素数に合わせて高さを調整しリフレッシュ
  def refresh_with_commandsize
    @height = window_height
    refresh
  end
  # 桁数の取得
  def col_max
    return 1
  end
  # 表示行数の取得
  def visible_line_number
    item_max
  end
  # 項目数の取得
  def item_max
    @list.size
  end
  # コマンドリストの初期化
  def clear_command_list
    @list = []
  end
  # コマンドリストの作成
  # 本クラスを継承してコマンドを登録したいときに使用(するのか？)
  def make_command_list
  end
  #  コマンドの追加
  #     name    : コマンド名
  #     symbol  : 対応するシンボル
  #     method  : メソッド
  #     enabled : 有効状態フラグ
  def add_command(name, key, method = nil, enabled = true)
    return if @list.any?{|item| item[:key] == key.to_sym}
    @list.push({:name => name, :key => key, :enabled => enabled})
    self.set_handler(key, method) unless method.nil?
    refresh_with_commandsize
  end
  # コマンドの除去
  def rm_command(key)
    @list.reject!{|item| item[:key] == key}
    @handler.delete(key)
    refresh_with_commandsize
  end
  # indexからコマンドデータを取得
  def command
    @index >= 0 ? @list[@index] : nil
  end
  # indexからコマンド名を取得
  def command_name(index)
    @list[index][:name]
  end
  # indexからコマンドの有効状態を取得
  def command_enabled?(index)
    @list[index][:enabled]
  end
  # 指定されたキーのコマンドにカーソルを移動
  def select_symbol(key)
    @list.each_index {|i| select(i) if @list[i][:key] == key }
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    if command_enabled?(index)
      draw_text(rect_x, rect_y, command_name(index))
    else
      draw_text(rect_x, rect_y, command_name(index), :color => [100, 100, 100])
    end
  end
  # 決定処理の有効状態を取得
  def ok_enabled?
    return true
  end
  # 決定ハンドラの呼び出し
  def process_ok
    if handle?(command[:key])
      Audio.play_ok
      call_handler(command[:key])
    elsif handle?(:ok)
      super
    else
      Audio.play_buzzer
      activate
    end
  end
end
