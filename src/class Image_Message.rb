#-----------------------------------------------------
# class Image_Message
# 文章表示に特化した機能をもつImageオブジェクトのクラス。
# 改行コードや制御文字を判別し、高品質の文字を描画する。
# 動作にはmodule Fontsが必要。
# RubyTkで生成された改行コードは\n
#-----------------------------------------------------
class Image_Message < Image
  attr_accessor :size
  attr_reader :pos
  # attr_reader :default_size
  # 初期化
  def initialize(width, height, design = :tanugo, color = C_DEFAULT)
    super(width, height + 5, color)
    @default_size = Const::DefaultFontSize
    @default_color = 0 # 白
    @enable_change_size = true
    @design = design
    @heart_pos = []
    clear_font_property
  end
  # フォント情報のリセット
  def clear_font_property
    @color = default_color
    @size = default_size
    @pos = {x: 0, y: 0, height: 0, ox: 0, oy: 0}
  end
  # 標準フォントサイズ
  def default_size
    @default_size
  end
  # 標準フォントサイズの変更
  def default_size=(size)
    @default_size = size
  end
  # 標準フォント色
  def default_color
    @default_color
  end
  # 標準フォント色の変更
  def default_color=(color)
    @default_color = color
  end
  # 行間のスペースサイズ
  def spacing_line
    return 7
  end
  # フォントオプション
  def font_option
    return {color: color, edge: true, edge_color: [255, 100, 100, 100], edge_level: 1}
  end
  # 文字の描画(bg_widthが渡された時中央揃え)
  def draw_text(x, y, text, bg_width = nil, design = nil)
    clear_font_property
    @pos[:ox] = x
    @pos[:oy] = y
    @heart_pos = []
    @design = design if design
    lines = convert_character(text)
    if bg_width
      while text.match(/\\C\[.\]/)
        text.slice!(/\\C\[.\]/)
      end
      text_width = Fonts.get_width(@size, @design, text)
      @pos[:ox] += (bg_width / 2) - (text_width / 2)
    end
    lines.each{|string| process_character(string.slice!(0, 1), string)}
  end
  # テキストデータを変換
  def convert_character(text)
    lines = split_escape_indent(text)
    lines.each{|s| convert_escape_characters(s)}
    lines = lines.collect{|s| split_escape_characters(s)}
    lines.flatten!
    lines
  end
  # 改行文字で分割
  def split_escape_indent(text)
    lines = text.split(/\n/)
    lines.each_index{|idx|
      next if idx == 0 && !lines[idx].empty?
      lines[idx].insert(0, "\n")
    }
    return lines
  end
  # エスケープ文字で分割
  def split_escape_characters(text)
    return [""] if text.empty?
    md = text.match(/^\\e/)
    lines = text.split(/\e/)
    return [""] if lines.empty?
    lines.shift if !md.nil?
    lines.each_index{|idx|
      next if idx == 0 && md.nil?
      lines[idx].insert(0, "\e") if !lines[idx].match(/^\n/)
    }
    return lines
  end
  # 制御文字を破壊的に変換
  def convert_escape_characters(text)
    text.gsub!(/\\/){"\e"}
  end
  # 文字の処理
  def process_character(c, text)
    case c
    when "\n"
      process_new_line(text)
    when "\e"
      process_escape_character(text)
    else
      process_normal(c + text)
    end
  end
  # 通常文字の処理
  def process_normal(text)
    # ♡を処理できないので特殊処理
    process_heart(text)
    draw_font_ex(@pos[:x] + @pos[:ox], @pos[:y] + @pos[:oy], text, font, font_option)
    @pos[:height] = [@pos[:height], font.size].max
    @pos[:x] += font.get_width(text)
  end
  #
  # 改行の処理
  def process_new_line(text)
    @pos[:x] = 0
    @pos[:y] += @pos[:height] + spacing_line
    @pos[:height] = font.size
    process_character(text.slice!(0, 1), text)
  end
  # 制御文字の描画処理
  def process_escape_character(text)
    code = obtain_escape_code(text)
    case code
    when "C"
      process_change_color(text)
    when "L"
      process_change_size(text)
    when "R"
      process_normal_with_reset(text)
    else
      process_normal(code + text)
    end
  end
  # 制御文字を破壊的に取得
  def obtain_escape_code(text)
    text.slice!(0, 1)
  end
  # 制御文字の引数を破壊的に取得
  def obtain_escape_param(text)
    text.slice!(/^\[\d+\]/)[/\d+/].to_i rescue 0
  end
  # 色の変更
  def process_change_color(text)
    @color = obtain_escape_param(text)
    process_normal(text)
  end
  # サイズの変更
  def process_change_size(text)
    @size = obtain_escape_param(text) if @enable_change_size
    process_normal(text)
  end
  # ♡の処理
  def process_heart(text)
    prefix = +""
    text.each_char{|ch|
      prefix << ch
      if ch == "♡"
        @heart_pos << {
                        x: Fonts.get_width(@size, @design, prefix.dup.chop) + @pos[:x] + @pos[:ox],
                        y: @pos[:y] + @pos[:oy] + 7
                      }
      end
    }
    @heart_pos.each{|pos|
      draw_font_ex(pos[:x], pos[:y], "♥", Fonts.get(@size, :default), font_option)
    }
  end
  # フォントのリセット
  def process_normal_with_reset(text)
    @color = default_color
    @size = default_size
    process_normal(text)
  end
  # フォントオブジェクトの取得
  def font
    Fonts.get(@size, @design)
  end
  # フォントサイズの変更を許可
  def enable_change_size
    @enable_change_size = true
  end
  # フォントサイズの変更を許可
  def disable_change_size
    @enable_change_size = false
  end
  # カラーコードの取得
  # 仕様書を参考のこと
  def color
    color_key = :white
    case @color
    when 0 then color_key = :white
    when 1 then color_key = :black
    when 2 then color_key = :red
    when 3 then color_key = :green
    when 4 then color_key = :blue
    when 5 then color_key = :yellow
    when 6 then color_key = :cyan
    when 7 then color_key = :default
    when 8 then color_key = :sepia
    when 9 then color_key = :grey
    else
      color_key = :white
    end
    return Const::Palette[color_key]
  end
end
