#-----------------------------------------------------
# class Window_Help
# メニュー画面の説明文を表示するウィンドウクラス。
# 最大全角３０文字、３行まで
#-----------------------------------------------------

class Window_Help < Window_Origin
  # 行の高さ
  def line_height
    return 20
  end
  # ウィンドウの背景用Imageの生成
  def create_background
    @bgsprite = Sprite_Base.new(@x, @y)
    @bgsprite.image = Image.new(@width,5)
    @bgsprite.image.line(0, 0, @width, 0, C_WHITE)
    @bgsprite.z = @z
  end
  # 行の高さを変更
  def change_line_height=(height)
    @help_font_size = height
    create_font
  end
  # テキスト設定
  def set_text(text)
    if text != @text
      @text = text
      crlf
      refresh
    end
  end
  # クリア
  def clear
    set_text("")
  end
  # アイテム設定
  def set_item(item)
    set_text(item ? item : "")
  end
  # 改行処理
  def crlf
    @text = @text.split("\n")
  end
  # リフレッシュ
  def refresh
    clear_text
    draw_text(0, 8, @text[0], nil, :mplus)
    draw_text(0, 8 + line_height, @text[1], nil, :mplus) unless @text[1].nil?
    draw_text(0, 8 + line_height * 2, @text[2], nil, :mplus) unless @text[2].nil?
  end
  # 解放
  def dispose
    @text = nil
    super
  end
end
