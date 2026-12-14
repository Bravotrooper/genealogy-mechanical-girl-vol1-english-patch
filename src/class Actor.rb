#-----------------------------------------------------
# class Actor
# ゲームの登場人物(味方・敵)の基本となるオブジェクトクラス
# 各パラメータの管理や持ち物の管理を行う
# 2019.06.09 レベルの廃止、常にLv.1に
#-----------------------------------------------------

class Actor
  # 公開インスタンス変数
  attr_reader   :name
  attr_accessor :exp
  attr_accessor :gain
  attr_accessor :plugin_gain
  # 定数
  # ゲーム仕様上の上限値に当たる
  LIMIT_LEVEL = 50 # 体験版=Lv15 前編=Lv50
  LIMIT_MHP = 999
  LIMIT_MSP = 255
  LIMIT_TEC = 255
  LIMIT_MND = 255
  LIMIT_AGI = 255
  LIMIT_LUK = 255
  LIMIT_ATK = 255
  LIMIT_DFN = 255

  # 初期化
  def initialize
    @name = ''
    @level = 1 #レベル
    @exp = 0  #経験値の現在値
    @mhp = 1  #HP最大値（最大4桁）
    @hp  = 1  #HP現在値
    @msp = 1  #SP最大値（最大3桁）
    @sp  = 1  #SP現在値
    @tec = 1  #性技攻撃力（最大3桁）
    @mnd = 1  #性技耐久力（最大3桁）
    @agi = 1  #敏捷性（最大3桁）
    @luk = 1  #運（最大3桁）
    @atk = 1  #攻撃力（最大3桁） 前編未実装
    @dfn = 1  #防御力（最大3桁） 前編未実装
    @hla_val = {h: 1, l: 1, a: 1} #HLA値
    @weak = 0  #弱点部位
    # オブジェクトが有するアイテム(アイテム・スキル・状態異常・バフ)
    @items = []
    # 特殊能力値
    # 装備等によって永続的に付与された能力値
    clear_gains
    clear_plugin_gains
  end
  # パラメータ補正値の初期化
  def clear_gains
    @gain = {mhp: 0, msp: 0, tec: 0, mnd: 0, agi: 0, luk: 0, atk: 0, dfn: 0, h: 0, l: 0, a: 0}
  end
  # プラグインによるパラメータ補正値の初期化
  def clear_plugin_gains
    @plugin_gain = {mhp: 0, msp: 0, tec: 0, mnd: 0, agi: 0, luk: 0, atk: 0, dfn: 0, h: 0, l: 0, a: 0}
  end
  # 各パラメータを配列で取得
  def params
    [level, mhp, hp, msp, sp, tec, mnd, agi, luk, atk, dfn, hla_val]
  end
  # 各パラメータの基礎値を配列で取得
  def params_base
    [level, mhp_base, hp, msp_base, sp, tec_base, mnd_base, agi_base, luk_base, atk_base, dfn_base, hla_base]
  end
  # 指定されたキーの基礎値を取得
  def base_key(key)
    case key
    when :mhp
      return mhp_base
    when :msp
      return msp_base
    when :tec
      return tec_base
    when :mnd
      return mnd_base
    when :agi
      return agi_base
    when :luk
      return luk_base
    when :atk
      return atk_base
    when :dfn
      return dfn_base
    when :hla
      return hla_base
    when :h
      return hla_base[:h]
    when :l
      return hla_base[:l]
    when :a
      return hla_base[:a]
    else
      return 0
    end
  end
  # レベルの参照
  def level
    @level
  end
  # レベルをvalueだけ上昇させる
  def level_up=(value)
    @level = [[@level + value, 1].max, LIMIT_LEVEL].min
  end
  # レベルを直接変更
  def level=(value)
    @level = [[value, 1].max, LIMIT_LEVEL].min
  end
  # バフによる補正値をリフレッシュ
  def refresh_buffs
    clear_gains
    # 特殊能力値を初期化
    buffs.each{|buff| buff.affect_base_param}
  end
  # プラグインによる補正値をリフレッシュ
  def refresh_plugin_buffs
    clear_plugin_gains
    # プラグイン能力値を初期化
    @equip_plugin.each{|equip|
      plugins.each{|plugin|
        if equip == plugin.id
          plugin.effect_base_param
          break
        end
      }
    }
  end
  # 増減値を考慮したHP最大値
  def mhp
    [[mhp_base + @gain[:mhp] + @plugin_gain[:mhp], LIMIT_MHP].min, 0].max
  end
  # HP最大値の基礎値
  def mhp_base
    @mhp
  end
  # MHPの上限値を取得
  def limit_mhp
    return LIMIT_MHP
  end
  # HPを取得
  def hp
    @hp
  end
  # HPダメージ
  # 正：減少、負：増加
  def damage_hp(val = 0)
    @hp = [[@hp - val, 0].max, mhp].min
  end
  # HPダメージメッセージ
  def message_damage_hp(val = 0)
    case val <=> 0
    when -1
      return sprintf(Vocab::ActorRecovery, @name, 'ORG', val)
    when 0
      return sprintf(Vocab::ActorNoDamage, @name)
    when 1
      return sprintf(Vocab::ActorDamage, @name, val)
    end
  end
  # 増減値を考慮したSP最大値
  def msp
    [[@msp + @gain[:msp] + @plugin_gain[:msp], LIMIT_MSP].min, 0].max
  end
  # SP最大値の基礎値
  def msp_base
    @msp
  end
  # MSPの上限値を取得
  def limit_msp
    return LIMIT_MSP
  end
  # SPを取得
  def sp
    @sp
  end
  # SPダメージ
  # 正：減少、負：増加
  def damage_sp(val = 0)
    @sp = [[@sp - val, 0].max, msp].min
  end
  # SPダメージメッセージ
  def message_damage_sp(val = 0)
    case val <=> 0
    when -1
      return sprintf(Vocab::ArmorRecovery, @name, val)
    when 0
      return sprintf(Vocab::ArmorNoDamage, @name)
    when 1
      return sprintf(Vocab::ArmorDamage, @name, val)
    end
  end
  # 増減値を考慮したTEC値
  def tec
    [[tec_base + @gain[:tec] + @plugin_gain[:tec], LIMIT_TEC].min, 0].max
  end
  # TECの上限値を取得
  def limit_tec
    return LIMIT_TEC
  end
  # TEC値の基礎値
  def tec_base
    @tec
  end
  # 増減値を考慮したMND値
  def mnd
    [[mnd_base + @gain[:mnd] + @plugin_gain[:mnd], LIMIT_MND].min, 0].max
  end
  # MNDの上限値を取得
  def limit_mnd
    return LIMIT_MND
  end
  # MND値の基礎値
  def mnd_base
    @mnd
  end
  # 増減値を考慮したAGI値
  def agi
    [[agi_base + @gain[:agi] + @plugin_gain[:agi], LIMIT_AGI].min, 0].max
  end
  # AGIの上限値を取得
  def limit_agi
    return LIMIT_AGI
  end
  # AGI値の基礎値
  def agi_base
    @agi
  end
  # 増減値を考慮したTEC値
  def luk
    [[luk_base + @gain[:luk] + @plugin_gain[:luk], LIMIT_LUK].min, 0].max
  end
  # LUKの上限値を取得
  def limit_luk
    return LIMIT_LUK
  end
  # LUK値の基礎値
  def luk_base
    @luk
  end
  # 増減値を考慮したATK値
  def atk
    [[atk_base + @gain[:atk] + @plugin_gain[:atk], LIMIT_ATK].min, 0].max
  end
  # ATKの上限値を取得
  def limit_atk
    return LIMIT_ATK
  end
  # ATK値の基礎値
  def atk_base
    @atk
  end
  # 増減値を考慮したdfn値
  def dfn
    [[dfn_base + @gain[:dfn] + @plugin_gain[:dfn], LIMIT_DFN].min, 0].max
  end
  # DFNの上限値を取得
  def limit_dfn
    return LIMIT_DFN
  end
  # DFN値の基礎値
  def dfn_base
    @dfn
  end
  # HLA値
  def hla_val
    return {h: [@hla_val[:h] + @gain[:h] + @plugin_gain[:h], 1].max, l: [@hla_val[:l] + @gain[:l] + @plugin_gain[:l], 1].max, a: [@hla_val[:a] + @gain[:a] + @plugin_gain[:a], 1].max}
  end
  # HLAの基礎値を取得
  def hla_base
    @hla_val
  end
  # HLA重心の偏角を取得
  def hla_gradec
    h = hla_val[:h]
    l = hla_val[:l]
    a = hla_val[:a]
    return Math.atan2(2 * h - l - a, (l - a) * Math.sqrt(3))
  end
  # アクターのHLAバランスから、総合的なタイプを配列で取得する
  def hla_type
    type = []
    vmax = hla_val.values.max
    return hla_val.select{|k,v| v == vmax}.keys
  end
  # 指定されたキーのタイプが弱点か？
  def weak_type?(hla_key)
    return !hla_type.include?(hla_key)
  end
  # 弱点部位
  def weak
    return @weak
  end
  # ==============================================
  # アイテムオブジェクトの取得系
  # ==============================================
  # アイテムオブジェクトの全参照
  def have
    @items
  end
  # アイテムの参照
  def items
    return @items.select{|item| item.instance_of?(Item_Use)}
  end
  # プラグインの参照
  def plugins
    return @items.select{|item| item.instance_of?(Item_Plugin)}
  end
  # スキルの参照
  def skills
    return @items.select{|item| item.instance_of?(Item_Skill)}
  end
  # 封印されたスキルの参照
  def sealed_skills
    sealing_id = []
    states.each{|states|
      states.buffs.each{|buff|
        sealing_id.push(buff.sealed_skill_id) if buff.sealed_skill_id
      }
    }
    debuffs.each{|debuff|
      if debuff.buff.sealed_skill_id
        sealing_id.push(debuff.buff.sealed_skill_id)
      end
    }
    sealing_id.uniq!
    return skills.select{|skill| sealing_id.include?(skill.id)}
  end
  # ステートの参照
  def states
    return @items.select{|item| item.instance_of?(Item_State)}
  end
  # デバフの参照
  def debuffs
    return @items.select{|item| item.instance_of?(Item_Debuff)}
  end
  # バフの参照
  def buffs
    arr = []
    states.each{|state|
      state.buffs.each{|buff|
        arr << buff
      }
    }
    debuffs.each{|debuff| arr << debuff.buff}
    return arr
  end
  # サブミッションの参照
  def sub_mission
    return @items.select{|item| item.instance_of?(Item_Mission)}
  end
  # 持っているアイテムをIDと個数の二次元配列で返す
  def item_list
    arr = []
    list = items.collect{|item| item.id}
    article = list.uniq
    article.each{|id| arr << [id, list.count(id)]}
    return arr.sort
  end
  # 持っているアイテムへのIDアクセス
  def item_data(id)
    items.each{|item| return item if item.id == id}
  end
  # 持っているプラグインをIDと個数の二次元配列で返す
  def plugin_list
    arr = []
    list = plugins.collect{|plugin| plugin.id}
    article = list.uniq
    article.each{|id| arr << [id, list.count(id)]}
    return arr.sort
  end
  # 持っているプラグインへのIDアクセス
  def plugin_data(id)
    plugins.each{|plugin| return plugin if plugin.id == id}
  end
  # 持っているスキルをIDの配列で返す
  def skill_list
    return skills.collect{|item| item.id}
  end
  # 持っているスキルへのIDアクセス
  def skill_data(id)
    data = nil
    skills.each{|skill|
      if skill.id == id
        data = skill
        break
      end
    }
    return data
  end
  # 付与されたステートをIDの配列で返す
  def state_list
    return states.collect{|item| item.id}
  end
  # 付与されたデバフをIDの配列で返す
  def debuff_list
    return debuffs.collect{|item| item.id}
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
    @items << item
  end
  # クラスとIDに対応したアイテムオブジェクトを破棄する
  def throw_away(klass, id)
    @items.delete_if{|item| item.instance_of?(klass) && item.id == id}
  end
  # クラスとIDに対応したアイテムオブジェクトを破棄する
  def throw_away_num(klass, id, num)
    idx = 0
    delete_num = 0
    @items.each{|item|
      if item.instance_of?(klass) && item.id == id
        @items.slice!(idx)
        delete_num += 1
      end
      break if delete_num >= num
      idx += 1
    }
  end
  # クラスとIDに対応したアイテムオブジェクトを持っているか？
  def have?(klass, id)
    @items.each{|item| return true if item.instance_of?(klass) && item.id == id}
    return false
  end
  # ----------------------------------------------
  # アイテム
  # ----------------------------------------------
  # アイテムをnum個与える
  def give_item(id, num = 1)
    num.times{ give(Item_Use.new(id)) }
    set_trophy(Item_Use)
  end
  # 指定したアイテム全て捨てる
  def throw_item(id)
    throw_away(Item_Use, id)
  end
  # 指定したアイテムをnum個捨てる
  def throw_item_num(id, num)
    throw_away_num(Item_Use, id, num)
  end
  # アイテムを消費する
  def consume_item(id)
    dinner = nil
    @items.each{|item|
      if item.instance_of?(Item_Use) && item.id == id
        dinner = item
        break
      end
    }
    @items.delete(dinner)
  end
  # IDで指定されたアイテムをもっているか？
  def have_item?(id)
    have?(Item_Use, id)
  end
  # IDで指定されたアイテムをいくつもっているか？
  def have_cnt_item?(id)
    have_cnt?(Item_Use, id)
  end
  # ----------------------------------------------
  # プラグイン
  # ----------------------------------------------
  # プラグインをnum個与える
  def give_plugin(id, num = 1)
    num.times{ give(Item_Plugin.new(id)) }
    set_trophy(Item_Plugin)
  end
  # 指定したプラグイン全て捨てる
  def throw_plugin(id)
    throw_away(Item_Plugin, id)
  end
  # 指定したプラグインをnum個捨てる
  def throw_plugin_num(id, num)
    throw_away_num(Item_Plugin, id, num)
  end
  # プラグインを消費する
  def consume_plugin(id)
    dinner = nil
    @items.each{|item|
      if item.instance_of?(Item_Plugin) && item.id == id
        dinner = item
        break
      end
    }
    @items.delete(dinner)
  end
  # IDで指定されたプラグインをもっているか？
  def have_plugin?(id)
    have?(Item_Plugin, id)
  end
  # ----------------------------------------------
  # スキル
  # ----------------------------------------------
  # スキルを習得
  # 習得に成功したらスキルオブジェクトを、
  # 失敗したらnilを返す
  def learn_skill(id)
    return nil if have_skill?(id)
    item = Item_Skill.new(id)
    give(item)
    return item
  end
  # IDで指定されたスキルを持っているか？
  def have_skill?(id)
    have?(Item_Skill, id)
  end
  # スキルを除去
  def forget_skill(id)
    throw_away(Item_Skill, id)
  end
  # ----------------------------------------------
  # ステート
  # ----------------------------------------------
  # ステートを付加
  # 付加に成功した時にはステートオブジェクトを、失敗したときにはnilを返す
  # rateには確率[%]をIntegerで渡す
  def add_state(id, rate = 100)
    return nil if state?(id)
    states.each{|state|
      rate = rate * 0.5 if state.id == 2
      return nil if state.id == id
    }
    if rand(100) < rate
      item = Item_State.new(id)
      give(item)
      return item
    else
      return nil
    end
  end
  # IDで指定されたステートになっているか？
  def state?(id)
    have?(Item_State, id)
  end
  # ステートの除去
  # 除去不可能なステートは対象外
  # 除去に成功したらそのステートIDを、失敗したらnilを返す
  def remove_state(id)
    success = nil
    @items.reject!{|item|
      if item.instance_of?(Item_State) && item.id == id
        if item.removable?
          success = item.id
          next true
        end
      end
      next false
    }
    return success
  end
  # 除去不能のものを除くステートの全除去
  def clear_states
    state_list.each{|state_id| remove_state(state_id) }
  end
  # ステートの強制除去
  def force_remove_state(id)
    throw_away(Item_State, id)
  end
  # 付与されたステートを全て除去
  def remove_all_state
    @items.delete_if{|item| item.instance_of?(Item_State)}
  end
  # ----------------------------------------------
  # デバフ
  # ※デバフの重複は出来ない
  # 優先度：除去不可(大)＞除去不可(小)＞除去可(大)＞除去可(小)
  # ----------------------------------------------
  # デバフを付加
  # 付加に成功した時にはデバフオブジェクトを、
  # 失敗したときにはnilを返す
  def add_debuff(id, value, removable, auto)
    debuffs.each{|debuff|
      return nil if debuff.id == id
    }
    item = Item_Debuff.new(id, value, removable, auto)
    give(item)
    return item
  end
  # IDで指定されたバフをもっているか？
  def debuff?(id)
    have?(Item_Debuff, id)
  end
  # IDで指定されたデバフの除去
  # 除去不可能なデバフは対象外
  # 除去に成功したらtrueを、失敗したらfalseを返す
  def remove_debuff(id)
    success = @items.reject!{|item|
      if item.instance_of?(Item_Debuff) && item.id == id
        if item.removable?
          true
        else
          false
        end
      end
    }
    return success
  end
  # 除去不能のものを除くデバフの全除去
  def clear_debuffs
    debuff_list.each{|debuff_id| remove_debuff(debuff_id) }
  end
  # IDで指定されたデバフの強制除去
  def force_remove_debuff(id)
    throw_away(Item_Debuff, id)
  end
  # 付与されたデバフを全て除去
  def remove_all_debuff
    @items.delete_if{|item| item.instance_of?(Item_Debuff)}
  end
  # ----------------------------------------------
  # サブミッション
  # ----------------------------------------------
  # サブミッションの発生
  def active_mission(id)
    return nil if mission_active?(id)
    mission = Item_Mission.new(id)
    give(mission)
    return mission
  end
  # IDで指定されたスキルを持っているか？
  def mission_active?(id)
    have?(Item_Mission, id)
  end
  # ==============================================
  # 回復操作
  # ==============================================
  # HPの全回復
  def recovery_hp
    @hp = mhp
  end
  # HPを０にする
  def kill
    @hp = 0
  end
  # SPの全回復
  def recovery_sp
    @sp = msp
  end
end
