#-----------------------------------------------------
# Data_EventPage
# イベントページのデータオブジェクト。
#-----------------------------------------------------
require_relative './Data_EventCommand'

class Data_EventPage
  # 公開インスタンス変数
  attr_accessor :images
  attr_accessor :term
  attr_accessor :requirement1
  attr_accessor :requirenum1
  attr_accessor :requirement2
  attr_accessor :requirenum2
  attr_accessor :requirement3
  attr_accessor :requirenum3
  attr_accessor :self_switch
  attr_accessor :self_switch_sym
  attr_accessor :ticktack
  attr_accessor :dayandnight
  attr_accessor :variable_switch
  attr_accessor :variable
  attr_accessor :reference
  attr_accessor :compare
  attr_accessor :priority
  attr_accessor :direction
  attr_accessor :collision
  attr_accessor :passable
  attr_accessor :width
  attr_accessor :height
  attr_accessor :command
  # 初期化
  def initialize
    @images = ""
    @term = 0
    @requirement1 = 0
    @requirenum1 = 0
    @requirement2 = 0
    @requirenum2 = 0
    @requirement3 = 0
    @requirenum3 = 0
    @self_switch = 0
    @self_switch_sym = 0
    @ticktack = 0
    @dayandnight = 0
    @variable_switch = 0
    @variable = 0
    @reference = 0
    @compare = 0
    @priority = 0
    @direction = 0
    @collision = 0
    @passable = 0
    @width = 0
    @height = 0
    @command = []
  end
  # セルフスイッチを設定
  def set_symbol(value)
    if value.instance_of?(Fixnum)
      @self_switch_sym = value
    elsif value.instance_of?(String)
      @self_switch_sym = symbols_index(value)
    end
  end
  # セルフスイッチのIDを文字列の配列で取得
  def symbols
    return %w(A B C D)
  end
  # セルフスイッチに対応したインデックス
  def symbols_index(str)
    symbols.find_index(str)
  end
  # インデックスに対応したセルフスイッチの文字列
  def symbols_char
    return symbols[0] if @self_switch_sym.nil?
    return symbols[@self_switch_sym]
  end
  # 昼夜を設定
  def set_ticktack(value)
    if value.instance_of?(Fixnum)
      @dayandnight = value
    elsif value.instance_of?(String)
      @dayandnight = ticktack_index(value)
    end
  end
  # 昼／夜を文字列の配列で取得
  def ticktacks
    return %w(昼 夜)
  end
  # 昼夜に対応したインデックス
  def ticktack_index(str)
    ticktacks.find_index(str)
  end
  # インデックスに対応した昼夜の文字列
  def ticktacks_char
    return ticktacks[0] if @dayandnight.nil?
    return ticktacks[@dayandnight]
  end
  # 変数比較を設定
  def set_variable(value)
    if value.instance_of?(Fixnum)
      @compare = value
    elsif value.instance_of?(String)
      @compare = variable_index(value)
    end
  end
  # 変数比較を文字列の配列で取得
  def variables
    return %w(より大きい と一致 より小さい)
  end
  # 変数比較に対応したインデックス
  def variable_index(str)
    variables.find_index(str)
  end
  # インデックスに対応した変数比較の文字列
  def variables_char
    return variables[0] if @compare.nil?
    return variables[@compare]
  end
  # 初期向きを設定
  def set_direction(value)
    if value.instance_of?(Fixnum)
      @direction = value
    elsif value.instance_of?(String)
      @direction = directions_index(value)
    end
  end
  # 初期向きを文字列の配列で取得
  def directions
    return %w(左下 右下 左上 右上)
  end
  # 文字列に対応した初期向きのインデックス
  def directions_index(str)
    directions.find_index(str)
  end
  # インデックスに対応した初期向きの文字列
  def directions_char
    return directions[0] if @direction.nil?
    return directions[@direction]
  end
  # 当たり判定を設定
  def set_collision(value)
    if value.instance_of?(Fixnum)
      @collision = value
    elsif value.instance_of?(String)
      @collision = collisions_index(value)
    end
  end
  # 当たり判定の形を文字列の配列で取得
  def collisions
    return %w(ひし形 三角形(上向き) 三角形(下向き) 円 長方形)
  end
  # 文字列に対応した当たり判定のインデックス
  def collisions_index(str)
    collisions.find_index(str)
  end
  # インデックスに対応した当たり判定の文字列
  def collisions_char
    return collisions[@collision]
  end
  # トリガーを文字列の配列で取得
  def triggers
    return %w(決定ボタン 接触 自動実行)
  end
  # トリガーを設定
  def set_trigger(value)
    if value.instance_of?(Fixnum)
      @term = value
    elsif value.instance_of?(String)
      @term = triggers_index(value)
    end
  end
  # 文字列に対応したトリガーのインデックス
  def triggers_index(str)
    triggers.find_index(str)
  end
  # インデックスに対応したトリガーの文字列
  def triggers_char
    return triggers[@term]
  end
  # コマンドの生成
  def new_command(command)
    @command << Data_EventCommand.new(command)
    return @command.last
  end
  # コマンドの直接追加
  def add_command(command, index = nil)
    return unless command.instance_of?(Data_EventCommand)
    if index.instance_of?(Fixnum)
      @command.insert(index, command)
    else
      @command << command
    end
  end
  # コマンドの削除
  def delete_command(index)
    @command.delete_at(index)
  end
  # コマンドの挿入
  def insert_command(index, command)
    @command.insert(index, Data_EventCommand.new(command))
    return @command[index]
  end
  # コマンドへのアクセス
  def command
    return @command
  end
end
