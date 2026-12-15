#-----------------------------------------------------
# class Window_MenuGraphic
# メニュー画面の戦闘グラフィック設定を表示するウィンドウクラス。
#-----------------------------------------------------

class Window_MenuGraphic < Window_Selectable
  # 行の高さ
  def line_height
    return 24
  end
  # 項目数の最大値の取得
  def item_max
    return 4
  end
  # 長押し許可
  def down_require
    return {up: true, down: true, right: false, left: false}
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    rect_y -= 2
    case index
    when 0    # メガネ
      text = index == @index ? "\\C[3]Glasses\\C[0]　-　" : "Glasses　-　"
      text = case $system.enemy_glasses
      when 0 ; text + "On　　\\C[9]Off"
      when 1 ; text + "\\C[9]On　　\\C[0]Off"
      end
    when 1    # ニーソ
      text = index == @index ? "\\C[3]Thigh-highs\\C[0]　-　" : "Thigh-highs　-　"
      text = case $system.enemy_socks
      when 0 ; text + "On　　\\C[9]Off"
      when 1 ; text + "\\C[9]On　　\\C[0]Off"
      end
    when 2    # 服着脱
      text = index == @index ? "\\C[3]Clothing\\C[0]　-　" : "Clothing　-　"
      text = case $system.enemy_wear
      when 0 ; text + "Dressed　　\\C[9]Undressed　　Auto"
      when 1 ; text + "\\C[9]Dressed　　\\C[0]Undressed　　\\C[9]Auto"
      when 2 ; text + "\\C[9]Dressed　　Undressed　　\\C[0]Auto"
      end
    when 3    # パンツ
      text = index == @index ? "\\C[3]Panties\\C[0]　-　" : "Panties　-　"
      text = case $system.enemy_pants
      when 0 ; text + "Dressed　　\\C[9]Undressed　　Auto"
      when 1 ; text + "\\C[9]Dressed　　\\C[0]Undressed　　\\C[9]Auto"
      when 2 ; text + "\\C[9]Dressed　　Undressed　　\\C[0]Auto"
      end
    end
    draw_text(rect_x, rect_y, text, nil, :mplus)
  end
  # 決定ハンドラの呼び出し
  def process_ok
    case index
    when 0
      $system.enemy_glasses += 1
      $system.enemy_glasses = 0 if $system.enemy_glasses > 1
    when 1
      $system.enemy_socks += 1
      $system.enemy_socks = 0 if $system.enemy_socks > 1
    when 2
      $system.enemy_wear += 1
      $system.enemy_wear = 0 if $system.enemy_wear > 2
    when 3
      $system.enemy_pants += 1
      $system.enemy_pants = 0 if $system.enemy_pants > 2
    end
    # 逐次保存
    DataManager.save_system
    super
    Audio.play_ok
    refresh
  end
  # カーソルを下に移動
  def cursor_down
    if row < row_max - 1
      select(@index + col_max)
    else
      select(0)
    end
    refresh
  end
  # カーソルを上に移動
  def cursor_up
    if row + 1 > 1
      select(@index - col_max)
    else
      select(item_max)
    end
    refresh
  end
  # カーソルを右に移動
  # ⇒選択状態を右に移動
  def cursor_right
    case index
    when 0
      $system.enemy_glasses += 1
      $system.enemy_glasses = 1 if $system.enemy_glasses > 1
    when 1
      $system.enemy_socks += 1
      $system.enemy_socks = 1 if $system.enemy_socks > 1
    when 2
      $system.enemy_wear += 1
      $system.enemy_wear = 2 if $system.enemy_wear > 2
    when 3
      $system.enemy_pants += 1
      $system.enemy_pants = 2 if $system.enemy_pants > 2
    end
    # 逐次保存
    DataManager.save_system
    super
    Audio.play_ok
    refresh
  end
  # カーソルを左に移動
  # ⇒選択状態を左に移動
  def cursor_left
    case index
    when 0
      $system.enemy_glasses -= 1
      $system.enemy_glasses = 0 if $system.enemy_glasses < 0
    when 1
      $system.enemy_socks -= 1
      $system.enemy_socks = 0 if $system.enemy_socks < 0
    when 2
      $system.enemy_wear -= 1
      $system.enemy_wear = 0 if $system.enemy_wear < 0
    when 3
      $system.enemy_pants -= 1
      $system.enemy_pants = 0 if $system.enemy_pants < 0
    end
    # 逐次保存
    DataManager.save_system
    super
    Audio.play_ok
    refresh
  end
  # ヘルプウィンドウの更新
  def update_help
    case index
    when 0; @help_window.set_text("Sets whether glasses are shown or hidden.\nPress Confirm or an arrow key to change.")
    when 1; @help_window.set_text("Sets whether thigh-highs are shown or hidden.\nPress Confirm or an arrow key to change.")
    when 2; @help_window.set_text("Locks clothing in a dressed or undressed state.\nIf set to Auto, the state changes during battle.\nPress Confirm or an arrow key to change.")
    when 3; @help_window.set_text("Locks panties in a dressed or undressed state.\nIf set to Auto, the state changes during battle.\nPress Confirm or an arrow key to change.")
    end
  end
end
