module Rtlize
  class RtlProcessor
    require 'sprockets/processing'
    extend Sprockets::Processing

    def initialize(filename, &block)
      @filename = filename
      @source   = block.call
    end

    def render(context, _options)
      self.class.run(@filename, @source, context)
    end

    def self.run(_filename, source, context)
      allowed_extensions = %w[sass css scss]
      asset_filename = asset_filename(context)
      extension = asset_filename.to_s.split('.').length > 1 ? asset_filename.to_s.split('.')[-1] : nil
      if extension && allowed_extensions.include?(extension) && asset_filename.to_s.match(/\.rtl/i)
        Rtlize::RTLizer.transform(source)
      else
        source
      end
    end

    def self.call(input)
      filename = input[:filename]
      source   = input[:data]
      context  = input[:environment].context_class.new(input)

      result = run(filename, source, context)
      context.metadata.merge(data: result)
    end

    private_class_method def self.asset_filename(asset)
      if asset.respond_to?(:filename)
        asset.filename
      else
        asset.pathname.basename
      end
    end
  end
end
