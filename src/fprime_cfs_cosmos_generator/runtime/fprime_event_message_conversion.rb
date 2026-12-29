# Generated F Prime cFS runtime support. Do not edit.
require 'openc3/conversions/conversion'

module OpenC3
  # Renders an F Prime event's format string with the event's arguments. Each argument after the printf-style format
  # names the item holding one event argument, or the comma-separated items of a struct or array argument.
  class FprimeEventMessageConversion < Conversion
    def initialize(format, *arguments)
      super()
      @format = format
      @arguments = arguments.map { |argument| argument.split(',') }
      @converted_type = :STRING
      @converted_bit_size = 0
      @params = [format, *arguments]
    end

    def call(_value, packet, buffer)
      values = read_arguments(packet, buffer, :CONVERTED)
      begin
        Kernel.format(@format, *values)
      rescue ArgumentError, TypeError # e.g. a hexadecimal conversion of an enumeration
        Kernel.format(@format, *read_arguments(packet, buffer, :RAW))
      end
    rescue ArgumentError, TypeError
      "#{@format} #{values.join(', ')}".strip
    end

    def to_config(read_or_write)
      quoted = @params.map { |param| "\"#{param}\"" }
      "    #{read_or_write}_CONVERSION #{self.class.name.class_name_to_filename} #{quoted.join(' ')}\n"
    end

    private

    def read_arguments(packet, buffer, value_type)
      @arguments.map do |items|
        values = items.map { |item| text(packet.read(item, value_type, buffer)) }
        items.length == 1 ? values[0] : "[#{values.join(', ')}]"
      end
    end

    def text(value)
      value.is_a?(String) ? value.dup.force_encoding('UTF-8').scrub : value
    end
  end
end
