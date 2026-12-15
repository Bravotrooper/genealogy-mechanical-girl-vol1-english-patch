#-----------------------------------------------------
# Game_Player
# プレイヤーを管理するオブジェクトクラス。
# プレイヤーの画像データや座標データ、持ち物などを
# $playerに読み込ませて使用する。
#-----------------------------------------------------

class Game_Player < Actor
  PLAYER_NAME = 'Boy'
  LIMIT_MEP = 255
  # 定数
  INIT_POS = {map: 1, x: 50, y: 50}    # プレイヤーの初期位置
  attr_reader   :init_pos
  attr_reader   :save_pos
  attr_accessor :menu_disabled            # メニュー禁止
  attr_accessor :map_id
  attr_accessor :x
  attr_accessor :y
  attr_accessor :dir
  attr_accessor :visible
  attr_accessor :place
  attr_accessor :victory_count
  attr_accessor :defeat_count
  attr_accessor :trophy
  attr_accessor :chapter                  # 現在のチャプター
  attr_accessor :game_clear               # ゲームクリア
  # 初期化
  def initialize
    super()
    @name = PLAYER_NAME
    @init_pos = INIT_POS
    @save_pos = INIT_POS
    @menu_disabled = false
    # マップ上で使用されるインスタンス
    @map_id = @save_pos[:map]
    @x = @save_pos[:x]
    @y = @save_pos[:y]
    @dir = 1
    @visible = true
    @place = ""
    @peak_level = 1
    @victory_count = 0 #勝利回数
    @defeat_count = 0 #敗北回数
    @trophy = [] #取得した称号
    @equip_plugin = [nil, nil, nil, nil, nil, nil] # 装備中のプラグイン
    @chapter = 0
    @game_clear = false #ゲームクリア
    init_stats
    recovery_hp
    recovery_sp
    recovery_ep
    reset_timelap
  end
  # セーブ前の処理
  def on_before_save
    @save_pos = {map: $player.map_id, x: $player.x, y: $player.y, dir: $player.dir}
    @frames_on_save = @frame_count
  end
  # ロード後の処理
  def on_after_load
    @frame_count = @frames_on_save
  end
  # プレイ時間のリセット
  def reset_timelap
    @frame_count = 0
  end
  # プレイ時間の更新
  def update_timelap
    @frame_count += 1
  end
  # プレイ時間を文字列で取得
  def playtime_s
    time_s = @frame_count / Const::AppFps
    hour = time_s / (60 ** 2)
    min = time_s % (60 ** 2) / 60
    sec = time_s % 60
    sprintf("%02d:%02d:%02d", hour, min, sec)
  end
  # 名前の変更
  def chg_name(name)
    @name = name
  end
  # パラメータ補正値の初期化
  def clear_gains
    super
    @gain[:mep] = 0
  end
  # プラグインパラメータ補正値の初期化
  def clear_plugin_gains
    super
    @plugin_gain[:mep] = 0
  end
  # 各パラメータの基礎値を配列で取得
  def params_base
    super << mep_base
  end
  # 指定されたキーの基礎値を取得
  def base_key(key)
    return key == :mep ? mep_base : super
  end
  # プレイヤーステータスの初期設定
  def init_stats
    remove_all_debuff
    remove_all_state
    refresh_params
    refresh_plugin_buffs
    refresh_plugin_skills
    recovery_hp
    recovery_sp
    recovery_ep
    # learning_with_level_up
  end
  # 次のレベルに必要な経験値を取得
  def next_level_exp
    ExpTable.exp_next_level(@level)
  end
  # 次のレベルに必要な経験値の不足分を算出
  def exp_shortfall
    ExpTable.exp_next_level(@level) - @exp
  end
  # 経験値増加
  def set_exp(value)
    return if @level >= LIMIT_LEVEL
    @exp += value
    (ExpTable.level_from_exp(@exp) - @level).times{process_level_up}
  end
  # レベルを直接指定(ゲーム内調整用)
  def level=(value)
    value = [[value, 1].max, @peak_level].min
    case value <=> @level
    when 1
      (value - @level).times{
        process_level_up
        @exp = ExpTable.exp_next_level(@level)
      }
    when 0
      return
    when -1
      (@level - value).times{ process_level_down }
    end
  end
  # EPダメージ
  # 正：減少、負：増加
  def damage_ep(val = 0)
    @ep = [[@ep - val, 0].max, mep].min
  end
  # 増減値を考慮したEP最大値
  def mep
    [[@mep + @gain[:mep] + @plugin_gain[:mep], LIMIT_MEP].min, 0].max
  end
  # EP最大値の基礎値
  def mep_base
    @mep
  end
  # EPの全回復
  def recovery_ep
    @ep = mep
  end
  # レベルアップの処理
  def process_level_up
    return if @level >= LIMIT_LEVEL
    @level += 1
    @peak_level = [[@level, 1].max, LIMIT_LEVEL].min
    refresh_params
    learning_with_level_up
  end
  # レベルダウンの処理
  def process_level_down
    return if @level <= 1
    @level -= 1
    @exp = ExpTable.exp_next_level(@level - 1)
    refresh_params
    forget_with_level_down
  end
  # ステートを付加
  # 付加に成功した時にはステートオブジェクトを、失敗したときにはnilを返す
  # rateには確率[%]をIntegerで渡す
  def add_state(id, rate = 100)
    return nil if state?(id) if !Data_State.duplication(id)
    @equip_plugin.each{|plugin|
      next if plugin.nil?
      resists = Data_Plugin.resistance(plugin)
      next if resists == []
      resists.each{|resist|
        rate = (rate * (100 - resist[1])) / 100 if id == resist[0]
      }
    }
    if rand(100) < rate
      item = Item_State.new(id)
      return nil if states.count{|state| state.icon == id } >= 3
      give(item)
      return item
    else
      return nil
    end
  end
  # パラメータのリフレッシュ
  def refresh_params
    @mhp = 100
    @msp = 0
    @mep = 0
    @tec = 0
    @mnd = 0
    @agi = 0
    @luk = 0
    @atk = 0
    @dfn = 0
  end
  # スキルの取得(レベルアップ用)
  def learning_with_level_up
    @obtainskill_id = []
    ExpTable.skill(@level).each{|skill_id|
      @obtainskill_id << skill_id
      learn_skill(skill_id)
    }
  end
  # 取得したスキルのIDの取得(レベルアップ用)
  def obtainskill_id
    return @obtainskill_id
  end
  # スキルを除去(レベルダウン用)
  def forget_with_level_down
    ExpTable.skill(@level).each{|skill_id| forget_skill(skill_id)}
  end
  # 服装の変更
  def change_costume(index)
    @costume = index
  end
  # 服を着る
  def wear
    change_costume(0)
  end
  # 裸になる
  def naked
    change_costume(1)
  end
  # 首輪をつける
  def choked
    change_costume(2)
  end
  # プラグインによるスキル習得
  def refresh_plugin_skills
    @equip_plugin.each{|plugin|
      learn_skill(Data_Plugin.skill(plugin)) if !plugin.nil? && !Data_Plugin.skill(plugin).nil?
    }
  end
  # ==============================================
  # アイテムオブジェクトの取得系
  # ==============================================
  def basic(klass)
    @items = []
    FileUtils.mkdir_p($game_directory + "/save/temp") unless FileTest.exist?($game_directory + "/save/temp")
    ext = "item" if klass == Item_Use || klass.instance_of?(Item_Use)
    ext = "plugin" if klass == Item_Plugin || klass.instance_of?(Item_Plugin)
    ext = "skill" if klass == Item_Skill || klass.instance_of?(Item_Skill)
    ext = "state" if klass == Item_State || klass.instance_of?(Item_State)
    ext = "debuff" if klass == Item_Debuff || klass.instance_of?(Item_Debuff)
    ext = "mission" if klass == Item_Mission || klass.instance_of?(Item_Mission)
    if FileTest.exist?($game_directory + "/save/temp/" + ext)
      f = open($game_directory + "/save/temp/" + ext)
      @items = Marshal.load(f) rescue []
      f.close
    end
  end
  # アイテムの参照
  def items
    basic(Item_Use)
    return @items
  end
  # プラグインの参照
  def plugins
    basic(Item_Plugin)
    return @items
  end
  # スキルの参照
  def skills
    basic(Item_Skill)
    return @items
  end
  # ステートの参照
  def states
    basic(Item_State)
    return @items
  end
  # デバフの参照
  def debuffs
    basic(Item_Debuff)
    return @items
  end
  # サブミッションの参照
  def sub_mission
    basic(Item_Mission)
    return @items
  end
  # ==============================================
  # アイテムオブジェクト操作
  # ==============================================
  # ----------------------------------------------
  # 統括
  # ----------------------------------------------
  # アイテムオブジェクトを与える
  def give(item)
    return if item.nil?
    item.subject = self
    if item.instance_of?(Item_Use)
      ext = "item"
      @archive_items[:item] << item.id
      @archive_items[:item].uniq!
      @archive_items[:item].sort!
    end
    if item.instance_of?(Item_Plugin)
      ext = "plugin"
      @archive_items[:plugin] << item.id
      @archive_items[:plugin].uniq!
      @archive_items[:plugin].sort!
    end
    ext = "skill" if item.instance_of?(Item_Skill)
    ext = "state" if item.instance_of?(Item_State)
    ext = "debuff" if item.instance_of?(Item_Debuff)
    ext = "mission" if item.instance_of?(Item_Mission)
    basic(item)
    File.open($game_directory + "/save/temp/" + ext, "wb") do |file|
      @items << item
      Marshal.dump(@items, file)
    end
    @items = []
    refresh_buffs
  end
  # クラスとIDに対応したアイテムオブジェクトを破棄する
  def throw_away(klass, id)
    basic(klass)
    @items.delete_if{|item| item.id == id}
    ext = "item" if klass == Item_Use || klass.instance_of?(Item_Use)
    ext = "plugin" if klass == Item_Plugin || klass.instance_of?(Item_Plugin)
    ext = "skill" if klass == Item_Skill || klass.instance_of?(Item_Skill)
    ext = "state" if klass == Item_State || klass.instance_of?(Item_State)
    ext = "debuff" if klass == Item_Debuff || klass.instance_of?(Item_Debuff)
    ext = "mission" if klass == Item_Mission || klass.instance_of?(Item_Mission)
    File.open($game_directory + "/save/temp/" + ext, "wb") do |file|
      Marshal.dump(@items, file)
    end
    @items = []
  end
  # クラスとIDに対応したアイテムオブジェクトを破棄する
  def throw_away_num(klass, id, num)
    idx = 0
    delete_num = 0
    basic(klass)
    @items.each{|item|
      if item.id == id
        @items.slice!(idx)
        delete_num += 1
      end
      break if delete_num >= num
      idx += 1
    }
    ext = "item" if klass == Item_Use || klass.instance_of?(Item_Use)
    ext = "plugin" if klass == Item_Plugin || klass.instance_of?(Item_Plugin)
    ext = "skill" if klass == Item_Skill || klass.instance_of?(Item_Skill)
    ext = "state" if klass == Item_State || klass.instance_of?(Item_State)
    ext = "debuff" if klass == Item_Debuff || klass.instance_of?(Item_Debuff)
    ext = "mission" if klass == Item_Mission || klass.instance_of?(Item_Mission)
    File.open($game_directory + "/save/temp/" + ext, "wb") do |file|
      Marshal.dump(@items, file)
    end
    @items = []
  end
  # クラスとIDに対応したアイテムオブジェクトを持っているか？
  def have?(klass, id)
    basic(klass)
    @items.each{|item| return true if item.id == id}
    return false
  end
  # クラスとIDに対応したアイテムオブジェクトをいくつ持っているか？
  def have_cnt?(klass, id)
    basic(klass)
    item_cnt = 0
    @items.each{|item| item_cnt += 1 if item.id == id}
    return item_cnt
  end
  # 取得アイテムによる称号の追加
  def set_trophy(klass)
    sym = :item if klass == Item_Use || klass.instance_of?(Item_Use)
    sym = :plugin if klass == Item_Plugin || klass.instance_of?(Item_Plugin)
    @archive_items[sym]
    case sym
    when :item
      @trophy << 47 if (Data_Item.first_get_item_id & @archive_items[sym]) == Data_Item.first_get_item_id
      @trophy << 87 if (Data_Item.second_get_item_id & @archive_items[sym]) == Data_Item.second_get_item_id
    when :plugin
      @trophy << 48 if (Data_Plugin.first_get_item_id & @archive_items[sym]) == Data_Plugin.first_get_item_id
      @trophy << 88 if (Data_Plugin.second_get_item_id & @archive_items[sym]) == Data_Plugin.second_get_item_id
    end
  end
  # アイテムを消費する
  def consume_item(id, num)
    dinner = nil
    basic(Item_Use)
    num.times{
      @items.each{|item|
        if item.id == id
          dinner = item
          break
        end
      }
      @items.delete(dinner)
    }
    File.open($game_directory + "/save/temp/item", "wb") do |file|
      Marshal.dump(@items, file)
    end
    @items = []
  end
  # プラグインを消費する
  def consume_plugin(id)
    dinner = nil
    basic(Item_Plugin)
    @items.each{|item|
      if item.instance_of?(Item_Plugin) && item.id == id
        dinner = item
        break
      end
    }
    @items.delete(dinner)
    File.open($game_directory + "/save/temp/plugin", "wb") do |file|
      Marshal.dump(@items, file)
    end
    @items = []
  end
  # ステートの経過ターン数を保存
  def turn_state(state)
    basic(Item_State)
    @items.reject!{|item| item.id == state.id}
    @items << state
    File.open($game_directory + "/save/temp/state", "wb") do |file|
      Marshal.dump(@items, file)
    end
    @items = []
  end
  # ステートの除去
  # 除去不可能なステートは対象外
  def remove_state(id)
    success = nil
    basic(Item_State)
    @items.reject!{|item|
      if item.id == id
        success = item.id
        next true
      end
      next false
    }
    File.open($game_directory + "/save/temp/state", "wb") do |file|
      Marshal.dump(@items, file)
    end
    @items = []
    return success
  end
  # 付与されたステートを全て除去
  def remove_all_state
    return unless FileTest.exist?("save/temp")
    @items = []
    File.open($game_directory + "/save/temp/state", "wb") do |file|
      Marshal.dump(@items, file)
    end
    @items = []
  end
  # デバフの経過ターン数を保存
  def turn_debuff(debuff)
    basic(Item_Debuff)
    @items.reject!{|item| item.id == debuff.id}
    @items << debuff
    File.open($game_directory + "/save/temp/debuff", "wb") do |file|
      Marshal.dump(@items, file)
    end
    @items = []
  end
  # IDで指定されたデバフの除去
  # 除去不可能なデバフは対象外
  # 除去に成功したらtrueを、失敗したらfalseを返す
  def remove_debuff(id)
    basic(Item_Debuff)
    success = @items.reject!{|item|
      if item.id == id
        if item.removable?
          true
        end
      else
        false
      end
    }
    File.open($game_directory + "/save/temp/debuff", "wb") do |file|
      Marshal.dump(@items, file)
    end
    @items = []
    return success.nil?
  end
  # 付与されたデバフを全て除去
  def remove_all_debuff
    @items = []
    return unless FileTest.exist?("save/temp")
    File.open($game_directory + "/save/temp/debuff", "wb") do |file|
      Marshal.dump(@items, file)
    end
    refresh_buffs
    @items = []
  end
  # 持っているパンツをIDと個数の二次元配列で返す
  def pants_list
    arr = []
    article = @pants_collection.uniq
    article.each{|id| arr << [id, @pants_collection.count(id)]}
    return arr.sort
  end
end
