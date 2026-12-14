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
        text = "ミュート"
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
        text = "ミュート"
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
        draw_text(rect_x, rect_y, "\\C[3]敗北シーン\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "敗北シーン", nil, :mplus)
      end
      text = case $system.lose_scene
      when 1 ; "オン　　\\C[9]オフ　　毎回選択"
      when 2 ; "\\C[9]オン　　\\C[0]オフ　　\\C[9]毎回選択"
      when 3 ; "\\C[9]オン　　オフ　　\\C[0]毎回選択"
      end
    when 3    # メッセージ速度
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]メッセージ速度\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "メッセージ速度", nil, :mplus)
      end
      text = case $system.message_speed
      when 1 ; "低速　　\\C[9]中速　　高速　　瞬時"
      when 2 ; "\\C[9]低速　　\\C[0]中速　　\\C[9]高速　　瞬時"
      when 3 ; "\\C[9]低速　　中速　　\\C[0]高速　　\\C[9]瞬時"
      when 4 ; "\\C[9]低速　　中速　　高速　　\\C[0]瞬時"
      end
    when 4    # メッセージ送り待ち速度
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]メッセージ送り待ち\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "メッセージ送り待ち", nil, :mplus)
      end
      text = case $system.message_wait_speed
      when 1 ; "低速　　\\C[9]中速　　高速　　瞬時"
      when 2 ; "\\C[9]低速　　\\C[0]中速　　\\C[9]高速　　瞬時"
      when 3 ; "\\C[9]低速　　中速　　\\C[0]高速　　\\C[9]瞬時"
      when 4 ; "\\C[9]低速　　中速　　高速　　\\C[0]瞬時"
      end
    when 5    # カーソル移動速度
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]カーソル移動速度\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "カーソル移動速度", nil, :mplus)
      end
      text = case $system.cursor_speed
      when 1 ; "低速　　\\C[9]中速　　高速"
      when 2 ; "\\C[9]低速　　\\C[0]中速　　\\C[9]高速"
      when 3 ; "\\C[9]低速　　中速　　\\C[0]高速"
      end
    when 6    # アニメーション
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]戦闘アニメーション\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "戦闘アニメーション", nil, :mplus)
      end
      text =  $system.animation ? "オン　　\\C[9]オフ" : "\\C[9]オン　　\\C[0]オフ"
    when 7    # 全画面表示
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]全画面表示\\C[0]", nil, :mplus)
      else
        draw_text(rect_x, rect_y, "全画面表示", nil, :mplus)
      end
      text =  $game_window_fullscreen ? "オン　　\\C[9]オフ" : "\\C[9]オン　　\\C[0]オフ"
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
    when 0; @help_window.set_text("背景音楽の音量を調整します。\n決定キーか矢印キーで変更できます。")
    when 1; @help_window.set_text("各種効果音の音量を調整します。\n決定キーか矢印キーで変更できます。")
    when 2; @help_window.set_text("敗北時のイベントシーンを見るか設定します。\n毎回選択に設定すると、敗北時に選択肢が表示されます。\n決定キーか矢印キーで変更できます。")
    when 3; @help_window.set_text("会話中にメッセージが表示される速度を変更できます。\n瞬時に設定すると、1文字ずつではなく一度に表示されます。\n決定キーか矢印キーで変更できます。")
    when 4; @help_window.set_text("会話中にオートモードがONの時、\nメッセージが更新されるまでの待ち時間を変更できます。\n決定キーか矢印キーで変更できます。")
    when 5; @help_window.set_text("メニュー画面などで矢印キーを長押しした時の\nカーソルの移動速度を変更できます。\n決定キーか矢印キーで変更できます。")
    when 6; @help_window.set_text("戦闘中やギャラリーでアニメーションを再生するか変更します。\n決定キーか矢印キーで変更できます。")
    when 7; @help_window.set_text("全画面表示するか変更できます。\nF11キーでいつでも切り替え可能です。\n決定キーか矢印キーで変更できます。")
    end
  end
end
