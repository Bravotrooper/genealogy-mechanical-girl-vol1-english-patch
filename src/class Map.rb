#-----------------------------------------------------
# class Map
# マップ1枚あたりのデータを管理するゲームオブジェクト。
# マップエディタで生成されたマップデータをMapオブジェクトに読み込ませる。予定。
#-----------------------------------------------------

class Map
  # 公開インスタンス変数
  attr_reader :root_id
  attr_reader :name
  attr_reader :save_name
  attr_reader :outside
  attr_reader :bgm_name
  attr_reader :logo
  attr_reader :logo_cutin
  attr_reader :page_coll_stacks
  # オブジェクト生成
  def initialize(map_id, load_data=nil)
    f = open($game_directory + '/data/bin/map/%03d' % map_id + ".map")
    data = Marshal.load(f)
    f.close
    @id = map_id        # 固有マップID。マップ移動などに使用
    @root_id = data.root_id == "" ? map_id : (data.root_id).to_i  # ルートマップID。マップの大元となるIDを参照。指定がない場合selfを設定。
    @name = data.name     # マップの名前
    @save_name = data.save_name #セーブ時のマップの名前
    @bgm_name = data.bgm
    @logo = data.logo
    $player.place = data.save_name.nil? ? "" : data.save_name
    @events = []       # イベントハッシュ
    @page_coll_stacks = []
    @switch_name = []
    idx = 0
    data.event.each{|data_event|
      next if data_event.init_pos_event
      @events << load_event(data_event, idx, load_data)
      idx += 1
    }
  end
  # イベントへのアクセス
  def events
    @events
  end
  # イベントのロード
  def load_event(data, idx, load_data)
    if load_data
      if load_data[idx].nil?
        event = Event.new(data.x, data.y)
      else
        event = Event.new(load_data[idx][:x], load_data[idx][:y], true)
        event.load_init(load_data[idx][:scale],load_data[idx][:visible],load_data[idx][:alpha])
      end
    else
      event = Event.new(data.x, data.y)
    end
    event.id = idx
    event.width = data.width
    event.height = data.height
    @page_coll_stacks[idx] = []
    page_idx = data.pages.size
    data.pages.reverse_each{|page|
      page_idx -= 1
      new_page = load_page(page, event.width, event.height, idx, page_idx, load_data)
      new_page.header = event
      event.pages << new_page
    }
    event.init_dir
    return event
  end
  # イベントページのロード
  def load_page(data, width = 0, height = 0, event_idx, page_idx, load_data)
    if load_data
      if load_data[event_idx].nil?
        page = Event_Page.new(page_idx)
        page.set_image(data.images, data.direction, data.priority) # ページに設定された画像をロード
      else
        page = Event_Page.new(page_idx, load_data[event_idx][:pages][page_idx])
        page.set_image(data.images, load_data[event_idx][:dir], data.priority) # ページに設定された画像をロード
      end
    else
      page = Event_Page.new(page_idx)
      page.set_image(data.images, data.direction, data.priority) # ページに設定された画像をロード
    end
    case data.term
    when 0 then page.term = :talk
    when 1 then page.term = :touch
    when 2 then page.term = :auto
    end
    page.set_requirement(data.requirement1, data.requirenum1, data.requirement2, data.requirenum2, data.requirement3, data.requirenum3)
    case data.self_switch_sym
    when 0 then sym = :a
    when 1 then sym = :b
    when 2 then sym = :c
    when 3 then sym = :d
    end
    page.self_switch_require_sym = [data.self_switch, sym]
    page.variable_require = [data.variable_switch, data.variable, data.reference, data.compare]
    case data.collision
    when 0 then collision = :diamond
    when 1 then collision = :up_triangle
    when 2 then collision = :dw_triangle
    when 3 then collision = :circle
    when 4 then collision = :square
    end
    page.set_collision(width, height, collision)
    @page_coll_stacks[event_idx] << [width, height, collision]
    case data.passable
    when 0
      page.passable = false
    when 1
      page.passable = true
    end
    data.command.each{|cmd|
      page.events_push(load_command(event_idx, page_idx, cmd))
    }
    return page
  end
  # イベントコマンドのロード
  def load_command(event_id, page_id, data)
    @switch_name[data.binary[0].to_i] = data.binary[2].nil? ? "no name" : data.binary[2] if data.command == :switch
    return Event_Command.new(@id, event_id, page_id, data.command, data.binary, @events)
  end
  # スイッチ名称へのアクセス
  def switch_name
    return @switch_name
  end
end
