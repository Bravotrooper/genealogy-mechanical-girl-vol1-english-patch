#-----------------------------------------------------
# class Window_MapList
# マップ選択画面のマップリストを表示するウィンドウクラス。
#-----------------------------------------------------

class Window_MapList < Window_Selectable
  # 初期化
  def initialize(x, y, width, height)
    @maplist = []
    @per_icon = []
    @percent = []
    @map_image = []
    @mode = :select
    make_map_list
    super
  end
  # 行の高さ
  def line_height
    return 40
  end
  # 桁数の取得
  def col_max
    return 1
  end
  # 項目数の最大値の取得
  def item_max
    return [@maplist.size, 1].max
  end
  # ％アイコン用Imageの生成
  def create_per_icon(idx, x, y)
    # すでにImageが生成されている場合はvisibleをtrueに
    @per_icon[idx] = Sprite_Base.new(x + self.x + 471, y + self.y + 18)
    @per_icon[idx].image = Image.load($game_directory + '/data/img/menu/percent.png')
    @per_icon[idx].center_x = 0
    @per_icon[idx].center_y = 0
    @per_icon[idx].scale_x = 0.25
    @per_icon[idx].scale_y = 0.25
  end
  # 全ての項目を描画
  def draw_all_items
    if @maplist.size == 0
      rect = item_rect_for_text(0)
      draw_text(rect.x, rect.y, "\\C[9]Nothing")
    else
      icon_dispose
      per_dispose
      super
    end
  end
  # コマンドリストの作成
  def make_map_list
    @maplist = []
    @enemy_place_sum = []
    @map_event_sum = []
    ### マップリストの取得 ###
    # マップ位置情報を既に行ったマップIDから参照
    @maplist = Data_MapPos.all.select{|map| $player.already_map.include?(map[:map_id])}
    # 制限されているマップを弾く
    @maplist.delete_if{|map| $system.limit_map.include?(map[:map_id]) }
    @maplist.delete_if{|map|
      case @mode
      when :select
        # マップ選択モードであれば禁止されているマップを弾く
        $system.ban_map.include?(map[:map_id])
      when :remind
        # リマインドモードであれば禁止されていないマップを弾く
        !$system.ban_map.include?(map[:map_id])
      end
    }
    # 移動先制限メタ打ち ---------------#
    @maplist.delete_if{|map| map[:map_id] == 26} if $game_switches[9004]
    @maplist.delete_if{|map| map[:map_id] == 87} unless $game_switches[9005]
    # --------------------------------#
    ########################
    ### 回想イベント解放率を算出するための数値データを出す ###
    # 今まで出会ったことのある敵ID配列から
    # マップごとの回収済みイベントの合計値を配列として取得
    $system.encount_enemies.uniq.each{|enemy_id|
      encount_enemy_place = Data_Enemy.place(enemy_id)[1].to_i
      if @enemy_place_sum[encount_enemy_place].nil?
        @enemy_place_sum[encount_enemy_place] = 1
      else
        @enemy_place_sum[encount_enemy_place] += 1
      end
    }
    # 全敵データから
    # マップごとのイベントの合計値を配列として取得
    Data_Enemy.number.times{|n|
      begin
        enemy_place = Data_Enemy.place(n)[1].to_i
      rescue
        next
      end
      if @map_event_sum[enemy_place].nil?
        @map_event_sum[enemy_place] = 1
      else
        @map_event_sum[enemy_place] += 1
      end
    }
    #####################################################
  end
  # 項目の描画
  def draw_item(index, rect_x, rect_y)
    draw_text(rect_x, rect_y, @maplist[index][:name])
    if @map_event_sum[@maplist[index][:map_id]].nil?
      draw_text(rect_x+398, rect_y, "---")
    else
      create_percent(index, (@enemy_place_sum[@maplist[index][:map_id]].to_f / @map_event_sum[@maplist[index][:map_id]] * 100).to_i, rect_x, rect_y - @oy)
    end
    create_per_icon(index, rect_x, rect_y - @oy)
  end
  # 項目の％を表示
  def create_percent(idx, map_per, x, y)
    @percent[idx] = Sprite_Point.new(x + self.x + 471, y + self.y + 29, :right)
    @percent[idx].number = map_per
    @percent[idx].center_x = 0
    @percent[idx].center_y = 0
    @percent[idx].scale_x = 0.3
    @percent[idx].scale_y = 0.3
  end
  # 項目を取得
  def item
    @maplist[@index]
  end
  # カーソルを下に移動
  def cursor_down
    if row < row_max - 1
      select(@index + col_max)
    else
      select(0)
    end
  end
  # カーソルを上に移動
  def cursor_up
    if row + 1 > 1
      select(@index - col_max)
    else
      select(item_max)
    end
  end
  # カーソルを右に移動
  def cursor_right
    select(@index + page_row_max * col_max)
  end
  # カーソルを左に移動
  def cursor_left
    select(@index - page_row_max * col_max)
  end
  # 更新
  def update
    super
    @per_icon.each{|icon|
      begin
        icon.update
        icon.draw
      rescue
      end
    }
    @percent.each{|per|
      begin
        per.update
        per.draw
      rescue
      end
    }
  end
  # ヘルプテキスト更新
  def update_help
    if @maplist.empty?
      @help_window.set_item(' ')
    else
      help = @maplist[index][:description]
      @help_window.set_item(help.nil? ? ' ' : help)
    end
    @sprite.image = @map_image[@maplist[index][:id]]
  end
  # リフレッシュ
  def refresh
    icon_dispose
    per_dispose
    make_map_list
    super
    select(0)
  end
  # イメージの取得
  def map_image(sprite, image)
    @sprite = sprite
    @map_image = image
  end
  # 決定/キャンセル処理、お気に入りを追加
  def process_handling
    super
    return call_handler(:chg_mode) if Key.push?(K_S)
  end
  # 解放
  def dispose
    icon_dispose
    per_dispose
    @sprite.image.dispose unless @sprite.image.nil?
    @sprite.dispose
    @sprite.vanish
    @map_image.each{|map| map.dispose}
    @map_image = nil
    @sprite = nil
    @maplist = nil
  end
  # ％アイコンの解放処理
  def icon_dispose
    @per_icon.each{|icon| icon.image.dispose unless icon.nil?}
    @per_icon.each{|icon|
      icon.dispose unless icon.nil?
      icon.vanish unless icon.nil?
    }
    @per_icon = []
  end
  # ％の解放処理
  def per_dispose
    @percent.each{|per| per.image.dispose rescue nil}
    @percent.each{|per|
      per.dispose unless per.nil?
      per.vanish unless per.nil?
    }
    @percent = []
  end
  # モードの取得
  def now_mode?
    return @mode
  end
  # モードの変更
  def chg_mode
    case @mode
    when :remind ; @mode = :select
    when :select ; @mode = :remind
    end
  end
end
