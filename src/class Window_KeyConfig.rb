#-----------------------------------------------------
# class Window_KeyConfig
# メニュー画面のキーコンフィグを表示するウィンドウクラス。
#-----------------------------------------------------

class Window_KeyConfig < Window_Selectable
  # 初期化
  def initialize(x, y, width, height)
    super(x, y, width, height)
    @wait_input_bind = false
    @selected_bind = nil
    @sprite_focus = {sprite: Sprite_Base.new(0, 0), dir: 5}
    @sprite_focus[:sprite].image = Image.new(100, line_height + spacing_y, C_WHITE)
    @sprite_focus[:sprite].alpha = 0
    @sprite_focus[:sprite].z = self.z + 1
    @default_font_design = :mplus
  end
  # 行の高さ
  def line_height
    return 24
  end
  # 項目数の最大値の取得
  def item_max
    return 11
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    rect_y -= 2
    case index
    when 0    # 決定
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Confirm\\C[0]")
      else
        draw_text(rect_x, rect_y, "Confirm")
      end
      text = sprintf(": %s", Key.display_char(Key.bind[:ok]))
    when 1    # キャンセル／メニュー
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Cancel/Menu\\C[0]")
      else
        draw_text(rect_x, rect_y, "Cancel/Menu")
      end
      text = sprintf(": %s", Key.display_char(Key.bind[:cancel]))
    when 2    # メッセージ：オート
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Message: Auto\\C[0]")
      else
        draw_text(rect_x, rect_y, "Message: Auto")
      end
      text = sprintf(": %s", Key.display_char(Key.bind[:auto]))
    when 3    # メッセージ：スキップ
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Message: Skip\\C[0]")
      else
        draw_text(rect_x, rect_y, "Message: Skip")
      end
      text = sprintf(": %s", Key.display_char(Key.bind[:skip]))
    when 4    # ログ
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Dialogue Log\\C[0]")
      else
        draw_text(rect_x, rect_y, "Dialogue Log")
      end
      text = sprintf(": %s", Key.display_char(Key.bind[:log]))
    when 5   # SAVE
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Save\\C[0]")
      else
        draw_text(rect_x, rect_y, "Save")
      end
      text = sprintf(": %s", Key.display_char(Key.bind[:save]))
    when 6   # シャットダウン
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Shut Down\\C[0]")
      else
        draw_text(rect_x, rect_y, "Shut Down")
      end
      text = sprintf(": %s", Key.display_char(Key.bind[:exit]))
    when 7   # 戦闘：あきらめる
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Battle: Give Up\\C[0]")
      else
        draw_text(rect_x, rect_y, "Battle: Give Up")
      end
      text = sprintf(": %s", Key.display_char(Key.bind[:giveup]))
    when 8   # UI
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Hide UI\\C[0]")
      else
        draw_text(rect_x, rect_y, "Hide UI")
      end
      text = sprintf(": %s", Key.display_char(Key.bind[:ui]))
    when 9    # 初期化
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Reset to Defaults\\C[0]")
      else
        draw_text(rect_x, rect_y, "Reset to Defaults")
      end
      text = " "
    when 10    # OPTION選択に戻る
      if index == @index
        draw_text(rect_x, rect_y, "\\C[3]Back\\C[0]")
      else
        draw_text(rect_x, rect_y, "Back")
      end
      text = " "
    end
    draw_text(rect_x+400, rect_y, text)
  end
  # 更新
  def update
    super
    @sprite_focus[:sprite].update
    @sprite_focus[:sprite].draw
    update_handling
  end
  # 操作の更新
  def update_handling
    if !@selected_bind.nil?
      update_focus
      if Input.keys.empty? && !@wait_input_bind
        @wait_input_bind = true
      elsif !Input.keys.empty? && @wait_input_bind
        unless no_change_key
          $system.change_keybind(@selected_bind, Input.keys.first)
          Audio.play_ok
          @wait_input_bind = false
          @selected_bind = nil
          @sprite_focus[:sprite].alpha = 0
          # 逐次保存
          DataManager.save_system
          refresh
        else
          Audio.play_buzzer
        end
      end
    end
  end
  # 選択されているキーバインドのフォーカスを更新
  def update_focus
    rect = item_rect_for_text(@index)
    @sprite_focus[:sprite].x = (rect.x + 413) * Const::Scale + self.x
    @sprite_focus[:sprite].y = @cursor.y + 4
    @sprite_focus[:sprite].alpha = [[@sprite_focus[:dir] + @sprite_focus[:sprite].alpha, 0].max, 255].min
    @sprite_focus[:dir] *= -1 if @sprite_focus[:sprite].alpha <= 0 || @sprite_focus[:sprite].alpha >= 127
  end
  # 決定ハンドラの呼び出し
  def process_ok
    case index
    when 9 # キー配置初期化
      $system.reset_keybind
      clear_text
      draw_all_items
    when 10 # CONFIGへ戻る
      if key_check
        call_handler(:cancel)
      else
        Audio.play_buzzer
      end
    else
      @selected_bind = get_symbol
    end
    super
  end
  # 決定/キャンセル処理
  def process_handling
    return process_ok     if Key.push?(:ok)
    if Key.push?(:cancel) && @selected_bind.nil?
      if key_check
        Audio.play_cancel
      call_handler(:cancel)
      else
        select(10)
        Audio.play_buzzer
      end
    end
  end
  # キー変更
  def process_key(symbol, key)
    Audio.play_ok
    Key.set_bind(symbol , key)
    clear_text
    draw_all_items
  end
  # カーソルを下に移動
  def cursor_down
    return if !@selected_bind.nil?
    if row < row_max - 1
      select(@index + col_max)
    else
      select(0)
    end
    refresh
  end
  # カーソルを上に移動
  def cursor_up
    return if !@selected_bind.nil?
    if row + 1 > 1
      select(@index - col_max)
    else
      select(item_max)
    end
    refresh
  end
  # ヘルプウィンドウの更新
  def update_help
    case index
    when 0; @help_window.set_text("Press confirm, then press a key when it flashes.\nSub-key: Enter, Space (cannot be changed)")
    when 1; @help_window.set_text("Press confirm, then press a key when it flashes.\nSub-key: Backspace (cannot be changed)")
    when 2; @help_window.set_text("Press confirm, then press a key when it flashes.")
    when 3; @help_window.set_text("Press confirm, then press a key when it flashes.")
    when 4; @help_window.set_text("Press confirm, then press a key when it flashes.")
    when 5; @help_window.set_text("Press confirm, then press a key when it flashes.")
    when 6; @help_window.set_text("Press confirm, then press a key when it flashes.")
    when 7; @help_window.set_text("Press confirm, then press a key when it flashes.")
    when 8; @help_window.set_text("Press confirm, then press a key when it flashes.")
    when 9; @help_window.set_text("Restores the default key layout.")
    when 10
      if key_check
        @help_window.set_text("Returns to option selection.")
      else
        @help_window.set_text("This key is already assigned.")
      end
    end
  end
  # 当てはめられないキー
  def no_change_key
    Input.keys[0] == K_UPARROW ||
    Input.keys[0] == K_DOWNARROW ||
    Input.keys[0] == K_LEFTARROW ||
    Input.keys[0] == K_RIGHTARROW ||
    Input.keys[0] == K_PGDN ||
    Input.keys[0] == K_PGUP
  end
  # キーの被りがないか？
  def key_check
    keys = Key.bind.values
    newkeys = keys.uniq
    newkeys == keys
  end
  # indexに対するシンボルを取得
  def get_symbol
    case index
    when 0 then :ok
    when 1 then :cancel
    when 2 then :auto
    when 3 then :skip
    when 4 then :log
    when 5 then :save
    when 6 then :exit
    when 7 then :giveup
    when 8 then :ui
    end
  end
  # 解放処理
  def dispose
    super
    @sprite_focus[:sprite].image.dispose
    @sprite_focus[:sprite].dispose
    @sprite_focus[:sprite].vanish
    @sprite_focus[:sprite] = nil
    @wait_input_bind = nil
    @selected_bind = nil
  end
end
