# -----------------------------------------------------
# module Data_Tips
# ローディング画面中に表示するTIPSのデータ、並びにモジュール
#------------------------------------------------------

module Data_Tips
  # ステートの総数を取得
  def self.number
    return Dir.glob('data/bin/tips/*.tip').count
  end
  # アイテム参照基本処理
  def self.basic(id)
    tip = nil
    f = open($game_directory + '/data/bin/tips/%03d' % id + ".tip")
    tip = f.read
    f.close
    tip.gsub!("\\n", "\n") if tip.include?("\\n")
    return tip
  end
end
