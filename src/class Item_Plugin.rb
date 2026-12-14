#-----------------------------------------------------
# class Item_Plugin
# プラグインの基本クラス。
#-----------------------------------------------------
class Item_Plugin < Item_Base
  # 初期化
  # subject: 所持者へのアクセサ
  def initialize(id)
    @id = id
    super(id, name, description)
  end
  # プレイヤーのHLA,基礎パラメータに影響を与えるプラグイン効果を適用
  def effect_base_param
    $player.plugin_gain[type] += gravity rescue nil
    # 称号処理 #
    # 5傾く #
    $player.trophy << 21 if $player.hla_val[:h] > 50 && $player.hla_val[:l] == 1 && $player.hla_val[:a] == 1
    $player.trophy << 22 if $player.hla_val[:h] == 1 && $player.hla_val[:l] == 1 && $player.hla_val[:a] > 50
    $player.trophy << 23 if $player.hla_val[:h] == 1 && $player.hla_val[:l] > 50 && $player.hla_val[:a] == 1
    # 10傾く #
    $player.trophy << 121 if $player.hla_val[:h] > 70 && $player.hla_val[:l] == 1 && $player.hla_val[:a] == 1
    $player.trophy << 122 if $player.hla_val[:h] == 1 && $player.hla_val[:l] == 1 && $player.hla_val[:a] > 70
    $player.trophy << 123 if $player.hla_val[:h] == 1 && $player.hla_val[:l] > 70 && $player.hla_val[:a] == 1
    ###########
    buffs.each{|buff|
      key = buff[0]
      unless buff[2]
        $player.plugin_gain[key] += buff[1]
      else
        case key
        when :mhp ; current_val = $player.mhp_base
        when :mep ; current_val = $player.mep_base
        when :tec ; current_val = $player.tec_base
        when :mnd ; current_val = $player.mnd_base
        when :agi ; current_val = $player.agi_base
        when :luk ; current_val = $player.luk_base
        when :atk ; current_val = $player.atk_base
        when :dfn ; current_val = $player.dfn_base
        end
        value = buff[1] / 100.0 * current_val
        if 0 < value.abs && value.abs < 1
          $player.plugin_gain[key] += -1 if value < 0
          $player.plugin_gain[key] += 1 if value > 0
        else
          $player.plugin_gain[key] += value.to_i
        end
      end
    }
  end
  # 名前を取得
  def name
    return Data_Plugin.name(@id)
  end
  # タイプを取得
  def type
    return Data_Plugin.type(@id)
  end
  # 重みを取得
  def gravity
    return Data_Plugin.gravity(@id)
  end
  # 説明を取得
  def description
    return Data_Plugin.description(@id)
  end
  # バフ／デバフを取得
  def buffs
    return Data_Plugin.buffs(@id)
  end
  # スキルを取得
  def skill
    return Data_Plugin.skill(@id)
  end
  # 状態異常耐性を取得
  def resistance
    return Data_Plugin.resistance(@id)
  end
end
