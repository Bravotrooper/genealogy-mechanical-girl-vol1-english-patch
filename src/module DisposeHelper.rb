#-----------------------------------------------------
# class DisposeHelper
# 画像配列の“完全破棄”を漏れなくやるヘルパ（入れ子対応）
#-----------------------------------------------------
module DisposeHelper
  module_function
  def deep(obj)
    case obj
    when Array
      obj.each { |x| deep(x) }
      obj.clear
    when Hash
      obj.each_value { |v| deep(v) }
      obj.clear
    when Image
      obj.dispose
    end
  end
end
