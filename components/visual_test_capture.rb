require 'ruby2d'

module Components
  class VisualTestCapture
    def initialize(output_path)
      @output_path = output_path
    end

    def update
      return if @output_path.nil? || @output_path.empty?

      Ruby2D::Window.screenshot(@output_path)
      Ruby2D::Window.close
      @output_path = nil
    end
  end
end
