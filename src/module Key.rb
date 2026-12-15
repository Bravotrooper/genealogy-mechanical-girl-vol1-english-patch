#-----------------------------------------------------
# module Key
# Inputに対してゲーム入力への変換等を管理するモジュール。
#-----------------------------------------------------

module Key
  # :log ... メッセージのログ表示
  @input_enabled = true
  @flag_push = true
  # 更新
  def self.update
    Input.mouse_wheel_pos = 0
    @flag_push = true
  end
  # 指定したキーバインドのキーコードを取得
  # 指定しない場合はハッシュを返す
  def self.bind(symbol = nil)
    symbol.nil? ? $system.bind : $system.bind[symbol]
  end
  # デフォルトのキーバインド
  def self.default_keybind
    return {
      :ok => K_Z, \
      :cancel => K_X, \
      :up => K_UPARROW, \
      :down => K_DOWNARROW, \
      :left => K_LEFTARROW, \
      :right => K_RIGHTARROW, \
      :ui => K_LSHIFT, \
      :auto => K_LALT, \
      :skip => K_LCONTROL, \
      :log => K_TAB, \
      :page_down => K_PGDN, \
      :page_up => K_PGUP, \
      :save => K_S, \
      :giveup => K_ESCAPE, \
      :exit => K_E
    }
  end
  # サブのキーバインド
  def self.sub_keybind(symbol)
    case symbol
    when :ok ; return [K_RETURN, K_SPACE]
    when :cancel ; return [K_BACKSPACE]
    else ; return nil
    end
  end
  # キーバインドを設定
  def self.set_bind(symbol, number)
    $system.bind[symbol] = number
  end
  # 入力がフリーズ中か？
  def self.freeze?
    return !@input_enabled
  end
  # 入力フリーズ
  def self.freeze
    @input_enabled = false
  end
  # フリーズ解除
  def self.unfreeze
    @input_enabled = true
  end
  # 指定されたキーバインドのキーが押されているか？
  def self.down?(symbol)
    Input.key_down?($system.bind[symbol]) unless self.freeze?
  end
  # このフレーム内で、指定されたキーバインドのキーが押されたか？
  # キーコード直接指定も可能（この場合ゲーム側からの変更不可）
  def self.push?(symbol)
    unless self.freeze?
      if symbol.is_a?(Symbol)
        if self.sub_keybind(symbol).nil?
          bool = @flag_push if Input.key_push?($system.bind[symbol])
        else
          if Input.key_push?($system.bind[symbol])
            bool = @flag_push if Input.key_push?($system.bind[symbol])
          else
            self.sub_keybind(symbol).each{|bind|
              if Input.key_push?(bind)
                bool = @flag_push
                break
              end
            }
          end
        end
      else
        bool = @flag_push if Input.key_push?(symbol)
      end
      @flag_push = false if bool
      if symbol == :ok
      end
      return bool
    end
  end
  # このフレーム内で、指定されたキーバインドのキーが離されたか？
  def self.release?(symbol)
    Input.key_release?($system.bind[symbol]) unless self.freeze?
  end
  # 方向キーの押されている状態を整数で返す(テンキーの配列に対応)。
  def self.dir8
    dir = self.dir8_arr
    return 5 + dir[0] + 3 * dir[1]
  end
  # 方向キーの押されている状態をx, yの座標配列で返す(テンキーの配列に対応)。
  def self.dir8_arr
    x = 0
    y = 0
    case $system.walk_dir
    when nil, 1
      y += 1 if self.down?(:up)
      y -= 1 if self.down?(:down)
      x += 1 if self.down?(:right)
      x -= 1 if self.down?(:left)
    when 2
      if self.down?(:up)
        x += 1
        y += 1
      end
      if self.down?(:down)
        x -= 1
        y -= 1
      end
      if self.down?(:right)
        x += 1
        y -= 1
      end
      if self.down?(:left)
        x -= 1
        y += 1
      end
    when 3
      if self.down?(:up)
        x -= 1
        y += 1
      end
      if self.down?(:down)
        x += 1
        y -= 1
      end
      if self.down?(:right)
        x += 1
        y += 1
      end
      if self.down?(:left)
        x -= 1
        y -= 1
      end
    end
    x = 1 if x > 1
    x = -1 if x < -1
    y = 1 if y > 1
    y = -1 if y < -1
    return [x, y]
  end
  # 方向キーの8方向状態整数をx, yの単位座標配列にして返す。
  def self.convert_dir8_to_arr(dir)
    y = (dir - 1) / 3 - 1
    x = dir - (y + 1) * 3 - 2
    return [x, y]
  end
  # x,yの座標配列を、[0,0]を基準として方向キーの8方向状態整数にして返す。
  def self.convert_arr_to_dir8(x, y)
    theta = Math.atan2(y, x)
    uni = Math::PI / 8
    if theta > Math::PI - uni
      return 4
    elsif theta > Math::PI - uni * 3
      return 7
    elsif theta > Math::PI - uni * 5
      return 8
    elsif theta > Math::PI - uni * 7
      return 9
    elsif theta > Math::PI - uni * 9
      return 6
    elsif theta > Math::PI - uni * 11
      return 3
    elsif theta > Math::PI - uni * 13
      return 2
    elsif theta > Math::PI - uni * 15
      return 1
    else
      return 4
    end
  end
  # 現在の方向から、変更後の適切な斜め方向の番号を返す
  def self.invert_dir_4(subject_dir, target)
    case subject_dir
    when 1
      case target
      when 1 then return 1
      when 2 then return 1
      when 3 then return 3
      when 4 then return 1
      when 6 then return 3
      when 7 then return 7
      when 8 then return 7
      when 9 then return 9
      end
    when 3
      case target
      when 1 then return 1
      when 2 then return 3
      when 3 then return 3
      when 4 then return 1
      when 6 then return 3
      when 7 then return 7
      when 8 then return 9
      when 9 then return 9
      end
    when 7
      case target
      when 1 then return 1
      when 2 then return 3
      when 3 then return 3
      when 4 then return 7
      when 6 then return 3
      when 7 then return 7
      when 8 then return 7
      when 9 then return 9
      end
    when 9
      case target
      when 1 then return 1
      when 2 then return 7
      when 3 then return 3
      when 4 then return 7
      when 6 then return 9
      when 7 then return 7
      when 8 then return 9
      when 9 then return 9
      end
    else
      case target
      when 1 then return 1
      when 2 then return 5
      when 3 then return 3
      when 4 then return 5
      when 6 then return 5
      when 7 then return 7
      when 8 then return 5
      when 9 then return 9
      end
    end
  end
  # マウスホイールの状態を1,0,-1で返す[wip]
  # SceneManagerなどのマイフレーム呼び出されるメソッド内で
  # Input.mouse_wheel_posを0に設定する必要がある。
  def self.wheel
    Input.mouse_wheel_pos <=> 0
  end
  # ゲーム内で表示される文字を定義、およびそれを返す。
  # 仕様外のキーが指定された場合、boolean: falseを返す。
  def self.display_char(number)
    case number
    when K_ESCAPE then "Esc"
    when K_1 then "1"
    when K_2 then "2"
    when K_3 then "3"
    when K_4 then "4"
    when K_5 then "5"
    when K_6 then "6"
    when K_7 then "7"
    when K_8 then "8"
    when K_9 then "9"
    when K_0 then "0"
    when K_MINUS then "-"
    when K_EQUALS	then "="
    when K_BACK	then "Backspace"
    when K_TAB then "Tab"
    when K_Q then "Q"
    when K_W then "W"
    when K_E then "E"
    when K_R then "R"
    when K_T then "T"
    when K_Y then "Y"
    when K_U then "U"
    when K_I then "I"
    when K_O then "O"
    when K_P then "P"
    when K_LBRACKET	then "["
    when K_RBRACKET	then "]"
    when K_RETURN	then "Enter"
    when K_LCONTROL	then "Left Ctrl"
    when K_A then "A"
    when K_S then "S"
    when K_D then "D"
    when K_F then "F"
    when K_G then "G"
    when K_H then "H"
    when K_J then "J"
    when K_K then "K"
    when K_L then "L"
    when K_SEMICOLON then ";"
    when K_APOSTROPHE then "'"
    when K_GRAVE then "`"
    when K_LSHIFT then "Left Shift"
    when K_BACKSLASH then "\\"
    when K_Z then "Z"
    when K_X then "X"
    when K_C then "C"
    when K_V then "V"
    when K_B then "B"
    when K_N then "N"
    when K_M then "M"
    when K_COMMA then ","
    when K_PERIOD then "."
    when K_SLASH then "/"
    when K_RSHIFT then "Right Shift"
    when K_MULTIPLY then "Num*"
    when K_LMENU then "Left Alt"
    when K_SPACE then "Space"
    when K_CAPITAL then "CapsLock"
    when K_F1 then "F1"
    when K_F2 then "F2"
    when K_F3 then "F3"
    when K_F4 then "F4"
    when K_F5	then "F5"
    when K_F6 then "F6"
    when K_F7 then "F7"
    when K_F8 then "F8"
    when K_F9 then "F9"
    when K_F10 then "F10"
    when K_NUMLOCK then "NumLock"
    when K_SCROLL then "ScrollLock"
    when K_NUMPAD7 then "Num7"
    when K_NUMPAD8 then "Num8"
    when K_NUMPAD9 then "Num9"
    when K_SUBTRACT then "Num-"
    when K_NUMPAD4 then "Num4"
    when K_NUMPAD5 then "Num5"
    when K_NUMPAD6 then "Num6"
    when K_ADD then "Num+"
    when K_NUMPAD1 then "Num1"
    when K_NUMPAD2 then "Num2"
    when K_NUMPAD3 then "Num3"
    when K_NUMPAD0 then "Num0"
    when K_DECIMAL then "Num."
    when K_F11 then "F11"
    when K_F12 then "F12"
    when K_F13 then "F13"
    when K_F14 then "F14"
    when K_F15 then "F15"
    when K_KANA then "Kana/Hiragana"
    when K_CONVERT then "Convert"
    when K_NOCONVERT then "Non-Convert"
    when K_YEN then "￥"
    when K_PREVTRACK then "^"
    when K_AT then "@"
    when K_COLON  then ":"
    when K_UNDERLINE then "_"
    when K_KANJI then "Half/Full-width"
    when K_NUMPADENTER then "NumEnter"
    when K_RCONTROL then "Right Ctrl"
    when K_NUMPADCOMMA then ","
    when K_DIVIDE then "NUM/"
    when K_RMENU then "Right Alt"
    when K_PAUSE then "PauseBreak"
    when K_HOME then "Home"
    when K_UP then "↑"
    when K_LEFT then "←"
    when K_RIGHT then "→"
    when K_END then "End"
    when K_DOWN then "↓"
    when K_INSERT then "Insert"
    when K_DELETE then "Delete"
    when K_BACKSPACE then "Backspace"
    when K_NUMPADSTAR then "*"
    when K_LALT then "Left Alt"
    when K_CAPSLOCK then "CapsLock"
    when K_NUMPADMINUS then "-"
    when K_NUMPADPLUS then "+"
    when K_NUMPADPERIOD then "."
    when K_NUMPADSLASH then "/"
    when K_RALT then "Right Alt"
    when K_UPARROW then "↑"
    when K_PGUP then "PageUp"
    when K_LEFTARROW then "←"
    when K_RIGHTARROW then "→"
    when K_DOWNARROW then "↓"
    when K_PGDN then "PageDown"
    else false
    end
  end
end
