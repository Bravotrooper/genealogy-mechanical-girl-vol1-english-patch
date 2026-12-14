#-----------------------------------------------------
# class Sprite_State
# 状態異常アイコンを描画するスプライトクラス
#-----------------------------------------------------

class Sprite_State < Sprite_Base
  # 初期化
  def initialize(x, y)
    super(x, y)
    load_state_icons
    self.image = Image.new(canvas_width, canvas_height)
    @subject = nil
  end
  # アイコンの最大表示数
  def item_max
    return 3
  end
  # ステートを表示するイメージへのアクセス
  def canvas
    return self.image
  end
  # キャンバスイメージの幅
  def canvas_width
    return @icons[0].width * item_max
  end
  # キャンバスイメージの高さ
  def canvas_height
    return @icons[0].height
  end
  # 監視対象の設定
  def subject=(subject)
    return nil if !subject.is_a?(Actor)
    @subject = subject
  end
  # 状態異常アイコンのロード
  def load_state_icons
    @icons = []
    Data_State.number.times{|i|
      @icons[i] = Image.load($game_directory + "/data/img/state/" + i.to_s + ".png")
    }
  end
  # 解放
  def dispose
    super
    @icons.each{|image| image.dispose if image.instance_of?(Image)}
    @icons = nil
    @subject = nil
  end
  # 描画処理
  def update
    super
    refresh
  end
  # リフレッシュ
  def refresh
    set_states
  end
  # 状態異常アイコンをセット
  def set_states
    return if @subject.nil?
    x = 0
    y = 0
    num = 0
    canvas.clear
    @subject.states.each{|state|
      break if num >= item_max || state.icon.nil?
      icon = @icons[state.icon]
      next if icon.nil?
      canvas.copy_rect(x, y, icon)
      x += icon.width
      num += 1
    }
  end
end
