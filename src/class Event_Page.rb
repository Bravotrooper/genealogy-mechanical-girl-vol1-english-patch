#-----------------------------------------------------
# Event_Page
# イベントの起動を監視・管理するオブジェクトクラス
# [1] :term(Integer)... 0:talk 1:touch
# [2] :collision(Integer)
#    ... 0:diamond 1: up_triangle 2:dw_triangle 3:circle 4:square
# [3] :passable(Integer)... 0:false 1:true
#-----------------------------------------------------
class Event_Page
  # 公開インスタンス変数
  attr_accessor :windows
  attr_accessor :id
  attr_accessor :root_id
  attr_accessor :term
  attr_accessor :self_switch_require_sym
  attr_accessor :variable_require
  attr_accessor :init_dir
  attr_accessor :image
  attr_accessor :priority
  attr_accessor :passable
  attr_accessor :header
  attr_accessor :events
  attr_reader   :end_events
  attr_reader   :index
  attr_reader   :skip_label
  attr_reader   :skip_idx
  attr_accessor :run
  # イベントの初期化
  def initialize(id, load_data = nil)
    @id = id
    if load_data.nil?
      @index = 0 # イベントインデックス
      @skip_label = []
    else
      @index = load_data[0]
      @skip_label = load_data[1]
      @skip_idx = load_data[2]
    end
    @enable = true # イベントの有効状態
    @run = false # 実行開始判定
    @page_require1 = [0, 0]
    @page_require2 = [0, 0]
    @page_require3 = [0, 0]
    @self_switch_require_sym = [0, nil]
    @variable_require = [0, 0, 0, 0]
    @address = "" # 画像アドレス
    @image = [] # オブジェクト画像のラッパー
    @priority = 0
    @sprite_1 = Sprite_Base.new # 衝突判定用スプライト1
    @sprite_2 = Sprite_Base.new # 衝突判定用スプライト2
    @events = [] # イベントオブジェクトのラッパー
    @half_way_through_sw = !load_data.nil? # イベントの途中から開始するスイッチ
    @end_events = false # イベントページの終了フラグ
    @init_dir = 1 # 初期向き
    @passable = true # すりぬけ判定
    @need_retouch = false
    @term = nil # イベントの起動条件
    @windows = {}
    @root_id = 1
    @spriteset = nil
    @player = nil # プレイヤーとの衝突判定用
    @header = nil # このイベントページをまとめているEventオブジェクト
    @width = default_width
    @height = default_height
    @sprite_1.z = 1000
    @sprite_2.z = 1000
  end
  # 画像をロードしてセット
  # イベントの1枚1枚が表情差分
  # 現状立ち絵以外のイベントが来た場合は知らん
  def set_image(address, dir, pri)
    return if address.empty?
    @image = Pis.load(address)
    @address = address
    @init_dir = dir
    @priority = pri
  end
  # 画像の再定義（戦闘終了後用）
  def reload_image
    return if @address.empty?
    @image.each{|img|
      next if img.nil?
      img.dispose
    }
    @image = Pis.load(@address)
  end
  # イベント出現条件のデータ
  def set_requirement(val1, num1, val2, num2, val3, num3)
    @page_require1 = [val1, num1]
    @page_require2 = [val2, num2]
    @page_require3 = [val3, num3]
  end
  # イベント出現条件判定
  def page_require
    return switch_judge && self_switch_judge && variable_judge
  end
  # スイッチの判定
  def switch_judge
    sw_judge = true
    if @page_require1[0] == 1
      sw_judge = $game_switches[@page_require1[1]].nil? ? false : $game_switches[@page_require1[1]]
      return false unless sw_judge
    end
    if @page_require2[0] == 1
      sw_judge = $game_switches[@page_require2[1]].nil? ? false : $game_switches[@page_require2[1]]
      return false unless sw_judge
    end
    if @page_require3[0] == 1
      sw_judge = $game_switches[@page_require3[1]].nil? ? false : $game_switches[@page_require3[1]]
      return false unless sw_judge
    end
    return sw_judge
  end
  # セルフスイッチの判定
  def self_switch_judge
    return true if @self_switch_require_sym[0].nil? || @self_switch_require_sym[0] == 0 || @header.self_switch.nil?
    return @header.self_switch[@self_switch_require_sym[1]]
  end
  # 変数の判定
  def variable_judge
    return true if @variable_require[0].nil? || @variable_require[0] == 0
    $game_variables[@variable_require[1]] = 0 if $game_variables[@variable_require[1]].nil?
    case @variable_require[3]
    when 0 ; return true if $game_variables[@variable_require[1]] > @variable_require[2]
    when 1 ; return true if $game_variables[@variable_require[1]] == @variable_require[2]
    when 2 ; return true if $game_variables[@variable_require[1]] < @variable_require[2]
    end
    return false
  end
  # 【デバッグ用】当たり判定を視認するための色配列
  def debug_color
    # return [0, 0, 0, 0]
    return [100, 255, 0, 0]
  end
  # 衝突範囲の設定
  # 衝突範囲を設定しないとcollisionが動作しない：imageを設定する仕様ではないため
  # modeには図形の形をリテラルで指定
  # :default ... dxruby:Spriteのデフォルト機能を使用
  #               e.g. dxrubyリファレンス
  # :diamond ... 一般四角形を指定。arrには8要素が必要。
  # 他にも必要があれば追加
  def set_collision(width, height, mode)
    image_1 = Image.new(width, height, C_DEFAULT)
    image_2 = Image.new(width, height, C_DEFAULT)
    case mode
    when :diamond
      apexes = Eventloader.diamond(0, 0, width, height)
      diamond = Diamond.new(
        apexes[0],
        apexes[1],
        apexes[2],
        apexes[3],
        apexes[4],
        apexes[5],
        apexes[6],
        apexes[7],
      )
      image_1.triangle_fill(
        diamond.triangle(1).flatten[0],
        diamond.triangle(1).flatten[1],
        diamond.triangle(1).flatten[2],
        diamond.triangle(1).flatten[3],
        diamond.triangle(1).flatten[4],
        diamond.triangle(1).flatten[5],
        debug_color
      )
      image_2.triangle_fill(
        diamond.triangle(2).flatten[0],
        diamond.triangle(2).flatten[1],
        diamond.triangle(2).flatten[2],
        diamond.triangle(2).flatten[3],
        diamond.triangle(2).flatten[4],
        diamond.triangle(2).flatten[5],
        debug_color
      )
      @sprite_1.collision = diamond.triangle(1).flatten
      @sprite_2.collision = diamond.triangle(2).flatten
    when :up_triangle
      triangle = Eventloader.up_triangle(0, 0, width, height)
      image_1.triangle_fill(
        triangle[0],
        triangle[1],
        triangle[2],
        triangle[3],
        triangle[4],
        triangle[5],
        debug_color
      )
      image_2.triangle_fill(
        triangle[0],
        triangle[1],
        triangle[2],
        triangle[3],
        triangle[4],
        triangle[5],
        debug_color
      )
      @sprite_1.collision = triangle
      @sprite_2.collision = triangle
    when :dw_triangle
      triangle = Eventloader.dw_triangle(0, 0, width, height)
      image_1.triangle_fill(
        triangle[0],
        triangle[1],
        triangle[2],
        triangle[3],
        triangle[4],
        triangle[5],
        debug_color
      )
      image_2.triangle_fill(
        triangle[0],
        triangle[1],
        triangle[2],
        triangle[3],
        triangle[4],
        triangle[5],
        debug_color
      )
      @sprite_1.collision = triangle
      @sprite_2.collision = triangle
    when :circle
      circle = Eventloader.circle(0, 0, width, height)
      image_1.circle_fill(circle[0], circle[1], circle[2], debug_color)
      image_2.circle_fill(circle[0], circle[1], circle[2], debug_color)
      @sprite_1.collision = circle
      @sprite_2.collision = circle
    when :square
      square = Eventloader.square(0, 0, width, height)
      image_1.box_fill(square[0], square[1], square[2], square[3], debug_color)
      image_2.box_fill(square[0], square[1], square[2], square[3], debug_color)
      @sprite_1.collision = square
      @sprite_2.collision = square
    end
    @sprite_1.collision_enable = true
    @sprite_2.collision_enable = true
    @sprite_1.image = image_1
    @sprite_2.image = image_2
    @sprite_1.offset_sync = true
    @sprite_1.center_x = @sprite_1.image.width / 2
    @sprite_1.center_y = @sprite_1.image.height
    @sprite_2.offset_sync = true
    @sprite_2.center_x = @sprite_2.image.width / 2
    @sprite_2.center_y = @sprite_2.image.height
  end
  # スプライトの再定義（戦闘終了後用）
  def set_sprite
    @sprite_1 = Sprite_Base.new
    @sprite_2 = Sprite_Base.new
    @sprite_1.z = 1000
    @sprite_2.z = 1000
  end
  # スプライトのオフセットシンクの設定
  def offset_sync(event = nil)
    return unless event.is_a?(Event)
    @sprite_1.offset_sync = true
    @sprite_1.center_x = event.sprite.image.width / 2
    @sprite_1.center_y = event.sprite.image.height
    @sprite_2.offset_sync = true
    @sprite_2.center_x = event.sprite.image.width / 2
    @sprite_2.center_y = event.sprite.image.height
  end
  # プレイヤーの設定
  def player=(player)
    @player = player
  end
  # 衝突判定の標準幅
  def default_width
    return 1
  end
  # 衝突判定の標準高さ
  def default_height
    return 1
  end
  # 衝突用スプライトへの参照
  def collisions
    return [@sprite_1, @sprite_2]
  end
  # プレイヤーと衝突しているか？
  def touch?(x = @player.x - 10, y = @player.y + 100, width = 128, height = 126)
    co = Sprite_Base.new(x, y)
    co.image = Image.new(width, height, [0, 0, 0, 0])
    co.center_x = 54
    co.center_y = 216
    co.offset_sync = true
    if @sprite_1 === co || @sprite_2 === co
      co.dispose
      co = nil
      return true
    else
      return false
    end
  end
  # イベントの実行中か？
  def running?
    # p "入力禁止中" if $game_switches[9999]
    return false if @term == :auto && !$game_switches[9999]
    return true if SceneManager.scene.in_veffect?
    return @run
  end
  # その座標が通行可能か？
  def passable?(x, y)
    return true
  end
  # 衝突偏差の設定
  # => プレイヤースプライトとイベントスプライトが接触できず、イベントが起動できない。
  # イベントの内側にプレイヤーが食い込む処理のため、大きくしすぎると描画にバグが発生する。
  # プレイヤーの衝突範囲の幅偏差
  def offset_width
    return 10
  end
  # プレイヤーの衝突範囲の高さ偏差
  def offset_height
    return 180
  end
  # 更新
  def update
    if !page_require
      @current_event_ids = [$player.map_id, focus_event.event_id, focus_event.page_id] unless focus_event.nil?
      process_event_finish
    end
    @need_retouch = touch? && @need_retouch if @need_retouch
    if !@events.empty? && page_require
      process_uprise # イベントページの起動処理
      run_events if @run # 起動処理
    end
  end
  # イベントページの起動処理
  def process_uprise
    if uprise_terms && !@run
      # @header.update_dir
      # @player.update_dir(@header.sprite.x, @header.sprite.y, @header.dir) if @term == :talk && @header.enable_face
      @run = true
      # イベントの途中から開始するスイッチがOFFの場合はindexを初期化
      # イベントの途中から開始するスイッチがONの場合はロード時のindexを保持、スイッチをOFFに
      if @half_way_through_sw
        @half_way_through_sw = false
      else
        @index = 0
        @skip_label = []
      end
      @end_events = false
      @events.each{|event| event.reset_stat}
    end
  end
  # イベントページの起動条件
  def uprise_terms
    return false if @sprite_1.collision.nil? rescue return false
    case @term
    when :talk
      return touch? && Key.push?(:ok)
    when :touch
      return false if touch? == []
      return touch? && !@need_retouch
    when :auto
      begin
        return focus_event.command != :trancepose
      rescue
        return true
      end
    end
    return false
  end
  # イベントの起動処理
  def run_events
    unless focus_event.need_input_command.include?(focus_event.command)
      if @windows[:message].get_uprise_event_ids == [$player.map_id, focus_event.event_id, focus_event.page_id]
        @windows[:message].deactive
        @current_event_ids = nil
      end
    end
    if focus_event.command == :trancepose
      focus_event.run
      process_event_finish
    else
      unless focus_event.end
        focus_event.run
      else
        next_index
      end
    end
  end
  # イベントチェインの設定
  def events=(arr)
    @events = arr
    @events.each{|event| event.page = self}
  end
  # イベントチェインへの追加
  def events_push(event)
    event.page = self
    @events << event
  end
  # イベントコマンドの参照
  def events
    @events
  end
  # 最初のイベント
  def first_event
    @events.first
  end
  # 最後のイベント
  def last_event
    @events.last
  end
  # 前のイベント
  def previous_event
    @events[@index - 1]
  end
  # 現在のインデックスのイベント
  def focus_event
    @events[@index]
  end
  # 次のインデックスのイベント
  def next_event
    @events[@index + 1]
  end
  # 入力を要するか？
  def need_input?
    focus_event.need_input?
  end
  # 入力が許可されているか？
  def enable_input_in_running?
    return true if !running?
    @events[@index..-1].each{|event|
      return false unless event.enable_input_in_running?}
    return true
  end
  # 次のインデックスへ
  def next_index
    @not_skip_flg = false
    @current_event_ids = [$player.map_id, focus_event.event_id, focus_event.page_id]
    @index += 1 if focus_event.end && @skip_label.empty?
    unless @skip_label.empty? # スキップラベルが存在するか
      @skip_label.each_with_index{|label,idx|
        # スキップラベルが有効である場合、スキップ前処理開始
        if label[:enable]
          start_skip = 0
          fin_jump_skip = 0
          @skip_idx = idx
          @not_skip_flg = true
          # [ONの場合]条件内に条件分岐があった場合
          if label[:sw]
            if (label[:start] - label[:fin]) > 0 #ON条件がゼロの時
              @not_skip_flg = false
            end
            #ON条件内の条件分岐のjump分をfinとjumpに足す
            i = 0
            @events[@index+1..-1].each{|event|
              i += 1
              break if i + @index > label[:fin] + fin_jump_skip
              if event.branch_command.include?(event.command)
                if event.command == :choice
                  fin_jump_skip = fin_jump_skip + event.val[6] + event.val[7]
                elsif event.command == :branch_variable
                  fin_jump_skip = fin_jump_skip + event.val[3] + event.val[4]
                else
                  fin_jump_skip = fin_jump_skip + event.val[1] + event.val[2]
                end
              end
            }
            label[:fin] += fin_jump_skip
            #OFF条件内の条件分岐のjump分をjumpに足す
            i = 0
            unless @events[label[:fin]+1].nil?
              @events[label[:fin]+1..-1].each{|event|
                i += 1
                break if i+label[:fin] >= label[:jump] + fin_jump_skip
                if event.branch_command.include?(event.command)
                  if event.command == :choice
                    fin_jump_skip = fin_jump_skip + event.val[6] + event.val[7]
                  elsif event.command == :branch_variable
                    fin_jump_skip = fin_jump_skip + event.val[3] + event.val[4]
                  else
                    fin_jump_skip = fin_jump_skip + event.val[1] + event.val[2]
                  end
                end
              }
            end
            label[:jump] += fin_jump_skip
             #ON条件がゼロの時、スタート位置を終了位置に
            label[:start] = label[:fin] if !@not_skip_flg
          # [OFFの場合]条件内に条件分岐があった場合
          else
            #ON条件内の条件分岐のjump分をstart,fin,jumpに足す
            i = 0
            @events[@index+1..-1].each{|event|
              i += 1
              break if i + @index >= label[:start] + start_skip
              if event.branch_command.include?(event.command)
                if event.command == :choice
                  start_skip = start_skip + event.val[6] + event.val[7]
                elsif event.command == :branch_variable
                  start_skip = start_skip + event.val[3] + event.val[4]
                else
                  start_skip = start_skip + event.val[1] + event.val[2]
                end
              end
            }
            label[:start] += start_skip
            label[:fin] += start_skip
            label[:jump] += start_skip
            #OFF条件内の条件分岐のfin分をfin,jumpに足す
            i = 0
            unless @events[label[:start]].nil?
              @events[label[:start]..-1].each{|event|
                i += 1
                break if i+label[:start] > label[:jump] + fin_jump_skip
                if event.branch_command.include?(event.command)
                  if event.command == :choice
                    fin_jump_skip = fin_jump_skip + event.val[6] + event.val[7]
                  elsif event.command == :branch_variable
                    fin_jump_skip = fin_jump_skip + event.val[3] + event.val[4]
                  else
                    fin_jump_skip = fin_jump_skip + event.val[1] + event.val[2]
                  end
                end
              }
            end
            label[:fin] += fin_jump_skip
            label[:jump] += fin_jump_skip
            if (label[:start] - label[:fin]) > 0 #OFF条件がゼロの時
              label[:fin] = label[:start]
              @not_skip_flg = false
            end
          end
          @index = label[:start]
          label[:enable] = false
        end
      }
      #現在のインデックス間でスキップ前処理が行われていなかった場合
      #スキップラベルの終了インデックスになったらジャンプ
      unless @not_skip_flg
        #現在位置（@index）が現在実行中の条件分岐の終了位置を超過していた場合
        if @index > @skip_label[@skip_idx][:fin]
          over_skiplabel_cnt = 0
          @skip_label.reverse_each{|label|
            if @index > label[:fin]
              over_skiplabel_cnt += 1
            else
              break
            end
          }
          # @indexが終了条件を超過している条件分岐を@skip_labelから消し現在のskip_idxを-1する
          over_skiplabel_cnt.times{
            unless @skip_idx == 0
              @skip_label.delete_at(@skip_idx)
              @skip_idx -= 1
            else
              # もしすべての条件分岐の終了位置を超過していた場合、
              # 一番上層の条件分岐の終了位置を@indexに設定する
              @index = @skip_label[0][:fin]
            end
          }
        end
        if @index == @skip_label[@skip_idx][:fin]
          skip_label_fin_cnt = 1
          # 「この条件分岐のjump位置」と
          # 「この条件分岐を内包している条件分岐の終了位置+1」が
          # 被っている場合
          if @skip_label[@skip_idx][:jump] == @skip_label[@skip_idx-1][:fin] + 1
            first_flg = true
            @ref_label = nil
            current_index = @index
            @skip_label.reverse_each{ |label|
              ### １番目はこの条件分岐と同じなのでスルー ###
              if first_flg
                @ref_label = label
                first_flg = false
                next
              end
              ##########################################
              # @skip_labelの後ろから２番目(@ref_label)と
              # それに該当する条件分岐を内包する条件分岐の@skip_labelを見ていく
              # 「内包された条件分岐のjump位置」と「内包する条件分岐の終了位置+1」が被っていない場合
              # @indexに「内包された（最後に被っていた）条件分岐のjump位置」を入れる
              if @ref_label[:jump] != label[:fin] + 1
                @index = @ref_label[:jump]
                skip_label_fin_cnt += 1
              end
              @ref_label = label
            }
            # 最後まで見終わった時、@indexが変わっていなかった場合は@skip_labelの先頭のjump位置を入れる
            @index = @skip_label[0][:jump] if current_index == @index
          else
            @index = @skip_label[@skip_idx][:jump]
          end
          # @skip_labelの終了位置が被ったものは終了した条件分岐とみなすため
          # 被った数だけ（終了した数だけ）@skip_labelを消し現在のskip_idxを-1する
          skip_label_fin_cnt.times{
            @skip_label.delete_at(@skip_idx)
            @skip_idx -= 1
          }
          if @skip_idx < 0
            @skip_idx = 0
            @skip_label = []
          end
        elsif focus_event.end
          @index += 1
        end
      end
    end
    process_event_finish if focus_event.nil?
  end
  # スキップラベルの追加
  def add_skip_label(start, fin, jump, bool)
    @skip_label << {:start => start, :fin => fin, :jump => jump, :enable => true, :sw => bool}
  end
  # シーンオブジェクトの関連付け
  def scene=(scene)
    @scene = scene
  end
  # シーンへのアクセス
  def scene
    @scene
  end
  # イベントページの終了処理
  def process_event_finish
    if @windows[:message].get_uprise_event_ids == @current_event_ids
      @windows[:message].deactive
      @current_event_ids = nil
    end
    @end_events = true
    @run = false
    @need_retouch = true
    return
  end
  # イベントスプライトの解放
  def event_dispose
    @sprite_1.dispose
    @sprite_1.vanish
    @sprite_1 = nil
    @sprite_2.dispose
    @sprite_2.vanish
    @sprite_2 = nil
  end
end
