#-----------------------------------------------------
# Pis
# Pisファイルを読み込むクラス
#-----------------------------------------------------
# Pis: 省メモリ切替（true=安全優先、false=省メモリ）
module PisConfig
  USE_DUP = false
end

class Pis
  # Pisを読み込み、Imageの配列にして返す
  def self.load(address, limit = nil)
    images = []
    File.open(address, "rb") do |pis|
      if !$system.animation && SceneManager.scene.instance_of?(Scene_Battle)
        # 戦闘アニメOFF：先頭の1フレームだけ読む（全読込しない）
        sig = pis.read(8)
        return images unless sig && sig.bytesize == 8
        bin = +""
        bin << sig
        loop do
          len_raw = pis.read(4); break unless len_raw && len_raw.bytesize == 4
          bin << len_raw
          ctype  = pis.read(4);  break unless ctype  && ctype.bytesize  == 4
          bin << ctype
          size   = len_raw.unpack('N')[0]
          data   = pis.read(size); break unless data && data.bytesize == size
          bin << data
          crc    = pis.read(4);   break unless crc   && crc.bytesize   == 4
          bin << crc
          if ctype == "IEND"
            bin.force_encoding(Encoding::ASCII_8BIT)
            payload = PisConfig::USE_DUP ? bin.dup : bin
            images << Image.load_from_file_in_memory(payload)
            bin = nil
            break
          end
        end
      else
        # 通常：全フレーム。ただし各フレーム独立バッファ→dupはスイッチ任せ
        loop do
          sig = pis.read(8); break unless sig && sig.bytesize == 8
          bin = +""
          bin << sig
          loop do
            len_raw = pis.read(4); break unless len_raw && len_raw.bytesize == 4
            bin << len_raw
            ctype  = pis.read(4);  break unless ctype  && ctype.bytesize  == 4
            bin << ctype
            size   = len_raw.unpack('N')[0]
            data   = pis.read(size); break unless data && data.bytesize == size
            bin << data
            crc    = pis.read(4);   break unless crc   && crc.bytesize   == 4
            bin << crc
            if ctype == "IEND"
              bin.force_encoding(Encoding::ASCII_8BIT)
              payload = PisConfig::USE_DUP ? bin.dup : bin
              images << Image.load_from_file_in_memory(payload)
              bin = nil
              break
            end
          end
          break if limit && images.size >= limit
        end
      end
    end
    GC.start
    GC.compact if GC.respond_to?(:compact)
    images
  end

  def initialize(address)
    @images = self.class.load(address)
    @index = 0
  end

  def image(index)
    @images[index]
  end
end
