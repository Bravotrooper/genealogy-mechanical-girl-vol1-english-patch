#-----------------------------------------------------
# Data_Map
# マップのデータオブジェクト。
#-----------------------------------------------------
require_relative './Data_Event'

class Data_Map
  attr_accessor :id
  attr_accessor :root_id
  attr_accessor :event
  attr_accessor :save_name
  attr_accessor :outside
  attr_accessor :logo
  attr_accessor :logo_cutin
  # 初期化
  def initialize(id)
    @id = id
    @root_id = root_id
    @name = ""
    @save_name = ""
    @bgm = ""
    @outside = 0
    @logo = ""
    @logo_cutin = ""
    @event = []
  end
  # ルートマップIDの取得
  def root_id
    return @root_id
  end
  # ルートマップIDの変更
  def root_id=(id)
    @root_id = id
  end
  # マップ名の取得
  def name
    return @name
  end
  # マップ名の変更
  def name=(name)
    @name = name
  end
  # 内外情報の取得
  def outside
    return @outside
  end
  # 内外情報の変更
  def outside=(side)
    @outside = side
  end
  # BGM名の取得
  def bgm
    return @bgm
  end
  # BGMの変更
  def bgm=(bgm)
    @bgm = bgm
  end
  # イベントの新規追加
  def new_event(x, y)
    @event << Data_Event.new(x, y)
    return @event.last
  end
  # イベントを直接追加
  def add_event(event)
    return unless event.instance_of?(Data_Event)
    @event << event
  end
  # イベントの削除
  def delete_event(object)
    @event.delete_at(object) if object.is_a?(Fixnum)
    @event.delete(object) if object.instance_of?(Data_Event)
  end
  # イベントの挿入
  def insert_event(index, x, y)
    @event.insert(index, Data_Event.new(x, y))
    return @event[index]
  end
end
