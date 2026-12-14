#-----------------------------------------------------
# module Fonts
# ゲーム内で使用されるフォントオブジェクトを管理するモジュール
#-----------------------------------------------------

module Fonts
  # 初期化@DataManager#start から一度だけ呼ぶ
  def self.init
    Font.install($game_directory + '/font/851Gkktt.ttf')
    Font.install($game_directory + '/font/MPLUS1-Light.ttf')
    Font.install($game_directory + '/font/Tanugo-Round-Regular.otf')
    Font.install($game_directory + '/font/Tanugo-TTF-Round-Regular.ttf')
    Font.install($game_directory + '/font/Orbitron-Bold.ttf')
    # 遅延キャッシュ: { option_sym => { size_integer => Font } }
    @fonts = Hash.new { |h, k| h[k] = {} }
  end

  # 遅延取得（必要になった時だけ生成）
  # 呼び出し互換: Fonts.get(size = Const::DefaultFontSize, option = :tanugo)
  def self.get(size = Const::DefaultFontSize, option = :tanugo)
    opt = option.to_sym
    fam = family_name(opt)
    unless fam
      warn "[INFO] Invalid Fonts option: #{option.inspect}. Default will be used."
      opt = :default
      fam = family_name(opt)
    end

    sz  = normalize_size(size)
    cache = @fonts[opt]
    font = cache[sz]
    return font if font

    # ここで初めて生成（auto_fitting は従来通り渡す）
    begin
      font = Font.new(sz, fam, { auto_fitting: auto_fitting })
      cache[sz] = font
    rescue => e
      warn "[INFO] Font.new failed for #{fam}(#{sz}): #{e.class}: #{e.message}"
      return default_font
    end
  end

  # 幅取得（内部で get を通すので未生成でもOK）
  def self.get_width(size, design, text)
    get(size, design).get_width(text)
  end

  # 既定フォント（キャッシュ経由）
  def self.default_font
    get(Const::DefaultFontSize, :default)
  end

  #オプション→フォント実体名
  def self.family_name(option_sym)
    case option_sym
    when :default then 'ＭＳ Ｐゴシック'
    when :tanugo  then 'たぬゴ丸 標準'
    when :gotika  then '851ゴチカクット'
    when :mplus   then 'M PLUS 1 Light'
    when :orbi    then 'Orbitron'
    else nil
    end
  end

  # 最小/最大サイズ
  def self.minsize_font; 5;  end
  def self.maxsize_font; 75; end

  # レンジ外を安全に丸める（必要なら偶数丸め等ここで統一）
  def self.normalize_size(size)
    s = size.to_i
    s = minsize_font if s < minsize_font
    s = maxsize_font if s > maxsize_font
    s
  end
  def self.auto_fitting
    true
  end
end

module FontCache
  @cache = {}
  module_function
  def get(name, size, bold=false, italic=false)
    key = [name, size, !!bold, !!italic]
    @cache[key] ||= Font.new(name, size, bold, italic)
  end
end
