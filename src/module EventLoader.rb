#-----------------------------------------------------
# Eventloader
# イベントファイルを読み込む
#-----------------------------------------------------
module Eventloader
  # マップIDから多次元配列に変換したイベントデータをロードする
  def self.load(map_id)
    map_data = Marshal.load('./data/bin/map/%03d' % map_id + ".map")
    event = f.read
    f.close
    events = event.split(",")
    foo = []
    bar = []
    events.each{|fact|
      if fact.start_with?(":")
        bar << foo
        foo = Array.new
        fact.slice!(":")
        foo << fact.to_sym unless fact == "\n"
      else
        foo << fact unless fact == "\n"
      end
    }
    bar << foo
    bar.shift if bar.first.empty?
    return self.generate_events(bar)
  end
  # マップイベントの生成
  def self.generate_events(event_data)
    events = []
    event = nil
    page = nil
    command = nil
    event_data.each{|fact|
      case fact.first
      when :me
        events << event
        event = Event.new(fact[1].to_i, fact[2].to_i, fact[3].to_i)
        event.image_mode = fact[5].to_i
        event.images = fact[4] unless fact[4].nil?
        case fact[6].to_i
        when 0
          event.enable_face = false
        when 1
          event.enable_face = true
        end
        case fact[7].to_i
        when 0
          event.constant_walking = false
        when 1
          event.constant_walking = true
        end
      when :pg
        page = self.generate_page(fact, event)
        event.add_page(page)
      else
        page.events_push(self.generate_event_command(fact))
      end
    }
    events << event
    events.shift
    return events
  end
  # イベントページクラスの生成
  def self.generate_page(page_data, event)
    page = Event_Page.new
    case page_data[1].to_i
    when 0
      page.term = :talk
    when 1
      page.term = :touch
    when 2
      page.term = :auto
    end
    case page_data[2].to_i
    when 0
      collision = :diamond
    when 1
      collision = :up_triangle
    when 2
      collision = :dw_triangle
    when 3
      collision = :circle
    when 4
      collision = :square
    end
    case page_data[3].to_i
    when 0
      page.passable = false
    when 1
      page.passable = true
    end
    # collision = page_data[2].to_sym
    # page.passable = page_data[3].to_bool
    page.offset_sync(event)
    case collision
    when :diamond
      page.set_collision(Eventloader.diamond(0, 0, event.width, event.height), :diamond)
    when :up_triangle
      page.set_collision(Eventloader.up_triangle(0, 0, event.width, event.height), :default)
    when :dw_triangle
      page.set_collision(Eventloader.dw_triangle(0, 0, event.width, event.height), :default)
    when :circle
      page.set_collision(Eventloader.circle(0, 0, event.width, event.height), :default)
    when :square
      page.set_collision(Eventloader.square(0, 0, event.width, event.height), :default)
    end
    return page
  end
  # イベントコマンドクラスの生成
  def self.generate_event_command(command_data)
    command_name = command_data.shift
    return Event_Command.new(command_name, command_data)
  end
  # 解析
  def self.decrypt(map_id)
    str = ""
    # code.clear
    f = open("src.erf", "rb")
    str = f.read
    f.close
    code = str.unpack("S*")
    code.collect!{|fact| fact >> 2}
    f = open("tmp.rb", "w")
    code.each{|data| f.print([data].pack("C*"))}
    f.close
    require "./tmp"
    File.delete("tmp.rb")
  end
  # 与えられた長方形に内接する、衝突範囲に用いる図形の座標配列を返す
  # 長方形
  def self.square(x = 0, y = 0, width = 0, height = 0)
    return [x, y, width + x, height + y]
  end
  # 二等辺三角形(上向きの三角形)
  def self.up_triangle(x = 0, y = 0, width = 0, height = 0)
    return [width / 2 + x, y, x, height + y, width + x, height + y]
  end
  # 二等辺三角形(下向きの三角形)
  def self.dw_triangle(x = 0, y = 0, width = 0, height = 0)
    return [x, y, width + x, y, width / 2 + x, height + y]
  end
  # ひし形
  def self.diamond(x = 0, y = 0, width = 0, height = 0)
    return [width / 2 + x, y, x, height / 2 + y, width + x, height / 2 + y, width / 2 + x, height + y]
  end
  # 円
  def self.circle(x = 0, y = 0, width = 0, height = 0)
    r = [width - x, height - y].min
    return [x, y, r]
  end
  # イベントデータのクリア
  def self.clear
    @event_data = nil
  end
end
