#-----------------------------------------------------
# class Item_Use
# アイテムとスキルの基本クラス。
#-----------------------------------------------------
class Item_Use < Item_Base
  # 初期化
  # subject: 所持者へのアクセサ
  def initialize(id)
    @id = id
    super(id, name, description)
  end
  # 使用効果を適用
  # 適用結果を配列で返す
  def apply_effect(target)
    result = []
    effects.each{|effect|
      break if effect.nil?
      # 効果の適用
      case effect[0]
      when :org
        # HPダメージ
        value = effect[2] ? (target.mhp.to_f * effect[1] / 100).to_i : effect[1]
        target.damage_hp(value)
        result << [effect[0], value]
      when :sp
        # SPダメージ
        value = effect[2] ? (target.msp.to_f * effect[1] / 100).to_i : effect[1]
        target.damage_sp(value)
        result << [effect[0], value]
      when :ep
        # epダメージ
        next unless target.instance_of?(Game_Player)
        value = effect[2] ? (target.mep.to_f * effect[1] / 100).to_i : effect[1]
        target.damage_ep(value)
        result << [effect[0], value]
      when :add_state
        # 状態異常の付加
        success = target.add_state(effect[1], effect[2])
        result << [effect[0], success]
      when :remove_state
        success = target.remove_state(effect[1])
        result << [effect[0], effect[1]]
      when :add_buff
        success = target.add_debuff(effect[1], effect[2], effect[3], effect[4])
        result << [effect[0], success]
      when :remove_buff
        success = target.remove_debuff(effect[1])
        result << [effect[0], effect[1], success]
      when :learn_skill
        success = target.learn_skill(effect[1])
        result << [effect[0], success]
      when :kill
        success = rand(100) < effect[1]
        target.kill if success
        result << [effect[0], success]
      end
    }
    return result
  end
  # 使用効果を直接適用
  # マップ・メニュー画面で使用予定
  # ※Data_Item,Data_Skillの書き換えにより、要修正
  def direct_apply_effect(enemy = nil)
    effects.each{|effect|
      break if effect.nil?
      # 効果の適用
      case effect[0]
      when :return # 帰還アイテム用
        # 変数36、拠点マップ位置情報IDが設定されていない場合 #
        $game_variables[36] = 0 if $game_variables[36].nil?
        #----------転送時にBGMフェードアウト----------#
        current_root_id = nil
        SceneManager.stacks.each{|stack| current_root_id = stack.root_id if stack.instance_of?(Scene_Map)}
        if current_root_id != Data_MapPos.map_id($game_variables[36])
          Audio.fadeout_bgm(:map, 20.0) rescue nil
          Audio.fadeout_bgm(:event, 20.0) rescue nil
        end
        #--------------------------------------------#
        $system.remind_mode = false
        # スイッチ変更メタ打ち------------ #
        $game_switches[9002] = !$game_switches[1012]
        #13章終了スイッチがONなら14章開始スイッチをON
        if $game_switches[1804]
          $game_switches[1806] = true
          $game_switches[1804] = false
        end
        # ------------------------------ #
        SceneManager.return
        SceneManager.trancepose_reserve(
          # Data_MapPosから取得したデータより参照
          Data_MapPos.map_id($game_variables[36]),
          Data_MapPos.x($game_variables[36]),
          Data_MapPos.y($game_variables[36]),
          Data_MapPos.dir($game_variables[36]),
          1, 30
        )
        Audio.play_trancepose
      end
    }
  end
  # アイテムの評価
  # 使用成功判定
  def success_use?
    return true
  end
  # 名前を取得
  def name
    return Data_Item.name(@id)
  end
  # カテゴリを取得
  def category
    return Data_Item.category(@id)
  end
  # 消耗フラグを取得
  def lost
    return Data_Item.lost(@id)
  end
  # 使用可能時を取得
  def timing
    return Data_Item.timing(@id)
  end
  # 説明を取得
  def description
    return Data_Item.description(@id)
  end
  # ターゲットを取得
  # ※メタ指定のため修正予定
  def target
    return Data_Item.target(@id)
  end
  # 速度補正値を取得
  def speed
    return Data_Item.speed(@id)
  end
  # 効果を取得
  def effects
    return Data_Item.effect(@id)
  end
end
