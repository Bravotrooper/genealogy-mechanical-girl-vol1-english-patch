#-----------------------------------------------------
# module DataManager
# ゲーム内で使用されるデータを定めたり
# ゲームデータのセーブ、ロードを行うモジュール。
#-----------------------------------------------------
module DataManager
  # データの初期化
  def self.init
    Encoding.default_external = 'utf-8'
    self.remove_temp
    self.create_game_objects
    self.load_system
    $audio = Audio_Data.new
    self.images_init
    self.create_system_dir
    $log = 0
  end
  # 一時ファイルの生成
  def self.create_temp
    FileUtils.mkdir_p($game_directory + "/save/temp") unless FileTest.exist?($game_directory + "/save/temp")
    FileUtils.touch($game_directory + "/save/temp/state")
    FileUtils.touch($game_directory + "/save/temp/debuff")
  end
  # 一時ファイルの削除
  def self.remove_temp
    FileUtils.rm_rf($game_directory + "/save/temp") if FileTest.exist?($game_directory + "/save/temp")
  end
  # 常駐させる画像データをロード
  def self.images_init
    $arrow_images = {}
    $arrow_images[:left] = Image.load($game_directory + '/data/img/battle/left.png')
    $arrow_images[:right] = Image.load($game_directory + '/data/img/battle/right.png')
    $arrow_images[:up] = Image.load($game_directory + '/data/img/battle/up.png')
    $arrow_images[:down] = Image.load($game_directory + '/data/img/battle/down.png')
  end
  # システムフォルダの作成
  def self.create_system_dir
    unless FileTest.exist?($game_directory + "/save/system")
      FileUtils.mkdir($game_directory + "/save/system")
    end
  end
  # 各種ゲームオブジェクトの作成
  def self.create_game_objects
    $player             = Game_Player.new
    $game_switches  = []
    $game_variables = []
    $game_self_switches = []
  end
  # ニューゲーム
  def self.setup_newgame
    self.create_temp
    self.create_game_objects
    $player.reset_timelap
  end
  # セーブファイルの存在判定
  def self.save_file_exists?
    !Dir.glob($game_directory + '/save/Save*').empty?
  end
  # セーブファイルの最大数
  def self.savefile_max
    return 99
  end
  # セーブファイルのディレクトリ名の作成
  def self.make_directoryname(index)
    $game_directory + sprintf("/save/Save%02d", index)
  end
  # ファイル名の作成
  def self.make_filename(index)
    make_directoryname(index) + "/object"
  end
  # セーブの実行
  def self.save_game(index)
    # begin
      save_game_without_rescue(index)
    # rescue
    #   delete_save_file(index)
    #   false
    # end
  end
  # ロードの実行
  def self.load_game(index)
    load_game_without_rescue(index) rescue false
  end
  # セーブヘッダのロード
  def self.load_header(index)
    load_header_without_rescue(index) rescue nil
  end
  # セーブの実行
  def self.save_game_without_rescue(index)
    FileUtils.mkdir_p(make_directoryname(index)) unless FileTest.exist?(make_directoryname(index))
    File.open(make_filename(index), "wb") do |file|
      $player.on_before_save
      Marshal.dump(make_save_header, file)
      Marshal.dump(make_save_contents, file)
    end
    save_items(index)
    FileUtils.touch($game_directory + "/save/system/last_savefile") unless FileTest.exist?($game_directory + "/save/system/last_savefile")
    File.open($game_directory + "/save/system/last_savefile", "wb") do |file|
      Marshal.dump(index, file)
    end
    return true
  end
  # ロードの実行
  def self.load_game_without_rescue(index)
    File.open(make_filename(index), "rb") do |file|
      Marshal.load(file)
      extract_save_contents(Marshal.load(file))
    end
    load_items(index)
    FileUtils.touch($game_directory + "/save/system/last_savefile") unless FileTest.exist?($game_directory + "/save/system/last_savefile")
    File.open($game_directory + "/save/system/last_savefile", "wb") do |file|
      Marshal.dump(index, file)
    end
    return [@event_data, @window_state, @effect_data]
  end
  # 所持しているアイテムオブジェクトファイルのセーブ
  def self.save_items(index)
    if FileTest.exist?($game_directory + "/save/temp/state")
      FileUtils.cp($game_directory + "/save/temp/state", make_directoryname(index) + "/state")
    end
    if FileTest.exist?($game_directory + "/save/temp/debuff")
      FileUtils.cp($game_directory + "/save/temp/debuff", make_directoryname(index) + "/debuff")
    end
  end
  # 所持しているアイテムオブジェクトファイルのロード
  def self.load_items(index)
    if FileTest.exist?(make_directoryname(index) + "/state")
      FileUtils.cp(make_directoryname(index) + "/state", $game_directory + "/save/temp/state")
    else
      FileUtils.touch($game_directory + "/save/temp/state")
    end
    if FileTest.exist?(make_directoryname(index) + "/debuff")
      FileUtils.cp(make_directoryname(index) + "/debuff", $game_directory + "/save/temp/debuff")
    else
      FileUtils.touch($game_directory + "/save/temp/debuff")
    end
  end
  # セーブヘッダのロード
  def self.load_header_without_rescue(index)
    File.open(make_filename(index), "rb") do |file|
      return Marshal.load(file)
    end
    return nil
  end
  # セーブファイルの削除
  def self.delete_save_file(index)
    File.delete(make_filename(index)) rescue nil
  end
  # セーブヘッダの作成
  def self.make_save_header
    header = {}
    header[:chapter] = $player.chapter
    header[:playtime_s] = $player.playtime_s
    header[:game_clear] = $player.game_clear
    header
  end
  # セーブ内容の作成
  def self.make_save_contents
    contents = {}
    contents[:player]        = $player
    contents[:audio]         = $audio
    contents[:switches]      = $game_switches
    contents[:variables]     = $game_variables
    contents[:self_switches] = $game_self_switches
    contents[:events] = []
    scene = SceneManager.scene if SceneManager.scene.instance_of?(Scene_Map)
    if scene.nil?
      scene = SceneManager.stacks.select{|scene| scene.instance_of?(Scene_Map)}[0]
    end
    contents[:ui] = scene.window_state
    scene.events.each{|event| contents[:events] << event.save_data_array}
    contents[:effect]        = VEffect.save_data
    contents
  end
  # セーブ内容の展開
  def self.extract_save_contents(contents)
    $player             = contents[:player]
    $audio              = contents[:audio]
    $game_switches      = contents[:switches]
    $game_variables     = contents[:variables]
    $game_self_switches = contents[:self_switches]
    @window_state       = contents[:ui]
    @event_data         = contents[:events]
    @effect_data        = contents[:effect]
    return true
  end
  # 最後にアクセスしたファイルのインデックスを取得
  def self.last_savefile_index
    return FileTest.exist?($game_directory + "/save/system/last_savefile") ? Marshal.load(open($game_directory + "/save/system/last_savefile")) : false
  end
  # 設定保存の実行
  def self.save_system
    begin
      save_system_without_rescue
    rescue
      false
    end
  end
  # 設定ロードの実行
  def self.load_system
    begin
      load_system_without_rescue
    rescue
      $system = Game_System.new
    end
  end
  # 設定保存の実行
  def self.save_system_without_rescue
    FileUtils.touch($game_directory + "/save/system/option") unless FileTest.exist?($game_directory + "/save/system/option")
    File.open($game_directory + "/save/system/option", "wb") do |file|
      Marshal.dump(make_system_contents, file)
    end
    return true
  end
  # ロードの実行
  def self.load_system_without_rescue
    File.open($game_directory + "/save/system/option", "rb") do |file|
      extract_system_contents(Marshal.load(file))
    end
    return true
  end
  # 設定保存内容の作成
  def self.make_system_contents
    contents = {}
    contents[:system]        = $system
    contents
  end
  # 設定保存内容の展開
  def self.extract_system_contents(contents)
    $system             = contents[:system]
  end
end
