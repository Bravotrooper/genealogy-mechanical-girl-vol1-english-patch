#-----------------------------------------------------
# Scene_ExtraRoom
# CGと敗北回想の視聴を行うシーンクラス
# ⇒ギャラリーモードに含まれないCGやシーン用
#-----------------------------------------------------
class Scene_ExtraRoom < Scene_Base
  # 全てのウィンドウを作成
  def create_all_windows
    super
    create_desc_window
    create_chapter_window
    create_mode_window
    create_state_window
    create_habit_window
  end
  # 詳細ウィンドウを作成
  def create_desc_window
    @windows[:help] = Window_RecDescription.new(0,375*Const::Scale,250,145)
  end
  # チャプター選択ウィンドウを作成
  def create_chapter_window
    @windows[:chapter] = Window_ExtraChapter.new(0, 0, Const::AppWidth, Const::AppHeight)
    @windows[:chapter].set_handler(:ok, method(:chapter_ok))
    @windows[:chapter].set_handler(:cancel, method(:recollect_end))
    @windows[:chapter].help_window = @windows[:help]
    @windows[:chapter].refresh
    @windows[:chapter].active
  end
  # モード選択ウィンドウを作成
  def create_mode_window
    @windows[:mode] = Window_RecMode.new(20,375*Const::Scale,237)
    @windows[:mode].set_handler(:cancel, method(:mode_cancel))
    @windows[:mode].visible = false
    @windows[:mode].deactive
    @windows[:mode].refresh
  end
  # 状態選択ウィンドウを作成
  def create_state_window
    @windows[:state] = Window_RecState.new(20,355*Const::Scale,237, 150)
    @windows[:state].add_command("Start", :start, method(:state_ok))
    @windows[:state].add_command("Glasses", :glasses, method(:state_select))
    @windows[:state].add_command("Thigh-Highs", :socks, method(:state_select))
    @windows[:state].add_command("Clothing", :wear, method(:state_select))
    @windows[:state].add_command("Panties", :pants, method(:state_select))
    @windows[:state].set_handler(:cancel, method(:state_cancel))
    @windows[:state].visible = false
    @windows[:state].deactive
  end
  # 敗けグセウィンドウを作成
  def create_habit_window
    @windows[:habit] = Window_RecHabit.new(390*Const::Scale,200*Const::Scale,180)
    @windows[:habit].add_command("Start Battle", :battle, method(:goto_battle))
    @windows[:habit].set_handler(:cancel, method(:habit_cancel))
    @windows[:habit].z = 200
    @windows[:habit].visible = false
    @windows[:habit].deactive
    @windows[:habit].refresh
  end
  # モード選択ウィンドウ起動
  def chapter_ok
    if @windows[:chapter].enabled?(@windows[:chapter].id)
      Audio.play_ok
      case @windows[:chapter].data[:system]
      when :illust
        @windows[:mode].add_command("CG Viewing Mode", :cg, method(:mode_ok))
        @windows[:mode].select(0)
        @windows[:mode].refresh
        @windows[:chapter].deactive
        @windows[:help].visible = false
        @windows[:mode].visible = true
        @windows[:mode].active
      when :cg
        @windows[:mode].add_command("CG Viewing Mode", :cg, method(:mode_ok))
        @windows[:mode].select(0)
        @windows[:mode].refresh
        @windows[:chapter].deactive
        @windows[:help].visible = false
        @windows[:mode].visible = true
        @windows[:mode].active
      when :rec
        @windows[:mode].add_command("CG Viewing Mode", :cg, method(:mode_ok))
        @windows[:mode].add_command("Defeat Recollection Mode", :recollect, method(:mode_ok))
        @windows[:mode].select(0)
        @windows[:mode].refresh
        @windows[:chapter].deactive
        @windows[:help].visible = false
        @windows[:mode].visible = true
        @windows[:mode].active
      when :battle
        @windows[:mode].add_command("CG Viewing Mode", :cg, method(:mode_ok))
        @windows[:mode].add_command("Defeat Recollection Mode", :recollect, method(:mode_ok))
        @windows[:mode].add_command("Battle Mode", :battle, method(:mode_ok))
        @windows[:mode].select(0)
        @windows[:mode].refresh
        @windows[:chapter].deactive
        @windows[:help].visible = false
        @windows[:mode].visible = true
        @windows[:mode].active
      end
    else
      Audio.play_buzzer
    end
  end
  # 終了
  def recollect_end
    VEffect.init
    Audio.play_cancel
    SceneManager.return
  end
  # 状態選択ウィンドウ起動
  def mode_ok
    case @windows[:chapter].data[:system]
    when :illust
      goto_cg
    else
      @windows[:mode].deactive
      @windows[:mode].visible = false
      @windows[:state].set_mode = @windows[:mode].get_mode
      @windows[:state].visible = true
      @windows[:state].active
    end
  end
  # モード選択ウィンドウキャンセル
  def mode_cancel
    Audio.play_cancel
    @windows[:mode].visible = false
    @windows[:mode].deactive
    @windows[:mode].rm_command(:cg)
    @windows[:mode].rm_command(:recollect)
    @windows[:mode].rm_command(:battle)
    @windows[:help].visible = true
    @windows[:chapter].active
  end
  # 状態選択ウィンドウ-選択
  def state_select
    Audio.play_ok
    @windows[:state].set_state
  end
  # シーン移動
  def state_ok
    Audio.play_ok
    case @windows[:mode].item
    when :cg ; goto_cg
    when :recollect ; goto_recollect
    when :battle ; battle_ok
    end
  end
  # 状態選択ウィンドウキャンセル
  def state_cancel
    Audio.play_cancel
    @windows[:state].visible = false
    @windows[:mode].visible = true
    @windows[:state].deactive
    @windows[:mode].active
  end
  # 敗けグセ数設定ウィンドウ
  def battle_ok
    @windows[:state].deactive
    @windows[:habit].visible = true
    @windows[:habit].active
  end
  # 敗けグセ数設定
  def chg_habit
    @windows[:habit].chg_habit
  end
  # 敗けグセ数設定ウィンドウキャンセル
  def habit_cancel
    @windows[:habit].visible = false
    @windows[:habit].deactive
    @windows[:state].visible = true
    @windows[:state].active
  end
  # 移行処理共通
  def goto_common
    Audio.fadeout_bgm(:title, 10)
    VEffect.init
    VEffect.start_draw_loading
    BattleManager.set_simulation
    @windows[:chapter].active
    @windows[:help].visible = true
    @windows[:habit].visible = false
    @windows[:habit].deactive
    @windows[:state].visible = false
    @windows[:state].deactive
    @windows[:mode].rm_command(:cg)
    @windows[:mode].rm_command(:recollect)
    @windows[:mode].rm_command(:battle)
  end
  # CGへ移行
  # イラスト、CGのみ、回想あり＄戦闘ありで処理を変更
  def goto_cg
    case @windows[:chapter].data[:system]
    when :illust
      Audio.fadeout_bgm(:title, 10)
      VEffect.init
      @windows[:chapter].active
      @windows[:help].visible = true
      @windows[:mode].visible = false
      @windows[:mode].rm_command(:cg)
      @windows[:mode].deactive
      SceneManager.call(
        Scene_IllustView,
        :black,
        @windows[:chapter].data[:id]
      )
    when :cg
      goto_common
      SceneManager.call(
        Scene_ExtraCG,
        :black,
        @windows[:chapter].data[:id],
        @windows[:state].item[:glasses],
        @windows[:state].item[:socks],
        @windows[:state].item[:wear],
        @windows[:state].item[:pants],
        0
      )
    when :rec
      goto_common
      SceneManager.call(
        Scene_CG,
        :black,
        @windows[:chapter].data[:id],
        @windows[:state].item[:glasses],
        @windows[:state].item[:socks],
        @windows[:state].item[:wear],
        @windows[:state].item[:pants],
        0,
        :ex
      )
    when :battle
      goto_common
      SceneManager.call(
        Scene_CG,
        :black,
        @windows[:chapter].data[:id],
        @windows[:state].item[:glasses],
        @windows[:state].item[:socks],
        @windows[:state].item[:wear],
        @windows[:state].item[:pants],
        0
      )
    end
  end
  # 敗北回想へ移行
  def goto_recollect
    goto_common
    SceneManager.call(
      Scene_Recollect,
      :black,
      @windows[:chapter].data[:id],
      @windows[:state].item[:glasses],
      @windows[:state].item[:socks],
      @windows[:state].item[:wear],
      @windows[:state].item[:pants],
      0
    )
  end
  # 戦闘へ移行
  def goto_battle
    goto_common
    BattleManager.setup(@windows[:chapter].id)
    BattleManager.set_simulation
    SceneManager.call(
      Scene_Battle,
      :black,
      @windows[:chapter].data[:id],
      @windows[:state].item[:glasses],
      @windows[:state].item[:socks],
      @windows[:state].item[:wear],
      @windows[:state].item[:pants],
      0
    )
  end
  # 基本更新
  def update_basic
    super
    recollect_end if Key.push?(:skip)
  end
  # 画面遷移にかけるフレーム数の取得
  def transition_count
    return 30
  end
end
