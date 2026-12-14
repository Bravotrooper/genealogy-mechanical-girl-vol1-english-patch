#-----------------------------------------------------
# class Window_RecDescription
# gallery画面の説明文を表示するウィンドウクラス。
#-----------------------------------------------------

class Window_RecDescription < Window_Help
  # 行の高さ
  def line_height
    return 15
  end
  # ウィンドウの背景用Imageの生成
  def create_background
    @bgsprite = Sprite.new(@x, @y, Image.new(@width*Const::Scale, @height*Const::Scale, @bgcolor))
    @sprite = {}
    # チャプター番号-----------------------#
    @sprite[:chapter] = Sprite_Base.new(181,375*Const::Scale)
    @sprite[:chapter].image = Image_Message.new(250, 19, :gotika)
    @sprite[:chapter].image.default_size = 19
    # ライン-----------------------#
    @sprite[:line] = Sprite_Base.new(0,392*Const::Scale)
    @sprite[:line].image = Image.new(250,1)
    @sprite[:line].image.line(0, 0, 250, 0, C_WHITE)
  end
  # 選択チャプターデータ設定
  def set_chapter(ext)
    @sprite[:chapter].image.clear
    clear_text
    unless ext.nil?
      chap = ext[0]
      @sprite[:chapter].image.draw_text(0, 0, "phase" + chap[0].to_s + "-" + chap[1].to_s)
      desc = ext[1]
      desc.each_with_index{|text, i|
        x = @width - Fonts.get_width(line_height, :mplus, text) - 3
        draw_text(x, line_height + i*line_height, text,nil,:mplus)
      }
    else
      @sprite[:chapter].image.draw_text(0, 0, "phase?-?")
      3.times{|i|
        x = @width - Fonts.get_width(line_height, :mplus, "？？？？？") - 3
        draw_text(x, line_height + i*line_height, "？？？？？",nil,:mplus)
      }
    end
  end
  # 更新
  def update
    @sprite.each{|key, s|
      s.update
      s.draw
    }
    super
  end
  # オブジェクトの解放
  def dispose
    @sprite.each{|key, s|
      s.dispose
      s.vanish
    }
    @sprite = nil
    super
  end
  # 可視状態の変更
  def visible=(bool)
    super
    @sprite.each{|k, spr| spr.visible = bool}
  end
end
