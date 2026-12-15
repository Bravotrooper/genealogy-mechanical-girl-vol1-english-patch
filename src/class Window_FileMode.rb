#-----------------------------------------------------
# class Window_FileMode
# メニュー画面のファイル操作カテゴリを表示するウィンドウクラス。
#-----------------------------------------------------

class Window_FileMode < Window_HorzCommand
  # ヘルプテキスト更新
  def update_help
    case index
    when 0; @help_window.set_item("Save the game.")
    when 1; @help_window.set_item("Load a saved game.")
    end
  end
end
