require 'ruby2d'

module Components
  class VisualTestCapture
    def initialize(output_path)
      return if output_path.nil? || output_path.empty?

      Ruby2D::Window.update do
        Ruby2D::Window.screenshot(output_path)
        Ruby2D::Window.close
      end
    end
  end
end
