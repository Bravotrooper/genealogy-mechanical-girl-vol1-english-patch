#-----------------------------------------------------
# class Window_MenuConfig
# メニュー画面のコンフィグを表示するウィンドウクラス。
#-----------------------------------------------------

class Window_MenuConfig < Window_Selectable
  # 行の高さ
  def line_height
    return 24
  end
  # 項目数の最大値の取得
  def item_max
    return 8
  end
  # 長押し許可
  def down_require
    return {up: true, down: true, right: false, left: false}
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    rect_y -= 2
    case index
    when 0    # ＢＧＭ音量
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]BGM\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "BGM", nil, :mplus)
      end
      if $system.bgm_volume == 0
        text = "Mute"
      elsif $system.bgm_volume == 100
        text = "■■■■■■■■■■　MAX"
      else
        text = ""
        10.times{|i| text = $system.bgm_volume / 10 == i ? text + "\\C[9]■" : text + "■" }
        per = "\\C[0]　" + $system.bgm_volume.to_s + "%"
        text = text + per
      end
    when 1    # ＳＥ音量
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]SE\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "SE", nil, :mplus)
      end
      if $system.se_volume == 0
        text = "Mute"
      elsif $system.se_volume == 100
        text = "■■■■■■■■■■　MAX"
      else
        text = ""
        10.times{|i| text = $system.se_volume / 10 == i ? text + "\\C[9]■" : text + "■" }
        per = "\\C[0]　" + $system.se_volume.to_s + "%"
        text = text + per
      end
    when 2    # 敗北シーン
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Defeat Scene\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "Defeat Scene", nil, :mplus)
      end
      text = case $system.lose_scene
      when 1 ; "On　　\\C[9]Off　　Ask Each Time"
      when 2 ; "\\C[9]On　　\\C[0]Off　　\\C[9]Ask Each Time"
      when 3 ; "\\C[9]On　　Off　　\\C[0]Ask Each Time"
      end
    when 3    # メッセージ速度
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Message Speed\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "Message Speed", nil, :mplus)
      end
      text = case $system.message_speed
      when 1 ; "Slow　\\C[9]Medium　Fast　Instant"
      when 2 ; "\\C[9]Slow　\\C[0]Medium　\\C[9]Fast　Instant"
      when 3 ; "\\C[9]Slow　Medium　\\C[0]Fast　\\C[9]Instant"
      when 4 ; "\\C[9]Slow　Medium　Fast　\\C[0]Instant"
      end
    when 4    # メッセージ送り待ち速度
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Message Wait\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "Message Wait", nil, :mplus)
      end
      text = case $system.message_wait_speed
      when 1 ; "Slow　\\C[9]Medium　Fast　Instant"
      when 2 ; "\\C[9]Slow　\\C[0]Medium　\\C[9]Fast　Instant"
      when 3 ; "\\C[9]Slow　Medium　\\C[0]Fast　\\C[9]Instant"
      when 4 ; "\\C[9]Slow　Medium　Fast　\\C[0]Instant"
      end
    when 5    # カーソル移動速度
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Cursor Speed\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "Cursor Speed", nil, :mplus)
      end
      text = case $system.cursor_speed
      when 1 ; "Slow　　\\C[9]Medium　　Fast"
      when 2 ; "\\C[9]Slow　　\\C[0]Medium　　\\C[9]Fast"
      when 3 ; "\\C[9]Slow　　Medium　　\\C[0]Fast"
      end
    when 6    # アニメーション
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Battle Animation\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "Battle Animation", nil, :mplus)
      end
      text =  $system.animation ? "On　　\\C[9]Off" : "\\C[9]On　　\\C[0]Off"
    when 7    # 全画面表示
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Fullscreen\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "Fullscreen", nil, :mplus)
      end
      text =  $game_window_fullscreen ? "On　　\\C[9]Off" : "\\C[9]On　　\\C[0]Off"
    end
    draw_text(rect_x + 220, rect_y, "　-　" + text, nil, :mplus)
  end
  # 決定ハンドラの呼び出し
  def process_ok
    case index
    when 0
      $system.bgm_volume += 10
      $system.bgm_volume = 0 if $system.bgm_volume > 100
      Audio.set_init_volume
    when 1
      $system.se_volume += 10
      $system.se_volume = 0 if $system.se_volume > 100
      Audio.set_init_volume
    when 2
      $system.lose_scene += 1
      $system.lose_scene = 1 if $system.lose_scene > 3
    when 3
      $system.message_speed += 1
      $system.message_speed = 1 if $system.message_speed > 4
    when 4
      $system.message_wait_speed += 1
      $system.message_wait_speed = 1 if $system.message_wait_speed > 4
    when 5
      $system.cursor_speed += 1
      $system.cursor_speed = 1 if $system.cursor_speed > 3
    when 6
      $system.animation ^= true
    when 7
      $game_window_fullscreen ^= true
      # 全画面表示の設定を保存
      FileUtils.touch($game_directory + "/save/system/fullscreen") unless FileTest.exist?($game_directory + "/save/system/fullscreen")
      File.open($game_directory + "/save/system/fullscreen", "wb") do |file|
        Marshal.dump($game_window_fullscreen, file)
      end
      #----------------------
      Window.full_screen = $game_window_fullscreen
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
    Audio.play_ok
    refresh
  end
  # カーソルを上に移動
  def cursor_up
    if row + 1 > 1
      select(@index - col_max)
    else
      select(item_max)
    end
    Audio.play_ok
    refresh
  end
  # カーソルを右に移動
  # ⇒選択状態を右に移動
  def cursor_right
    case index
    when 0
      $system.bgm_volume += 10
      $system.bgm_volume = 100 if $system.bgm_volume > 100
      Audio.set_init_volume
    when 1
      $system.se_volume += 10
      $system.se_volume = 100 if $system.se_volume > 100
      Audio.set_init_volume
    when 2
      $system.lose_scene += 1
      $system.lose_scene = 3 if $system.lose_scene > 3
    when 3
      $system.message_speed += 1
      $system.message_speed = 4 if $system.message_speed > 4
    when 4
      $system.message_wait_speed += 1
      $system.message_wait_speed = 4 if $system.message_wait_speed > 4
    when 5
      $system.cursor_speed += 1
      $system.cursor_speed = 3 if $system.cursor_speed > 3
    when 6
      $system.animation = false
    when 7
      $game_window_fullscreen = false
      # 全画面表示の設定を保存
      FileUtils.touch($game_directory + "/save/system/fullscreen") unless FileTest.exist?($game_directory + "/save/system/fullscreen")
      File.open($game_directory + "/save/system/fullscreen", "wb") do |file|
        Marshal.dump($game_window_fullscreen, file)
      end
      #----------------------
      Window.full_screen = $game_window_fullscreen
    end
    # 逐次保存
    DataManager.save_system
    Audio.play_ok
    refresh
  end
  # カーソルを左に移動
  # ⇒選択状態を左に移動
  def cursor_left
    case index
    when 0
      $system.bgm_volume -= 10
      $system.bgm_volume = 0 if $system.bgm_volume < 0
      Audio.set_init_volume
    when 1
      $system.se_volume -= 10
      $system.se_volume = 0 if $system.se_volume < 0
      Audio.set_init_volume
    when 2
      $system.lose_scene -= 1
      $system.lose_scene = 1 if $system.lose_scene < 1
    when 3
      $system.message_speed -= 1
      $system.message_speed = 1 if $system.message_speed < 1
    when 4
      $system.message_wait_speed -= 1
      $system.message_wait_speed = 1 if $system.message_wait_speed < 1
    when 5
      $system.cursor_speed -= 1
      $system.cursor_speed = 1 if $system.cursor_speed < 1
    when 6
      $system.animation = true
    when 7
      $game_window_fullscreen = true
      # 全画面表示の設定を保存
      FileUtils.touch($game_directory + "/save/system/fullscreen") unless FileTest.exist?($game_directory + "/save/system/fullscreen")
      File.open($game_directory + "/save/system/fullscreen", "wb") do |file|
        Marshal.dump($game_window_fullscreen, file)
      end
      #----------------------
      Window.full_screen = $game_window_fullscreen
    end
    # 逐次保存
    DataManager.save_system
    Audio.play_ok
    refresh
  end
  # ヘルプウィンドウの更新
  def update_help
    case index
    when 0; @help_window.set_text("Adjusts the background music volume.\nPress Confirm or an arrow key to change.")
    when 1; @help_window.set_text("Adjusts the volume of sound effects.\nPress Confirm or an arrow key to change.")
    when 2; @help_window.set_text("Sets whether defeat event scenes are shown.\nIf Ask Each Time, a choice appears on defeat.\nPress Confirm or an arrow key to change.")
    when 3; @help_window.set_text("Adjusts message display speed during dialogue.\nInstant shows all text at once, not by letter.\nPress Confirm or an arrow key to change.")
    when 4; @help_window.set_text("When Auto is on in dialogue, adjusts the wait\nbefore the next message updates.\nPress Confirm or an arrow key to change.")
    when 5; @help_window.set_text("Changes cursor speed when an arrow key is held\non menus and similar screens.\nPress Confirm or an arrow key to change.")
    when 6; @help_window.set_text("Sets if animations play in battle and gallery.\nPress Confirm or an arrow key to change.")
    when 7; @help_window.set_text("Sets whether to display in fullscreen.\nF11 toggles it at any time.\nPress Confirm or an arrow key to change.")
    end
  end
end
