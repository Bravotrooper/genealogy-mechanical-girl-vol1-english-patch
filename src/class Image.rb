#-----------------------------------------------------
# class Image
# バグ対処のための書き換え
#-----------------------------------------------------
class Image
  alias :__orig_dispose__ :dispose
  def dispose
    return if respond_to?(:disposed?) && self.disposed?
    __orig_dispose__()
  end
end
