class HTMLEntities
  class Decoder #:nodoc:
    def initialize(flavor)
      @flavor = flavor
      @map = HTMLEntities::MAPPINGS[@flavor]
      @entity_regexp = entity_regexp
    end

    def decode(source)
      prepare(source).gsub(@entity_regexp) {
        if $1 && (codepoint = @map[$1])
          codepoint.chr(Encoding::UTF_8)
        elsif $2
          decode_codepoint($2.to_i(10)) || $&
        elsif $3
          decode_codepoint($3.to_i(16)) || $&
        else
          $&
        end
      }
    end

    private

    # Numeric character references can name codepoints that do not exist, such
    # as values above the Unicode maximum or surrogate halves. Return nil for
    # those so the original reference is left untouched rather than raising.
    def decode_codepoint(codepoint) #:nodoc:
      return nil if codepoint > 0x10FFFF || (0xD800..0xDFFF).cover?(codepoint)

      codepoint.chr(Encoding::UTF_8)
    end

    def prepare(string) #:nodoc:
      string.to_s.encode(Encoding::UTF_8)
    end

    def entity_regexp
      key_lengths = @map.keys.map { |k| k.length }
      entity_name_pattern = if @flavor == "expanded"
        '(?:b\.)?[a-z][a-z0-9]'
      else
        "[a-z][a-z0-9]"
      end
      /&(?:(#{entity_name_pattern}{#{key_lengths.min - 1},#{key_lengths.max - 1}})|#([0-9]{1,7})|#x([0-9a-f]{1,6}))(;|(?=\n|<))/i
    end
  end
end
