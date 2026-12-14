#-----------------------------------------------------
# Spriteset_Map
# マップのスプライト群を管理するオブジェクト。
#-----------------------------------------------------
class Spriteset_Map
  attr_accessor :player
  attr_accessor :enable_input
  attr_accessor :events
  attr_accessor :logo_cutin
  def initialize(map_id)
    @map_id = map_id
    @enable_input = true
    @events = []
    @shake = [0, 0, 0, false] # [0]:duration [1]:X強さ [2]:Y強さ [3]:減衰
    @scroll = [0, 0, 0] # [0]:duration [1]:X移動量 [2]:Y移動量
    @scroll_bk = [0, 0]
    create_background
    @logo_cutin = Sprite_OneLoop.new(0, 0)
    @logo_cutin.z = 109
    @playing_logo_cutin = false
    @player = nil
  end
  # マップ背景の生成
  def create_background
    @background = Spriteset_MapBack.new(@map_id)
  end
  # マップ背景の取得
  def get_background
    return @background
  end
  # イベント移動フラグ
  def e_move_flg(bool)
    @e_move_flg = bool
  end
  # 場所移動フラグ
  def p_move_flg(bool)
    @p_move_flg = bool
  end
  # 更新
  def update
    unless @p_move_flg
  #       process_input unless @e_move_flg
      update_sprites
      update_shake
      update_scroll
      update_events
    end
  end
  # 入力処理
  def process_input
    co = Key.dir8_arr # 入力方向を配列で取得
    if @enable_input
      @player.walking = co == [0, 0] ? false : true
      $player.dir = Key.dir8 if Key.down?(:up) || Key.down?(:down) || Key.down?(:right) || Key.down?(:left)
      @player.face($player.dir) # プレイヤーの向きを入力方向により変更
      x = co[0] * player_walking_speed * trigo_x # 移動速度を考慮した横方向移動量
      y = co[1] * player_walking_speed * trigo_y # 移動速度を考慮した縦方向移動量
    else
      @player.walking = false
      x = 0
      y = 0
    end
    case @background.collision_determine_with_events(@player, @events, x, y, player_walking_speed) # 衝突判定
    when :passable
    when :slide_dx
      y = - player_walking_speed
    when :slide_ux
      y = player_walking_speed
    when :slide_ly
      x = 3.75
    when :slide_ry
      x = player_walking_speed
      y = - player_walking_speed
    when :slide_lx
      x = player_walking_speed + 3.75
      y = - player_walking_speed
    when :slide_dy
      x = 3.75
      y = - player_walking_speed * 3
    when :slide_uy
      x = - 3.75
    when :slide_rx
      x = -  - 3.75
      y = player_walking_speed * 2
    when :slide_uxy
      x = - player_walking_speed * 2
    when :slide_dxy
      x = player_walking_speed * 2
    when :nospace
      @player.walking = false
      x = 0
      y = 0
    end
    $player.x += x
    $player.y -= y
    # p sprintf("x=%d y=%d", $player.x, $player.y) #現在地の座標を表示
    trancefer_sprites_co_by_pxy
  end
  # プレイヤーの座標に合わせスプライトを移動
  def trancefer_sprites_co_by_pxy
    @background.centering_for_player(@player)
    @events.each{|event|
      next if event.nil?
      event.sx = @background.x + event.x
      event.sy = @background.y + event.y
    }
    center = @background.central_range
    if $player.x.between?(center[0], center[1])
      @player.x = center[0] + @background.ox # - foot[0]
    elsif $player.x < center[0]
      @player.x = $player.x + @background.ox # - foot[0]
    else
      @player.x = $player.x - center[1] + Const::AppWidth / 2  + @background.ox#- foot[0]
    end
    if $player.y.between?(center[2], center[3])
      @player.y = center[2] + @background.oy#- foot[1]
    elsif $player.y < center[2]
      @player.y = $player.y + @background.oy#- foot[1]
    else
      @player.y = $player.y - center[3] + Const::AppHeight / 2 + @background.oy#- foot[1]
    end
  end
  # イベントでの移動用
  def event_move(ex, ey, dir, back)
    @player.walking = !back
    unless back # 後退フラグがtrueの場合、向きを変えない
      $player.dir = dir
      @player.face($player.dir) # プレイヤーの向きを入力方向により変更
    end
    x = ex # 移動速度を考慮した横方向移動量
    y = ey # 移動速度を考慮した縦方向移動量
    case @background.collision_determine_with_events(@player, @events, x, y, player_walking_speed) # 衝突判定
    when :passable
    when :slide_dx
      y = - player_walking_speed
    when :slide_ux
      y = player_walking_speed
    when :slide_ly
      x = player_walking_speed + 3.75
    when :slide_ry
      x = player_walking_speed + 3.75
      y = - player_walking_speed + 3.75
    when :slide_lx
      x = player_walking_speed + 3.75
      y = - player_walking_speed + 3.75
    when :slide_dy
      x = - player_walking_speed
      y = - player_walking_speed
    when :slide_uy
      x = - player_walking_speed - 3.75
      y = player_walking_speed
    when :slide_rx
      x = - player_walking_speed + 3.75
      y = player_walking_speed + 3.75
    when :nospace
      @player.walking = false
      x = 0
      y = 0
    end
    $player.x -= x
    $player.y -= y
    trancefer_sprites_co_by_pxy
  end
  # スプライトの更新
  def update_sprites
    @background.update
  end
  # 前回いたマップのルートマップIDが現在のマップと同じならマップロゴカットインを非表示
  def match_root
    return SceneManager.scene.stack_root_id == SceneManager.scene.root_id ? false : true
  end
  # シェイクの更新
  def update_shake
    if @shake[0] == 0
      @shake = [0, 0, 0, false]
      return
    end
    @background.ox = rand(-@shake[1]/2 .. @shake[1]/2) - @scroll_bk[0]
    @background.oy = rand(-@shake[2]/2 .. @shake[2]/2) - @scroll_bk[1]
    @events.each{|event|
      next if event.nil?
      event.sx = @background.ox + event.mx
      event.sy = @background.oy + event.my
    }
    VEffect.balloon_shake(@background.ox, @background.oy)
    # VEffect.effect_shake(@background.ox + @scroll_bk[0], @background.oy + @scroll_bk[1])
    if decay_shake?
      @shake[1] -= @shake[1] / @shake[0]
      @shake[2] -= @shake[2] / @shake[0]
    end
    if @shake[0] == 1
      VEffect.balloon_sync(0, 0)
      # VEffect.effect_shake(0, 0)
      @background.ox = - @scroll_bk[0]
      @background.oy = - @scroll_bk[1]
      @events.each{|event|
        next if event.nil?
        event.sx = @background.ox + event.mx
        event.sy = @background.oy + event.my
      }
    end
    @shake[0] -= 1
  end
  # スクロールの更新
  def update_scroll
    if @scroll[0] == 0
      @scroll = [0, 0, 0]
      return
    end
    @background.ox += @scroll[1]
    @background.oy += @scroll[2]
    @events.each{|event|
      next if event.nil?
      event.sx = @scroll[1] + event.mx
      event.sy = @scroll[2] + event.my
    }
    VEffect.balloon_scroll(@scroll[1], @scroll[2])
    # VEffect.effect_scroll(@scroll[1], @scroll[2])
    if @scroll[0] == 1
      VEffect.balloon_sync(0, 0)
      # VEffect.effect_scroll(0, 0)
    end
    @scroll[0] -= 1
  end
  # イベントのz軸
  def update_events
    if @background.priority_switch
      @events.each{|event|
        next if event.nil?
        event.on_priority
      }
    end
  end
  # 描画
  def draw
    # @player.draw
  end
  # 表示の切り替え
  def visible=(bool)
    @background.visible = bool
    @player.visible = $player.visible
  end
  # プレイヤーの移動速度
  def player_walking_speed
    return Key.down?(:dash) ? 4 : 2 if SceneManager.scene.player_scale? == :small #縮小化時の歩幅変更
    return Key.down?(:dash) ? 8 : 5
  end
  # 横移動速度の基本変換(座標系に対して)
  def trigo_x
    return 1.95
  end
  # 縦移動速度の基本変換(座標系に対して)
  def trigo_y
    return 1
  end
  # 表示偏差x
  def ox
    @background.x
  end
  # 表示偏差y
  def oy
    @background.y
  end
  # 画面シェイクの開始
  def shake(x, y, duration, decay)
    @shake[0] = duration
    @shake[1] = x
    @shake[2] = y
    @shake[3] = decay == 0 ? false : true
  end
  # 画面スクロールの開始
  def scroll(x, y, duration)
    @scroll_bk[0] += x
    @scroll_bk[1] += y
    @scroll[0] = duration
    @scroll[1] = -x.to_f / duration
    @scroll[2] = -y.to_f / duration
  end
  # 画面スクロールのリセット(中央へ戻す)
  def reset_scroll(duration)
    @scroll_bk[0] += @background.ox
    @scroll_bk[1] += @background.oy
    @scroll[0] = duration
    @scroll[1] = - @background.ox.to_f / duration
    @scroll[2] = - @background.oy.to_f / duration
  end
  # 画面のシェイク中か？
  def shaking?
    return @shake[0] != 0
  end
  # 画面シェイクの減衰が有効か
  def decay_shake?
    return @shake[3]
  end
  # 画面のスクロール中か？
  def scrolling?
    return @scroll[0] != 0
  end
  # マップロゴカットインの強制表示のためのアクセサ
  def playing_logo_cutin=(bool)
    @playing_logo_cutin = bool
  end
  # 解放処理
  def dispose
    @logo_cutin.dispose
    @background.dispose
  end
  # イベントの解放処理
  def events_dispose
    @events.each{|event|
      next if event.nil?
      event.dispose
    }
  end
  # イベントの画像の初期化
  def events_image_init
    @events.each{|event|
      next if event.nil?
      event.image_init
    }
    @events = nil
  end
  # イベントインスタンス
  def instance_event(inst)
    @instance_event = inst
  end
end
