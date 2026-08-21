require 'ruby2d'

module Components
  class DayDisplay
    PANEL_X = 15
    PANEL_WIDTH = 140
    RIGHT_PADDING = 12

    attr_reader :day

    def initialize
      @day = 1
      Ruby2D::Rectangle.new(
        x: PANEL_X, y: 15, width: PANEL_WIDTH, height: 45,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )
      Ruby2D::Text.new('DIA ATUAL', x: 27, y: 20, size: 10, color: '#c4b5fd')
      @value_text = Ruby2D::Text.new('', y: 36, size: 13, color: '#f8fafc')
      update_display
    end

    def next_day
      @day += 1
      update_display
    end

    private

    def update_display
      @value_text.content = "DIA #{@day}"
      @value_text.x = PANEL_X + PANEL_WIDTH - RIGHT_PADDING - @value_text.width
    end
  end
end
