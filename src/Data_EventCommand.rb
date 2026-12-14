#-----------------------------------------------------
# Data_EventCommand
# イベントコマンドのデータオブジェクト。
#-----------------------------------------------------
class Data_EventCommand
  # 初期化
  def initialize(command)
    @command = command # Symbol
    @binary = []
  end
  # コマンドネームの参照
  def command
    @command
  end
  # コマンドの変更
  def command=(command)
    @command = command
  end
  # コマンド内容へのアクセス
  def binary
    @binary
  end
  # データの置き換え
  def gsub!(command)
    return unless command.instance_of?(self.class)
    self.instance_variables.each{|instance|
      value = command.instance_variable_get(instance)
      self.instance_variable_set(instance, value)
    }
  end
end
