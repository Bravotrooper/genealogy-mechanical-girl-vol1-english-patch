#-----------------------------------------------------
# module Audio
# dxrubyのclass Soundを利用して、
# ゲーム内で使用されるBGMや効果音を管理するモジュール。
#-----------------------------------------------------

# dxrubyで扱える音量の最大/最小値
MAX_VOLUME = 255
MIN_VOLUME = 0
DEFAULT_VOLUME = 230

# ゲーム内で表示される音量の最大/最小値
MAX_DVOLUME = 100
MIN_DVOLUME = 0
DEFAULT_DVOLUME = 100

module Audio
  @master_volume = MAX_DVOLUME # マスターボリュームの初期値
  @bgm_volume = MAX_DVOLUME # BGMボリュームの初期値
  @se_volume = MAX_DVOLUME # SEボリュームの初期値
  @bgm_list ={}
  @se_list ={}
  # データの初期化
  def self.init
    @master_volume = MAX_DVOLUME # マスターボリュームの初期値
    @bgm_volume = MAX_DVOLUME # BGMボリュームの初期値
    @se_volume = MAX_DVOLUME # SEボリュームの初期値
    @bgm_list.each{|k, bgm|
      next if bgm.nil?
      bgm.stop
      bgm.dispose
    }
    @bgm_list = {}
    @se_list.each{|k, se|
      next if se.nil?
      se.stop
      se.dispose
    }
    @se_list ={}
    $audio.set_now_play([])
  end
  # ボリュームの設定
  def self.set_init_volume
    @bgm_volume = $system.bgm_volume / 2
    @bgm_volume += 50 if @bgm_volume > 0
    @se_volume = $system.se_volume / 2
    @se_volume += 50 if @se_volume > 0
    @bgm_list.each{|key, bgm| bgm.set_volume(100, 0) if !bgm.nil? && !bgm.disposed?}
    # フェードアウト処理用
    @fade_duration = 0.0
    @set_vlm = 0.0
    @fade_vlm = 0.0
    @fade_bgm_key = nil
  end
  # @master_volumeのrateを取得
  def self.rate_master_volume
    @master_volume.to_f / (MAX_DVOLUME - MIN_DVOLUME).to_f
  end
  # @bgm_volumeのrateを取得
  def self.rate_bgm_volume
    @bgm_volume.to_f / (MAX_DVOLUME - MIN_DVOLUME).to_f
  end
  # @se_volumeのrateを取得
  def self.rate_se_volume
    @se_volume.to_f / (MAX_DVOLUME - MIN_DVOLUME).to_f
  end
  # 引数のrateをdxrubyのボリューム値に適用して返す
  def self.convert_volume_rate(rate)
    rate * MAX_VOLUME
  end
  # 更新（フェードアウト処理用）
  def self.update
    unless @fade_bgm_key.nil?
      if self.bgm_list_has_key?(@fade_bgm_key)
        @set_vlm = @set_vlm - @fade_vlm
        @bgm_list[@fade_bgm_key].fadeout(@set_vlm)
        if @fade_duration > 1
          @fade_duration -= 1
        else
          self.stop_bgm
          @fade_duration = 0.0
          @set_vlm = 0.0
          @fade_vlm = 0.0
          @fade_bgm_key = nil
        end
      end
    end
  end
  # フェード処理をしていないか？
  def self.not_fade?
    return @fade_bgm_key.nil?
  end
  # BGMリストの参照
  def self.bgm_list
    @bgm_list
  end
  # BGMリスト内にkeyはあるか？
  def self.bgm_list_has_key?(key)
    return @bgm_list.has_key?(key)
  end
  # BGMリストへSoundオブジェクトを追加
  def self.add_bgm_list(key, path, private_vlm = DEFAULT_VOLUME)
    return if !key.is_a?(Symbol) || !path.is_a?(String)
    self.delete_bgm(key) if self.bgm_list_has_key?(key)
    @bgm_list[key] = path.empty? ? nil : Sound_Bgm.new(path, private_vlm)
  end
  # BGMリストから再生
  def self.play_bgm_list(key)
    self.stop_bgm
    self.set_init_volume
    return if @bgm_list[key].nil?
    @bgm_list[key].set_volume(DEFAULT_DVOLUME)
    @bgm_list[key].loop_count=(0) if key == :end
    @bgm_list[key].play
    $audio.set_now_play([key, @bgm_list[key].path?])
  end
  # BGMをリストに追加しつつ再生
  def self.play_bgm(key, path, private_vlm = DEFAULT_VOLUME)
    self.add_bgm_list(key, path, private_vlm)
    self.play_bgm_list(key)
  end
  # BGMの停止
  def self.stop_bgm
    @bgm_list.each{|key, bgm| bgm.stop if !bgm.nil?}
    $audio.set_now_play([])
  end
  # BGMのフェードアウト
  def self.fadeout_bgm(key, duration)
    return if @bgm_list[key].nil?
    if duration == 0
      @bgm_list[key].fadeout(0)
    else
      @set_vlm = @bgm_list[key].get_volume
      @fade_vlm = @set_vlm.to_f / duration.to_f / 2.0
      @fade_duration = duration
      @fade_bgm_key = key
    end
  end
  # BGMの消去
  def self.delete_bgm(key)
    self.stop_bgm
    return if @bgm_list[key].nil?
    @bgm_list[key].dispose if @bgm_list[key].instance_of?(Sound_Bgm)
    @bgm_list.delete(key)
  end
  # SEリストの参照
  def self.se_list
    @se_list
  end
  # SEリストへの追加
  def self.add_se_list(key, path, private_vlm = DEFAULT_VOLUME, count)
    if key != :event
      return if @se_list.has_key?(key)
    end
    @sound_se = Sound_SE.new(path, private_vlm, count)
    @se_list[key] = @sound_se
  end
  # SEリストから再生
  def self.play_se_list(key, rate = nil)
    self.stop_se unless self.not_stop_se?(key)
    @se_volume = $system.se_volume / 2
    @se_volume += 50 if @se_volume > 0
    @se_list[key.to_sym].set_volume(DEFAULT_DVOLUME, 0, false, rate)
    @se_list[key.to_sym].play
  end
  # SEをリストに追加しつつ再生
  def self.play_se(key, path, private_vlm = DEFAULT_VOLUME, loop = false)
    self.stop_se
    self.add_se_list(key, path, private_vlm, loop ? -1 : 1)
    self.play_se_list(key)
  end
  # SEの停止
  def self.stop_se
    @se_list.each{|key, se| se.stop unless self.not_stop_se?(key)}
  end
  # 停止しないSE
  def self.not_stop_se?(key)
    return [:me,:heartbeat].include?(key)
  end
  # MEをリストに追加しつつ再生
  def self.play_me(key, path)
    self.stop_me
    self.add_se_list(key, path, DEFAULT_VOLUME, -1)
    self.play_se_list(key)
  end
  # MEの停止
  def self.stop_me
    return unless @se_list.has_key?(:me)
    @se_list[:me].stop
    @se_list[:me].dispose
    @se_list.delete(:me)
  end
  # 直接指定
  def self.play_input(se_id)
    self.play_se_list(se_id)
  end
  # カーソル
  def self.play_cursor
    self.play_se_list(:select)
  end
  # フォントタイプ
  def self.play_type
    self.play_se_list(:type)
  end
  # 心音
  def self.play_heartbeat
    self.play_se_list(:heartbeat)
  end
  # 決定
  def self.play_ok
    self.play_se_list(:ok)
  end
  # キャンセル
  def self.play_cancel
    self.play_se_list(:cancel)
  end
  # ブザー
  def self.play_buzzer
    self.play_se_list(:buzzer)
  end
  # ダメージ
  def self.play_damage
    damege_se = [:damege1, :damege2]
    self.play_se_list(damege_se[rand(2)])
  end
  # コマンド入力
  def self.play_release
    self.play_se_list(:command1)
  end
  # コマンド入力成功
  def self.play_success_release
    self.play_se_list(:success)
  end
  # コマンド入力失敗
  def self.play_miss_release
    self.play_se_list(:miss)
  end
  # 射精
  def self.play_sperm
    self.play_se_list(:sperm1)
  end
  # 勝利
  def self.play_victory
    self.play_se_list(:victory)
  end
  # 敗北
  def self.play_defeat
    self.play_se_list(:defeat)
  end
  # 戦闘BGM
  def self.play_enemy_bgm(id)
    self.play_bgm(:enemy, './data/snd/bgm/' + Data_Enemy.bgm(id) + '.wav')
  end
  # 敗北回想BGM
  def self.play_recollect(id)
    self.play_bgm(:recollect, './data/snd/bgm/recollect.wav')
  end
end
