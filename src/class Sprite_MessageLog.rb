#-----------------------------------------------------
# Sprite_MessageLog
# マップ画面でメッセージウィンドウのログを表示するスプライト
#-----------------------------------------------------

class Sprite_MessageLog < Sprite_Base
  LineNum = 400
  LogWidth = Const::AppWidth
  FontSize = 19
  LogHeight = FontSize * LineNum
  BgColor = [200, 0, 0, 0]
  @@log = []
  # メッセージの追加
  def self.add_message(name,string)
    name = "-" if name == ""
    @@log << "　"
    @@log << "[" + name + "]"
    @@log << string.split(/\n/)
    @@log.flatten!
    @@log.shift([@@log.size - LineNum, 0].max)
  end
  # 初期化
  def initialize
    super((Const::AppWidth - LogWidth) / 2, 0)
    self.image = Image_Message.new(LogWidth, LogHeight + LineNum)
    self.image.default_size = FontSize
    self.image.disable_change_size
    self.visible = false
    self.z = 1000
    $log_window_flg = false
  end
  # 描画時X偏差
  def spacing_x
    return 20
  end
  # 描画時Y偏差
  def spacing_y
    return 30
  end
  # メッセージの描画
  def draw_message
    clear_text
    @@log.each_index{|n|
      string = @@log[n]
      string.slice!(/\[\d+\]/) if string.gsub!(/\\./, '')
      self.image.draw_text(
        spacing_x,
        FontSize * n,
        string
      )
    }
  end
  # メッセージのクリア
  def clear_text
    self.image.fill(BgColor)
  end
  # メッセージログのリセット
  def log_text_reset
    @@log = []
    clear_text
  end
  # 更新処理
  def update
    super
    if active?
      process_input
      self.draw
    end
  end
  # オブジェクトをアクティブにする
  def activate
    self.visible = true
    if (@@log.size * FontSize) * Const::Scale < Const::AppHeight
      self.y = 0
    else
      self.y = (540 - (@@log.size * FontSize) - spacing_y) * Const::Scale
    end
    draw_message
  end
  # オブジェクトがアクティブかどうか
  def active?
    return self.visible
  end
  # オブジェクトを非アクティブにする
  def deactive
    self.visible = false if active?
  end
  # 入力操作
  def process_input
    process_scroll
  end
  # スクロール操作
  def process_scroll
    if Key.down?(:down)
      self.y = [self.y - scroll_speed, (540 - (@@log.size * FontSize) - spacing_y) * Const::Scale].max
      return
    elsif Key.down?(:up)
      self.y = [self.y + scroll_speed, 0].min
      return
    end
  end
  # スクロール速度を取得
  def scroll_speed
    return 10
  end
end
