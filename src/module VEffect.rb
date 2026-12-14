#-----------------------------------------------------
# module VEffect
# 画面のフェードアウト・フェードインを行う
#-----------------------------------------------------
module VEffect
  # 初期化
  def self.init
    @fade_duration = 0
    @fade_mode = :none
    @image = {}
    @image[:black] = Image.new(Const::AppWidth, Const::AppHeight, C_BLACK)
    @image[:white] = Image.new(Const::AppWidth, Const::AppHeight, C_WHITE)
    @image[:hoe]   = Image.new(Const::AppWidth, Const::AppHeight, C_DEFAULT)
    # フェードアウト用スプライト
    @sprite = Sprite_Base.new(0, 0)
    @sprite.z = 105
    @sprite.alpha = 0
    # 色調変化用スプライト
    @sprite_hoe = Sprite_Base.new(0, 0)
    @sprite_hoe.z = 90
    @sprite_hoe.alpha = 0
    @sprite_hoe.image = @image[:hoe]
    @hoe_duration = [255, 0, 0, 0, 0, 0] # [0~3]:各色相の変化幅 [4]:残りフレーム数 [5]:スプライトの透明度
    @changing_hoe_pose = false # 色調変化の一時停止用
    @changing_pic_pose = false # ピクチャ表示の一時停止用
    # フラッシュ用スプライト
    @sprite_flash = Sprite_Base.new(0, 0)
    @sprite_flash.z = 95
    @sprite_flash.alpha = 0
    @sprite_flash.image = @image[:white]
    @flash_duration = 0
    @flash_mx_alpha = 255
    # ローディング画面用スプライト
    id = $system.title_bg if $system.title_bg
    @sprite_loading = Sprite_Pis.new("data/img/menu/loading_" + id.to_s + ".pis", 0, 0)
    @sprite_loading.z = 1000
    @sprite_load_text = Sprite_Base.new(900, Const::AppHeight / 2 - 18)
    @sprite_load_text.image = Image_Message.new(310, Const::AppHeight - @sprite_load_text.y, :orbi)
    @sprite_load_text.image.default_size = 18
    @sprite_load_text.z = @sprite_loading.z + 1
    @on_draw_loading = false
    @loading_cnt = 0
    # ピクチャ表示用スプライト
    @sprite_picture = Sprite_Base.new(0, 0)
    @sprite_picture.z = 100
    @sprite_picture.alpha = 0
    @sprite_picture.x = Const::AppWidth / 2
    @sprite_picture.y = Const::AppHeight / 2
    @sprite_picture.offset_sync = true
    @sprite_picture.angle = 0
    @picture_duration = {duration: 0, opacity: 0}
    @picture_move = {duration: 0, x: @sprite_picture.x, y: @sprite_picture.y}
    @picture_angle = {duration: 0, angle: 0}
    # 戦闘ピクチャ表示用スプライト
    @sprite_b_picture = Sprite_Base.new(0, 0)
    @sprite_b_picture.z = 200
    @sprite_b_picture.alpha = 0
    @sprite_b_picture.x = Const::AppWidth / 2
    @sprite_b_picture.y = Const::AppHeight / 2
    @sprite_b_picture.offset_sync = true
    @sprite_b_picture.angle = 0
    @b_picture_duration = {duration: 0, opacity: 0}
    @b_picture_move = {duration: 0, x: @sprite_b_picture.x, y: @sprite_b_picture.y}
    @b_picture_angle = {duration: 0, angle: 0}
    # エフェクト用スプライト
    @sprite_effect = Sprite_Effect.new(0, 0)
    @sprite_effect.z = 89
    @sprite_effect.x = Const::AppWidth / 2
    @sprite_effect.y = Const::AppHeight / 2
    @sprite_effect.offset_sync = true
    @effect_pose = false # エフェクト一時停止用
    # 天候エフェクト用スプライト
    @sprite_weather = Sprite_Weather.new
    @sprite_weather.z = 91
    # フキダシ画像の画面同期用変数
    @sprites_balloon = []
    @balloon_sx = 0
    @balloon_sy = 0
    @balloon_ox = 0
    @balloon_oy = 0
    @effect_ox = 0
    @effect_oy = 0
    @sync_type = :none
    # セーブデータ用imageセットデータ（セーブデータにImageオブジェクトを含められないため）
    @save_img_sets = {fade: :black, hoe: nil, pic: nil}
  end
  # 更新
  def self.update
    self.process_fade
    self.process_hoe
    self.process_flash
    self.process_picture
    self.process_b_picture
    self.update_balloons
    self.update_loading
    @sprite.update
    @sprite_hoe.update
    @sprite_flash.update
    @sprite_picture.update
    @sprite.draw
    @sprite_hoe.draw unless @changing_hoe_pose
    @sprite_flash.draw
    @sprite_picture.draw unless @changing_pic_pose
    @sprite_b_picture.draw
    @sprite_effect.update unless @effect_pose
    @sprite_weather.update if SceneManager.scene.instance_of?(Scene_Map)
    @extra_spriteset.update if @extra_spriteset && !@extra_rec_flg
  end
  # フェードの処理
  def self.process_fade
    case @fade_mode
    when :out
      @sprite.alpha = [@sprite.alpha + @fade_duration, 0].max
    when :in
      @sprite.alpha = [@sprite.alpha - @fade_duration, 255].min
    when :end
      @fade_mode = :none
    end
    self.stop_fade if (@sprite.alpha <= 0 || @sprite.alpha >= 255) && @fade_mode != :none
  end
  # フェードの停止処理
  def self.stop_fade
    case @fade_mode
    when :out
      @sprite.alpha = 255
    when :in
      @sprite.alpha = 0
    end
    @fade_mode = :end
    @fade_duration = 0
    # @sprite.alpha = [[0, @sprite.alpha].max, 255].min
  end
  # 色調の処理
  def self.process_hoe
    return if @changing_hoe_pose
    if self.changing_hoe?
      color = Array.new(4)
      pipette = @image[:hoe][0, 0]
      pipette.each_index{|index|
        color[index] = [[0, pipette[index] - @hoe_duration[index]].max, 255].min
      }
      @image[:hoe].fill(color)
      @sprite_hoe.alpha = @sprite_hoe.alpha - @hoe_duration[5]
      @hoe_duration[4] = @hoe_duration[4] - 1
    end
  end
  # 色調の処理の一時停止
  def self.pose_process_hoe
    @changing_hoe_pose = true
  end
  # 色調の処理の再開
  def self.restart_process_hoe
    @changing_hoe_pose = false
  end
  # フラッシュの処理
  def self.process_flash
    if self.flashing?
      @flash_duration -= 1
      @sprite_flash.alpha = @flash_rate + @sprite_flash.alpha
      if @sprite_flash.alpha < 0 || @sprite_flash.alpha > @flash_mx_alpha
        @sprite_flash.alpha = [[0, @sprite_flash.alpha].max, @flash_mx_alpha].min
        @flash_rate = - @flash_rate
      end
    else
      @sprite_flash.alpha = 0
      @flash_rate = 0
    end
  end
  # ピクチャの処理
  def self.process_picture
    return if @changing_pic_pose
    # フェードの処理
    if @picture_duration[:duration] == 0
      @sprite_picture.alpha = @picture_duration[:opacity]
    else
      step = (@sprite_picture.alpha - @picture_duration[:opacity]) / @picture_duration[:duration]
      @sprite_picture.alpha = @sprite_picture.alpha - step
      @picture_duration[:duration] -= 1
    end
    # ピクチャ移動の処理
    if @picture_move[:duration] == 0
      @sprite_picture.x = @picture_move[:x]
      @sprite_picture.y = @picture_move[:y]
    else
      step_x = (@sprite_picture.x - @picture_move[:x]) / @picture_move[:duration]
      step_y = (@sprite_picture.y - @picture_move[:y]) / @picture_move[:duration]
      @sprite_picture.x = @sprite_picture.x - step_x
      @sprite_picture.y = @sprite_picture.y - step_y
      @picture_move[:duration] -= 1
    end
    # ピクチャ回転の処理
    if @picture_angle[:duration] == 0
      @sprite_picture.angle = @picture_angle[:angle]
    else
      step = (@sprite_picture.angle - @picture_angle[:angle]) / @picture_angle[:duration]
      @sprite_picture.angle = @sprite_picture.angle - step
      @picture_angle[:duration] -= 1
    end
  end
  # ピクチャの表示処理の一時停止
  def self.pose_process_pic
    @changing_pic_pose = true
  end
  # ピクチャの表示処理の再開
  def self.restart_process_pic
    @changing_pic_pose = false
  end
  # ピクチャの表示フェード中か？
  def self.picture_infade?
    return @picture_duration[:duration] > 0
  end
  # ピクチャの表示中か？
  def self.picture_display?
    return @picture_duration[:opacity] > 0
  end
  # 戦闘ピクチャの処理
  def self.process_b_picture
    # フェードの処理
    if @b_picture_duration[:duration] == 0
      @sprite_b_picture.alpha = @b_picture_duration[:opacity]
    else
      step = (@sprite_b_picture.alpha - @b_picture_duration[:opacity]) / @b_picture_duration[:duration]
      @sprite_b_picture.alpha = @sprite_b_picture.alpha - step
      @b_picture_duration[:duration] -= 1
    end
    # ピクチャ移動の処理
    if @b_picture_move[:duration] == 0
      @sprite_b_picture.x = @b_picture_move[:x]
      @sprite_b_picture.y = @b_picture_move[:y]
    else
      step_x = (@sprite_b_picture.x - @b_picture_move[:x]) / @b_picture_move[:duration]
      step_y = (@sprite_b_picture.y - @b_picture_move[:y]) / @b_picture_move[:duration]
      @sprite_b_picture.x = @sprite_b_picture.x - step_x
      @sprite_b_picture.y = @sprite_b_picture.y - step_y
      @b_picture_move[:duration] -= 1
    end
    # ピクチャ回転の処理
    if @b_picture_angle[:duration] == 0
      @sprite_b_picture.angle = @b_picture_angle[:angle]
    else
      step = (@sprite_b_picture.angle - @b_picture_angle[:angle]) / @b_picture_angle[:duration]
      @sprite_b_picture.angle = @sprite_b_picture.angle - step
      @b_picture_angle[:duration] -= 1
    end
  end
  # 戦闘ピクチャの表示フェード中か？
  def self.b_picture_infade?
    return @b_picture_duration[:duration] > 0
  end
  # 戦闘ピクチャの表示中か？
  def self.b_picture_display?
    return @b_picture_duration[:opacity] > 0
  end
  # エフェクトの画面同期処理(シェイク)
  def self.effect_shake(x, y)
    @sprite_effect.x = @effect_ox + x
    @sprite_effect.y = @effect_oy + y
  end
  # エフェクトの画面同期処理(スクロール)
  def self.effect_scroll(x, y)
    @sprite_effect.x = @sprite_effect.x + x
    @sprite_effect.y = @sprite_effect.y + y
  end
  # フキダシ画像の更新処理
  def self.update_balloons
    sp = []
    @sprites_balloon.each{|sprite|
      if sprite.active?
        case @sync_type
        when :shake
          sprite.x = @balloon_ox + @balloon_sx
          sprite.y = @balloon_oy + @balloon_sy
        when :scroll
          sprite.x = sprite.x + @balloon_sx
          sprite.y = sprite.y + @balloon_sy
        end
        sprite.update
      else
        sprite.dispose
        sprite.vanish
        sp << sprite
      end
    }
    sp.each{|disposed_sprite|
      @sprites_balloon.delete(disposed_sprite)
    }
  end
  # フキダシ画像の画面同期処理(基本処理)
  def self.balloon_sync(x, y)
    @balloon_sx = x
    @balloon_sy = y
  end
  # フキダシ画像の画面同期処理(シェイク)
  def self.balloon_shake(x, y)
    balloon_sync(x, y)
    @sync_type = :shake
  end
  # フキダシ画像の画面同期処理(スクロール)
  def self.balloon_scroll(x, y)
    balloon_sync(x, y)
    @sync_type = :scroll
  end
  # フェードアウトの開始
  def self.fadeout(color, duration)
    return if @fade_mode == :out
    @save_img_sets[:fade] = color #セーブデータ用 色格納
    if duration == 0
      @sprite.image = @image[color]
      @sprite.alpha = 255
      return
    end
    @fade_mode = :out
    @sprite.image = @image[color]
    @fade_duration = 256 / duration.to_f
  end
  # フェードインの開始
  def self.fadein(duration)
    return if @fade_mode == :in
    if duration == 0
      @sprite.alpha = 255
      return
    end
    @fade_mode = :in
    @fade_duration = (256 / duration).to_i
  end
  # 画面色調の変更
  def self.change_hoe(color, depth, duration)
    palette = Const::Palette[color]
    @save_img_sets[:hoe] = palette #セーブデータ用 色格納
    if duration == 0
      @image[:hoe].fill(palette)
      @sprite_hoe.alpha = [[0, depth].max, 255].min
    else
      pipette = @image[:hoe][0, 0]
      pipette.each_index{|index|
        @hoe_duration[index] = (pipette[index] - Const::Palette[color][index]) / duration
      }
      @hoe_duration[4] = duration.to_f
      @hoe_duration[5] = (@sprite_hoe.alpha - depth) / duration.to_f
    end
  end
  # フラッシュの開始
  def self.flash(rate, duration, alpha=255)
    @flash_rate = rate
    @flash_duration = duration
    @flash_mx_alpha = alpha
  end
  # フェードのリセット
  def self.reset_fade_stat
    @fade_mode = :none
    @fade_duration = 0
    @sprite.alpha = 0
  end
  # フェードがリセットされているか？
  def self.reseted_fade?
    return :none == @fade_mode
  end
  # フェードアウト中か？
  def self.in_fadeout?
    return :out == @fade_mode
  end
  # フェードイン中か？
  def self.in_fadein?
    return :in == @fade_mode
  end
  # フェードが終了しているか？
  def self.fin_fade?
    return :end == @fade_mode
  end
  # 色調変化の処理中か？
  def self.changing_hoe?
    return @hoe_duration[4] != 0
  end
  # フラッシュの処理中か？
  def self.flashing?
    return @flash_duration != 0
  end
  # フキダシの処理中か？
  def self.balloons_active?
    @sprites_balloon.each{|sprite| return true if sprite.active?}
    return false
  end
  # ロード画面の表示
  def self.start_draw_loading
    @tips_text = Data_Tips.basic(rand(Data_Tips.number))
    @on_draw_loading = true
  end
  # ロード画面の非表示
  def self.end_draw_loading
    @on_draw_loading = false
  end
  # ロード画面表示中か？
  def self.draw_loading?
    return @on_draw_loading
  end
  # ピクチャのロード
  def self.load_picture(data)
    @save_img_sets[:pic] = data #セーブデータ用 画像id格納
    if @sprite_picture.image.instance_of?(Image)
      @sprite_picture.image.dispose
      @sprite_picture.image = nil
    end
    if data.instance_of?(Image)
      @sprite_picture.image = data
    elsif data.instance_of?(String)
      if data.include?("pis")
        pis = Pis.load(data)
        @sprite_picture.image = pis[0]
      else
        @sprite_picture.image = Image.load(data)
      end
    end
    @sprite_picture.center_x = @sprite_picture.image.width / 2
    @sprite_picture.center_y = @sprite_picture.image.height / 2
  end
  # ピクチャの表示
  def self.show_picture(duration = 0, opacity = 255)
    @picture_duration[:duration] = duration
    @picture_duration[:opacity] = opacity
  end
  # ピクチャの非表示
  def self.hide_picture(duration = 0)
    @picture_duration[:duration] = duration
    @picture_duration[:opacity] = 0
  end
  # ピクチャの位置設定
  def self.move_picture(x, y, duration)
    @picture_move[:duration] = duration
    @picture_move[:x] = x
    @picture_move[:y] = y
  end
  # ピクチャのz軸設定
  def self.z_picture(z)
    @sprite_picture.z = z
  end
  # ピクチャの拡縮設定
  def self.scale_picture(scale)
    @sprite_picture.scale_x = scale * Const::Scale
    @sprite_picture.scale_y = scale * Const::Scale
  end
  # ピクチャの回転設定
  def self.rotate_picture(angle, duration)
    @picture_angle[:duration] = duration
    @picture_angle[:angle] = angle
  end
  # ピクチャの消去
  def self.delete_picture
    return if !@sprite_picture.image.instance_of?(Image)
    @sprite_picture.image.dispose
    @sprite_picture.image = nil
    @sprite_picture.angle = 0
    @sprite_picture.z = 100
    @sprite_picture.center_x = 0
    @sprite_picture.center_y = 0
    @sprite_picture.alpha = 0
    @save_img_sets[:pic] = nil #セーブデータ用 画像id格納データ削除
  end
  # 戦闘ピクチャのロード
  def self.load_b_picture(data)
    if @sprite_b_picture.image.instance_of?(Image)
      @sprite_b_picture.image.dispose
      @sprite_b_picture.image = nil
    end
    if data.instance_of?(Image)
      @sprite_b_picture.image = data
    elsif data.instance_of?(String)
      if data.include?("pis")
        pis = Pis.load(data)
        @sprite_b_picture.image = pis[0]
      else
        @sprite_b_picture.image = Image.load(data)
      end
    end
    @sprite_b_picture.center_x = @sprite_b_picture.image.width / 2
    @sprite_b_picture.center_y = @sprite_b_picture.image.height / 2
  end
  # 戦闘ピクチャの表示
  def self.show_b_picture(duration = 0, opacity = 255)
    @b_picture_duration[:duration] = duration
    @b_picture_duration[:opacity] = opacity
  end
  # 戦闘ピクチャの非表示
  def self.hide_b_picture(duration = 0)
    @b_picture_duration[:duration] = duration
    @b_picture_duration[:opacity] = 0
  end
  # 戦闘ピクチャの位置設定
  def self.move_b_picture(x, y, duration)
    @b_picture_move[:duration] = duration
    @b_picture_move[:x] = x
    @b_picture_move[:y] = y
  end
  # 戦闘ピクチャのz軸設定
  def self.z_b_picture(z)
    @sprite_b_picture.z = z
  end
  # 戦闘ピクチャの回転設定
  def self.rotate_b_picture(angle, duration)
    @b_picture_angle[:duration] = duration
    @b_picture_angle[:angle] = angle
  end
  # 戦闘ピクチャの消去
  def self.delete_b_picture
    return if !@sprite_b_picture.image.instance_of?(Image)
    @sprite_b_picture.image.dispose
    @sprite_b_picture.image = nil
    @sprite_b_picture.angle = 0
    @sprite_b_picture.z = 200
    @sprite_b_picture.center_x = 0
    @sprite_b_picture.center_y = 0
  end
  # バルーンの表示
  def self.show_balloon(id, x, y, length = :normal, lr = 0)
    @sprites_balloon << Sprite_Balloon.new(id, x, y, length, lr)
    @balloon_ox = x
    @balloon_oy = y
    @sync_type = :none
  end
  # エフェクトの表示
  def self.uprise_effect(symbol, x, y, scale, angle, times, hls=[0,0,0], alpha=255)
    self.clear_effect
    @sprite_effect.set_effect(symbol, x, y, scale, angle, times, hls, alpha)
    @save_set_effect = [symbol, x, y, scale, angle, times, hls, alpha]
    @effect_ox = x
    @effect_oy = y
  end
  # エフェクトの一時停止
  def self.pose_effect
    @effect_pose = true
  end
  # エフェクトの一時停止終了
  def self.pose_effect_end
    @effect_pose = false
  end
  # エフェクトの強制停止
  def self.clear_effect
    @sprite_effect.clear_instances
  end
  # エフェクトの保持情報の削除
  def self.delete_save_set_effect
    @save_set_effect = nil
  end
  # 天候エフェクトの表示
  def self.uprise_weather(symbol)
    # 天候に変化が無い場合は何もしない
    unless self.now_weather_chk(symbol)
      @sprite_weather.clear_instances
      #晴れの場合は天候エフェクトを削除して終了
      @sprite_weather.set_effect(symbol) unless symbol == :fine
    end
  end
  # 設定される天候と今の天候に変化が無いか
  def self.now_weather_chk(symbol)
    @sprite_weather.now_weather? == symbol
  end
  # ローディング画面の更新
  def self.update_loading
    if @on_draw_loading
      @sprite_loading.update
      @sprite_loading.draw
      case @loading_cnt
      when 0
        @sprite_load_text.image.clear
        @sprite_load_text.image.line(0, 19, 310, 19, C_BLACK)
        @sprite_load_text.image.draw_text(0, 0, "\\C[1]now loading.", nil, :orbi)
      when 1
        @sprite_load_text.image.clear
        @sprite_load_text.image.line(0, 19, 310, 19, C_BLACK)
        @sprite_load_text.image.draw_text(0, 0, "\\C[1]now loading..", nil, :orbi)
      when 2
        @sprite_load_text.image.clear
        @sprite_load_text.image.line(0, 19, 310, 19, C_BLACK)
        @sprite_load_text.image.draw_text(0, 0, "\\C[1]now loading...", nil, :orbi)
      end
      @sprite_load_text.image.draw_text(0, 38, @tips_text, nil, :mplus)
      @loading_cnt += 1
      @loading_cnt = 0 if @loading_cnt > 2
      @sprite_load_text.draw
    end
  end
  # エフェクトの表示中か？
  def self.in_effect?
    @sprite_effect.active?
  end
  # エクストライベントの開始
  def self.extra_event(id)
    case Data_Extra.system(id)
    when :cg
      @extra_spriteset = Spriteset_ExtraEnemy.new(Data_Extra.id(id), [])
    when :rec
      @extra_spriteset = Spriteset_Enemy.new(Data_Extra.id(id), [])
    end
  end
  # エクストラ回想へ移行
  def self.extra_recollect
    SceneManager.map_to(Scene_Recollect, :none, @extra_spriteset)
  end
  # エクストラ回想開始処理
  #　VEffectとScene_Recollectの二重で回してしまうのを抑制
  # Scene_Recollectへの移行が完了してから抑制するため別メソッド
  def self.extra_recollect_start
    @extra_rec_flg = true
  end
  # エクストラ回想開始処理フラグOFF
  def self.extra_recollect_flg_off
    @extra_rec_flg = false
  end
  # エクストライベントでの表情変化
  def self.extra_face(num)
    return if @extra_spriteset.nil?
    @extra_spriteset.expression = num - 1
  end
  # エクストライベントでの着脱変化
  def self.extra_wear(num)
    @extra_spriteset.wear = num
  end
  # エクストライベントの終了
  def self.extra_event_end
    return if @extra_spriteset.nil?
    @extra_spriteset.dispose
    @extra_spriteset = nil
    @extra_rec_flg = false
  end
  # エクストライベントの表示中か？
  def self.in_extra_event?
    !@extra_spriteset.nil?
  end
  # 状態データへのアクセス
  def self.save_data
    self.create_save_data
    return @save_data
  end
  # 状態データを保存
  def self.create_save_data
    @save_data = [
      @fade_duration,
      @fade_mode,
      @sprite.alpha,
      @sprite_hoe.alpha,
      @hoe_duration,
      @sprite_flash.alpha,
      @flash_duration,
      @flash_mx_alpha,
      @sprite_picture.z,
      @sprite_picture.alpha,
      @sprite_picture.x,
      @sprite_picture.y,
      @sprite_picture.angle,
      @picture_duration,
      @picture_move,
      @picture_angle,
      @sprite_effect.x,
      @sprite_effect.y,
      @save_img_sets,
      @save_set_effect
    ]
  end
  # セーブデータの状態データを反映
  def self.load_data=(data)
    return if data.nil?
    @fade_duration = data[0]
    @fade_mode = data[1]
    @sprite.alpha = data[2]
    @sprite_hoe.alpha = data[3]
    @hoe_duration = data[4]
    @sprite_flash.alpha = data[5]
    @flash_duration = data[6]
    @flash_mx_alpha = data[7]
    @sprite_picture.z = data[8]
    @sprite_picture.alpha = data[9]
    @sprite_picture.x = data[10]
    @sprite_picture.y = data[11]
    @sprite_picture.angle = data[12]
    @picture_duration = data[13]
    @picture_move = data[14]
    @picture_angle = data[15]
    @sprite_effect.x = data[16]
    @sprite_effect.y = data[17]
    @save_img_sets = data[18]
    @sprite.image = @image[@save_img_sets[:fade]]
    if @save_img_sets[:hoe]
      @image[:hoe].fill(@save_img_sets[:hoe])
    end
    if @save_img_sets[:pic]
      if @save_img_sets[:pic].include?("pis")
        pis = Pis.load(@save_img_sets[:pic])
        @sprite_picture.image = pis[0]
      else
        @sprite_picture.image = Image.load(@save_img_sets[:pic])
      end
      @sprite_picture.center_x = @sprite_picture.image.width / 2
      @sprite_picture.center_y = @sprite_picture.image.height / 2
    end
    if !data[19].nil?
      self.uprise_effect(data[19][0],@sprite_effect.x,@sprite_effect.y,data[19][3],data[19][4],data[19][5],data[19][6],data[19][7])
    end
  end
end
