require 'ruby2d'

module Components
  class EnergyDisplay
    PANEL_X = 15
    PANEL_WIDTH = 540
    RIGHT_PADDING = 20

    def initialize
      Ruby2D::Rectangle.new(
        x: PANEL_X, y: 15, width: PANEL_WIDTH, height: 45,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )
      Ruby2D::Text.new('ENERGIA PRODUZIDA', x: 30, y: 27, size: 16, color: '#c4b5fd')
      @value_text = Ruby2D::Text.new('', y: 24, size: 19, color: '#f8fafc')
      self.energy = 0.0
    end

    def energy=(megawatt_hours)
      @value_text.content = format('%.3f MWh', megawatt_hours)
      @value_text.x = PANEL_X + PANEL_WIDTH - RIGHT_PADDING - @value_text.width
    end
  end
end
