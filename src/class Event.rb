#-----------------------------------------------------
# Event
# マップ上に配置されるイベントページのラッパー
# module Eventloaderによって初期化される
# ====================================================
# データ形式の説明
# ====================================================
# [0]: ヘッダ(symbol)... :me
# [1]: イベントX座標(Integer)
# [2]: イベントY座標(Integer)
# [3]: プライオリティ(Integer)... 0: プレイヤーと同じ 1:プレイヤーの上 2:プレイヤーの下
# [4]: 画像の動作モード(Integer)
#     ... 0:固定(png) 1:全方向、足踏みなし 2:足踏み(下向きのみ) 3:歩行モーション(全方向)
# [5]: プレイヤーへの振り向き(Integer)... 0:無効 1:あり(条件付き)
# [6]: 常に歩行アニメーション(Integer)... 0:無効 1:有効(条件付き)
# [7]: 画像データのアドレス(String)... [5]が0以外の場合はpisファイルのみ適用
#-----------------------------------------------------
# 2025/02/03 次回制作ではsave_data_arrayを状態保存時、@x,@yと@move_posを分離すること
#-----------------------------------------------------
class Event
  # 公開インスタンス変数
  attr_accessor :id
  attr_accessor :pages
  attr_accessor :sprite
  # attr_accessor :walking
  # attr_accessor :enable_face
  # attr_accessor :constant_walking
  attr_reader   :images
  attr_accessor :self_switch
  # オブジェクト初期化
  def initialize(x, y, load = false)
    @id = 0  # マップ上に配置されたときのx座標
    #ロードされたデータだった場合値をそのまま反映
    if load
      @x = x  # マップ上に配置されたときのx座標
      @y = y  # マップ上に配置されたときのy座標
    else
      @x = x * Const::Scale  # マップ上に配置されたときのx座標
      @y = y * Const::Scale  # マップ上に配置されたときのy座標
    end
    @images = [] # オブジェクト画像のラッパー
    @pages = [] # イベントページのラッパー
    @dir = 1 # イベントの向きデータ
    @move_duration = [0, 0, 0, 0]
    @move_pos = [0, 0]
    @alpha_duration = [0, 0]
    @alpha = 255
    @sprite = Sprite_Base.new(@x, @y)
    @width = 0
    @height = 0
    @size = 0
    @scale = Const::Scale
    @visible = true
    @enable_input_switch = false
    @run_page = nil
  end
  # セーブデータ作成用アクセス
  def save_data_array
    pg = []
    @pages.each{|page| pg << [page.index, page.skip_label, page.skip_idx]}
    return {x: @x - @move_pos[0], y: @y + @move_pos[1], dir: @dir, scale: @scale, visible: @visible, alpha: @alpha, pages: pg.reverse}
  end
  # イメージの設定
  def images(pis, dir, priority)
    return if pis.empty?
    @images = pis
    @dir = dir
    @sprite.offset_sync = true
    @sprite.center_x = @images[0].width / 2
    @sprite.image = @images[dir - 1]
    @sprite.z = @sprite.z + priority
    @sprite.scale_x = @scale
    @sprite.scale_y = @scale
    @sprite.alpha = @alpha
    @sprite.visible = @visible
  end
  # スプライトの再定義（戦闘終了後用）
  def set_sprite
    @x = @x - @move_pos[0]
    @y = @y + @move_pos[1]
    @sprite = Sprite_Base.new(@x, @y)
    @pages.each{|page|
      if page.page_require
        @current_id = page.id
        @sprite.image.dispose unless @sprite.image.nil?
        page.reload_image
        self.images(page.image, @dir, page.priority)
        break
      end
    }
    @move_pos = [0, 0]
  end
  # ダミースプライトの設定
  def set_dummy_image(width, height)
    @sprite.image = Image.new([[width, 0].max, 8192].min, [[height, 0].max, 8192].min, C_DEFAULT)
    @width = width
    @height = height
    set_sprite_property
  end
  # スプライトプロパティの設定
  def set_sprite_property
    @sprite.offset_sync = true
    @sprite.center_x = @sprite.image.width / 2
  end
  # 更新
  def update
    update_eventpage
    # update_priority
    update_sprites
  end
  # イベントページの更新
  def update_eventpage
    return if @pages.nil?
    @pages.each{|page| page.update}
  end
  # スプライトの更新
  def update_sprites
    update_image
    update_move
    update_alpha
  end
  # イベント画像の更新
  def update_image
    return if @pages.nil?
    @pages.each{|page|
      if page.page_require
        if @current_id != page.id
          @current_id = page.id
          self.images(page.image, page.init_dir, page.priority)
        end
        break
      end
    }
  end
  # 移動の更新
  def update_move
    return if @move_duration.nil?
    if @move_duration[0] == 0
      return
    end
    @move_duration[0] -= 1
    self.sx += @move_duration[1]
    self.sy += @move_duration[2]
  end
  # 透明度の更新
  def update_alpha
    return if @alpha_duration.nil?
    if @alpha_duration[0] == 0
      return
    end
    @alpha_duration[0] -= 1
    @sprite.alpha = @sprite.alpha - @alpha_duration[1]
  end
  # スプライトの描画
  def draw
    @sprite.draw #if @sprite.image != ""
  end
  # 指定した座標への移動アニメーションを開始する
  def move(x, y, duration, dir, abs)
    @move_pos = abs ? [@x - x, y - @y] : [@move_pos[0] + x, @move_pos[1] + y] #再起、セーブ用
    if duration == 0
      trancepose(x, y, dir, abs)
    else
      @move_duration[0] = duration
      if abs
        @move_duration[1] = (@x - x).to_f / duration * -1
        @move_duration[2] = (@y - y).to_f / duration * -1
      else
        @move_duration[1] = x.to_f / duration
        @move_duration[2] = y.to_f / duration
      end
    end
  end
  # 透明度変更アニメーションを開始する
  def alpha(num, duration)
    @alpha = num
    if duration == 0
      @sprite.alpha = num
    else
      @alpha_duration[0] = duration
      @alpha_duration[1] = (@sprite.alpha - num).to_f / duration
    end
  end
  # イベントのx座標を取得
  def x
    @x
  end
  # イベントのx座標を変更
  def x=(x)
    @x = x
  end
  # イベントのy座標を取得
  def y
    @y
  end
  # イベントのy座標を変更
  def y=(y)
    @y = y
  end
  # スプライトのx座標を取得
  def sx
    @sprite.x
  end
  # スプライトのx座標を変更
  def sx=(x)
    @sprite.x = x
    @pages.each{|page|
      page.collisions.each{|collision|
        collision.x = x
      }
    }
  end
  # 初期位置+移動幅のx座標を取得
  def mx
    @x - @move_pos[0]
  end
  # スプライトのx座標を取得
  def sy
    @sprite.y
  end
  # スプライトのy座標を変更
  def sy=(y)
    @sprite.y = y
    @pages.each{|page|
      page.collisions.each{|collision|
        collision.y = y
      }
    }
  end
  # 初期位置+移動幅のy座標を取得
  def my
    @y + @move_pos[1]
  end
  # 指定された座標へ移動
  def trancepose(x, y, dir, abs)
    if abs
      self.sx = x
      self.sy = y
    else
      self.sx += x
      self.sy += y
    end
  end
  # 幅の参照
  def width
    @width
  end
  # 幅の変更
  def width=(width)
    @width = width
  end
  # 高さの参照
  def height
    @height
  end
  # 高さの変更
  def height=(height)
    @height = height
  end
  # その座標が通行可能か？
  def passable?(x, y, mapback)
    return true
  end
  # プレイヤースプライトの設定
  def player=(player)
    @pages.each{|page| page.player = player}
    @player = player
  end
  # ウィンドウの設定
  def windows=(windows)
    @pages.each{|page| page.windows = windows}
  end
  # ウィンドウの設定
  def root_id=(root_id)
    @pages.each{|page| page.root_id = root_id}
  end
  # シーンオブジェクトの関連付け
  def scene=(scene)
    @scene = scene
    @pages.each{|page| page.scene = scene}
  end
  # イメージの動作モードの変更
  def image_mode=(mode)
    @image_mode = mode
  end
  # 入力を要するか？
  def need_input?
    @pages.each{|page| return true if page.running? && page.need_input?}
    return false
  end
  # 入力が許可されているか？
  def enable_input_in_running?
    @pages.each{|page| return false unless page.enable_input_in_running?}
    return true
  end
  # 実行中のイベントページが存在するか？
  def running?
    @pages.each{|page| return true if page.running?}
    return false
  end
  # ページ内条件に一致しているか？
  def page_require?
    @pages.each{|page| return true if page.page_require}
    return false
  end
  # 自動実行のイベントページが存在するか？
  def event_auto?
    @pages.each{|page| return true if page.term == :auto && page.page_require}
    return false
  end
  # イベントから入力されたデータから方向を設定
  def set_direction=(dir)
    @dir = dir
    @sprite.image = @images[dir - 1] rescue nil
  end
  # 初期向き設定
  def init_dir
    @pages.each{|page|
      if page.page_require
        @dir = page.init_dir
        break
      end
    }
  end
  # ロードした場合の状態設定
  def load_init(s,v,a)
    @scale = s
    @visible = v
    @alpha = a
  end
  # 移動中か？
  def moving?
    return @move_duration[0] != 0
  end
  # 透明度変更中か？
  def chg_alpha?
    return @alpha_duration[0] != 0
  end
  # 表示状態
  def visible=(bool)
    @visible = bool
    @sprite.visible = bool
  end
  # 表示状態
  def scale(size, val)
    @size = size
    case size
    when 0
      @sprite.scale_x = Const::Scale
      @sprite.scale_y = Const::Scale
    when 1
      @sprite.scale_x = Const::Scale * 0.57
      @sprite.scale_y = Const::Scale * 0.57
    when 2
      @sprite.scale_x = Const::Scale * 0.35
      @sprite.scale_y = Const::Scale * 0.35
    when 3
      @sprite.scale_x = Const::Scale * val
      @sprite.scale_y = Const::Scale * val
    end
    @scale = @sprite.scale_x
  end
  # 変化中の変数を全て完了状態にする
  def duration_end
    self.sx = @x - @move_pos[0]
    self.sy = @y + @move_pos[1]
    @sprite.alpha = @alpha
    @move_duration = [0, 0, 0, 0]
    @alpha_duration = [0, 0]
  end
  # ====================================================
  # PISに対応するプロパティを定義するメソッド
  # ====================================================
  # # 1方向あたりの画像枚数を取得
  # def num_at_dir
  #   return 8
  # end
  # # 停止(直立状態)画像のインデックスを取得(全方向共通)
  # def standing_index
  #   return 0
  # end
  # # 歩行アニメーションの更新スピード(1更新あたりのフレーム数を指定)
  # def walking_speed
  #   return 12
  # end
  # 解放処理
  def dispose
    @sprite.dispose
    @sprite.vanish
    @pages.each{|page| page.event_dispose}
    @sprite = nil
    return if @images.nil?
    @images.each{|image|
      next if image.nil?
      image.dispose
    }
    @images = nil
  end
  # 初期化
  def image_init
    @sprite = nil
    @pages = nil
    @images = nil
    @id = nil
    @x = nil
    @y = nil
    # @dir = nil
    # @walking = nil
    # @constant_walking = nil
    # @walking_frame = nil
    # @walking_index = nil
    @move_duration = nil
    @priority = nil
    @priority_switch = nil
    @image_mode = nil
    # @enable_face = nil
    @self_switch = nil
    @width = nil
    @height = nil
    # @dir_flg = nil
    @enable_input_switch = nil
    @run_page = nil
  end
end
