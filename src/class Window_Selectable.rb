#-----------------------------------------------------
# class Window_Selectable
# カーソルの移動・スクロールの機能を持ち、
# ハンドラよりメソッドを呼び出すウィンドウクラス。
#-----------------------------------------------------

class Window_Selectable < Window_Origin
  REVISE_VAL = 2 # ox,oyの初期補正値
  # 公開インスタンス変数
  attr_reader :index  # カーソルインデックス
  # 初期化
  def initialize(x, y, width, height, none_updown = false)
    super(x, y, width, height)
    load_up_down_img unless none_updown
    @index = 0
    @handler = {}
    @cursor = Cursor.new(cursor_rect)
    @ox = REVISE_VAL
    @oy = REVISE_VAL
    @down_count = 0
    @down_require = down_require
  end
  # ページスクロールの上下マーク
  def load_up_down_img
    @up_image = Sprite_Pis.new("data/img/menu/menu_up.pis", 821,166)
    @up_image.alpha = 77
    @down_image = Sprite_Pis.new("data/img/menu/menu_down.pis", 821,537)
    @down_image.alpha = 77
    @display_up_down = false
  end
  # カーソルの矩形を取得
  def cursor_rect
    return Rect.new(0, 0, item_width + cursor_padding, item_height + cursor_padding)
  end
  # 横に項目が並ぶときの空白の幅
  def padding_x
    return 2
  end
  # 縦に項目が並ぶときの空白の幅
  def padding_y
    return 7
  end
  # ページスクロールの上下マークの位置設定
  def up_down_img_xy(up_x, up_y, down_x, down_y)
    @up_image.x = up_x unless up_x.nil?
    @up_image.y = up_y unless up_y.nil?
    @down_image.x = down_x unless down_x.nil?
    @down_image.y = down_y unless down_y.nil?
  end
  # 桁数の取得
  def col_max
    return 1
  end
  # 項目数の最大値の取得
  def item_max
    return 0
  end
  # １項目あたりの幅を取得
  def item_width
    (@font_sprite.image.width - spacing_x - padding_x * col_max) / col_max
  end
  # １項目あたりの高さを取得
  def item_height
    line_height
  end
  # ウィンドウ全体の行数の取得
  def row_max
    [(item_max + col_max - 1) / col_max, 1].max
  end
  # 表示可能行数の取得
  def page_row_max
    (@height - spacing_y) / (item_height + padding_y)
  end
  # 最終ページのoy
  def lastpage_oy
    return (row_max - page_row_max - 1) * item_height + (row_max - page_row_max) * spacing_y
  end
  # 長押し許可
  def down_require
    return {up: true, down: true, right: true, left: true}
  end
  # 更新
  def update
    super
    if active?
      process_cursor_move
      process_handling
      @cursor.update
      if @display_up_down
        if @oy > REVISE_VAL
          @up_image.update
          @up_image.draw
        end
        if @oy < lastpage_oy
          @down_image.update
          @down_image.draw
        end
      end
    end
  end
  # リフレッシュ
  def refresh
    super
    clear_text
    draw_all_items
  end
  def display_up_down=(bool)
    @display_up_down = bool
  end
  # カーソルの更新
  def update_cursor
    if @index.nil? || @index < 0
      @index = 0
    end
    ensure_cursor_visible
    @cursor.x = cursor_x + (@ox * Const::Scale)
    @cursor.y = cursor_y - (@oy * Const::Scale)
    @cursor.z = @z
  end
  # ヘルプウィンドウの設定
  def help_window=(help_window)
    @help_window = help_window
    call_update_help
  end
  # ヘルプウィンドウ更新メソッドの呼び出し
  def call_update_help
    update_help if @active && @help_window
  end
  # ヘルプウィンドウの更新
  def update_help
    @help_window.clear
  end
  # 全ての項目を描画（処理高速化のためウィンドウに収まらない項目は処理しない措置）
  def draw_all_items
    item_max.times{|i|
      rect = item_rect_for_text(i)
      draw_item(i, rect.x, rect.y) if -REVISE_VAL <= (rect.y - @oy) && (rect.y - @oy) <= @height
    }
  end
  # indexにより項目を描画
  def draw_item(index, rect_x, rect_y)
    # 例：
    # rect = item_rect_for_text(index)
    # draw_text(rect.x, rect.y, sprintf("No.%d", index))
  end
  # 描画するアイテムテキストの矩形を取得
  def item_rect_for_text(index)
    rect = Rect.new
    column = index % col_max
    row = index / col_max
    rect.x = spacing_x + column * item_width + column * padding_x
    rect.y = spacing_y + row * item_height + row * padding_y
    return rect
  end
  # カーソルのx座標を取得
  def cursor_x
    rect = item_rect_for_text(@index)
    return rect.x * Const::Scale + @font_sprite.x - cursor_padding
  end
  # カーソルのy座標を取得
  def cursor_y
    rect = item_rect_for_text(@index)
    return (rect.y * Const::Scale) + @font_sprite.y
  end
  # カーソルの隙間
  def cursor_padding
    return 7
  end
  # 現在の列を取得
  def column
    @index % col_max
  end
  # 現在の行を取得
  def row
    @index / col_max
  end
  # 先頭の行の取得
  def top_row
    @oy / (item_height + padding_y)
  end
  # 先頭の行の設定
  def top_row=(row)
    row = 0 if row < 0
    row = row_max - 1 if row > row_max - 1
    self.oy = item_rect_for_text(row).y
  end
  # 末尾の行の取得
  def bottom_row
    top_row + page_row_max
  end
  # 末尾の行の設定
  def bottom_row=(row)
    self.top_row = row - (page_row_max)
  end
  # アクティブ状態の変更
  def active
    super
    update_cursor
    call_update_help
  end
  # カーソル位置の設定
  def index=(index)
    @index = index
    update_cursor
    call_update_help
  end
  # 直接選択
  def select(index)
    self.index = [[0, index].max, item_max - 1].min if index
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
    # 押されてindexが変わっていた場合長押し抑制
    @down_count = -20 if @index != last_index
    # 長押し
    cursor_down  if Key.down?(:down) && @down_count == 0 && @down_require[:down]
    cursor_up    if Key.down?(:up) && @down_count == 0 && @down_require[:up]
    cursor_right if Key.down?(:right) && @down_count == 0 && @down_require[:right]
    cursor_left  if Key.down?(:left) && @down_count == 0 && @down_require[:left]
    cursor_pageup if Key.down?(:page_up) && @down_count == 0
    cursor_pagedown if Key.down?(:page_down) && @down_count == 0
    Audio.play_cursor if @index != last_index
    @down_count += 1
    $system.cursor_speed = 2 if $system.cursor_speed.nil?
    @down_count = 0 if @down_count > 10 / $system.cursor_speed
  end
  # カーソルを下に移動
  def cursor_down
    select(@index + col_max) if row < row_max - 1
  end
  # カーソルを上に移動
  def cursor_up
    select(@index - col_max) if row + 1 > 1
  end
  # カーソルを右に移動
  def cursor_right
    select(@index + 1) if column + 1 < col_max
  end
  # カーソルを左に移動
  def cursor_left
    select(@index -1) if column + 1 > 1
  end
  # カーソルを1ページ前に移動
  def cursor_pageup
    select(@index - page_row_max * col_max)
  end
  # カーソルを1ページ後ろに移動
  def cursor_pagedown
    select(@index + page_row_max * col_max)
  end
  # カーソル位置が画面内になるようにスクロール
  def ensure_cursor_visible
    self.top_row = row if row < top_row
    self.bottom_row = row if row > bottom_row
  end
  # 決定/キャンセル処理
  def process_handling
    return process_ok     if Key.push?(:ok)
    return process_cancel if Key.push?(:cancel)
  end
  # 決定処理
  def process_ok
    Audio.play_ok
    call_handler(:ok)
  end
  # キャンセル処理
  def process_cancel
    Audio.play_cancel
    call_handler(:cancel)
  end
  # 動作に対応するハンドラの設定
  def set_handler(symbol, method)
    @handler[symbol] = method
  end
  # ハンドラの存在確認
  def handle?(symbol)
    @handler.include?(symbol)
  end
  # ハンドラの呼び出し
  def call_handler(symbol)
    @handler[symbol].call if handle?(symbol)
  end
  # ウィンドウの状態更新
  def update_stat
    super
    @cursor.visible = @visible
  end
  # 解放
  def dispose
    super
    @cursor.dispose
    @cursor = nil
    @help_window = nil
    @handler = nil
  end
end
