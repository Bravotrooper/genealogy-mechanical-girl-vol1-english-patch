#-----------------------------------------------------
# Data_Event
# イベントのデータオブジェクト。
#-----------------------------------------------------
require_relative './Data_EventPage'

class Data_Event
  attr_reader :pages
  attr_accessor :x
  attr_accessor :y
  attr_accessor :name
  attr_accessor :width
  attr_accessor :height
  attr_accessor :init_pos_event
  # 初期化
  def initialize(x, y)
    @x = x
    @y = y
    @name = ""
    @pages = []
    @width = 50
    @height = 50
    @init_pos_event = false
  end
  # ページの追加
  def new_page
    @pages << Data_EventPage.new
    return @pages.last
  end
  # ページを直接追加
  def add_page(page)
    return unless page.instance_of?(Data_EventPage)
    @pages << page
  end
  # ページの削除
  def delete_page(object)
    if object.is_a?(Fixnum)
      @pages.delete_at(object)
    elsif object.instance_of?(Data_EventPage)
      @pages.delete(object)
    end
  end
  # ページの挿入
  def insert_page(index, event = nil)
    event = Data_EventPage.new if !event.instance_of?(Data_EventPage)
    @pages.insert(index, event)
    return @pages[index]
  end
  # ページのクリア
  def clear_page(object)
    if object.is_a?(Fixnum)
      index = object
    elsif object.instance_of?(Data_EventPage)
      index = @pages.find_index(object)
    else
      return
    end
    delete_page(index)
    return insert_page(index)
  end
  # ページへのアクセス
  def page(index)
    return @pages[index]
  end
  # データの置き換え
  def gsub!(event)
    return unless event.instance_of?(self.class)
    self.instance_variables.each{|instance|
      value = event.instance_variable_get(instance)
      self.instance_variable_set(instance, value)
    }
  end
end
