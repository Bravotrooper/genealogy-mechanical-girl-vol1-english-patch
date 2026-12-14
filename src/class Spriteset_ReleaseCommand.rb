#-----------------------------------------------------
# class Spriteset_ReleaseCommand
# バトル画面のコマンドを作成するウィンドウクラス。
#-----------------------------------------------------
class Spriteset_ReleaseCommand < Spriteset_BattleSystem
  # コマンドの画像読み込み
  def cmd_images
    BattleManager::COMMAND_ARY.each{|co| @command_image[co] = Image.load($game_directory + '/data/img/battle/' + co + ".png")}
    6.times{|idx|
      @command_sprite[idx] = Sprite_Base.new((item_width + padding_x) * idx + 150, (Const::AppHeight / 2) - (@command_image["up"].height / 2))
      @command_sprite[idx].center_x = 65
      @command_sprite[idx].center_y = 65
      @command_sprite[idx].z = 120
    }
    (1..5).each{|idx|
      @command_sprite[idx].scale_x = 0.8
      @command_sprite[idx].scale_y = 0.8
    }
  end
  # １項目あたりの幅を取得
  def item_width
    return @command_image["up"].width
  end
  # 横に項目が並ぶときの空白の幅
  def padding_x
    return 20
  end
  # コマンドの生成
  def create_command(co_ary)
    @release_time = true
    co_ary.each_with_index{|co, idx|
      @command_sprite[idx].image = @command_image[co]
    }
  end
  # 入力待ちのコマンドを更新
  def input_command_update(num)
    @command_sprite[num-1].scale_x = 0.8
    @command_sprite[num-1].scale_y = 0.8
    @command_sprite[num].scale_x = 1.0
    @command_sprite[num].scale_y = 1.0
  end
  # コマンドの初期化
  def co_clear
    super
    @release_time = false
    @command_sprite[0].scale_x = 1.0
    @command_sprite[0].scale_y = 1.0
    (1..5).each{|n|
      @command_sprite[n].scale_x = 0.8
      @command_sprite[n].scale_y = 0.8
    }
  end
  # 更新
  def update
    super
    return unless @release_time
    @command_sprite.each{|co|
      co.update
      co.draw
    }
    if @success.nil?
      @count_image.number = BattleManager.release_counter
    end
    @count_image.update
    @count_image.draw
  end
  # 解放処理
  def dispose
    @command_sprite.each{|co|
      co.image.dispose unless co.image.nil?
      co.dispose
      co.vanish
    }
    @command_image.each{|key, image| image.dispose}
    super
  end
end
