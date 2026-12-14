#-----------------------------------------------------
# class Window_BattleChoices
# 選択肢の表示と処理を行うウィンドウ（戦闘用）
#-----------------------------------------------------

class Window_BattleChoices < Window_Choices
  # コマンドリストの初期化
  def clear_command_list
    @index = 0
    @list = []
    @answer_num = nil
    set_select_qte_cmd
  end
  #  コマンドの追加
  #     name    : コマンド名
  #     symbol  : 対応するシンボル
  #     method  : メソッド
  #     enabled : 有効状態フラグ
  def add_command(name)
    @list.push(name)
    background_change(nil, item_max)
    refresh
  end
  # 正答番号へのアクセス
  def answer_num=(num)
    @answer_num = num
  end
  # 決定/キャンセル処理
  def process_handling
    return process_ok     if Key.push?(:ok)
    return process_cancel if Key.push?(:cancel)
  end
  # 決定ハンドラの呼び出し
  def process_ok
    Audio.play_ok
    @select_qte_cmd = @index + 1
    deactive
    @index = 0
    @message_window.clear_message
  end
  # 項目の色変更
  def draw_text_color(index)
    unless @answer_num.nil?
      return "\\C[2]" if $system.game_level == 2 && index + 1 != @answer_num
    end
    return enable?(index) ? "\\C[0]" : "\\C[9]"
  end
  # 選択したコマンドのキーへのアクセス
  def select_qte_cmd
    return @select_qte_cmd
  end
  # 選択したコマンドのキーのリセット
  def set_select_qte_cmd
    @select_qte_cmd = 0
  end
end
