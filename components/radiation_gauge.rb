require 'ruby2d'

module Components
  class RadiationGauge
    PANEL_X = 425
    PANEL_Y = 15
    PANEL_WIDTH = 130
    PANEL_HEIGHT = 45
    TRACK_X = 435
    TRACK_Y = 42
    TRACK_WIDTH = 110
    TRACK_HEIGHT = 8
    MAX_DISPLAY_RADIATION = 100.0

    def initialize
      draw_panel
      draw_track
      self.radiation = 0.0
    end

    def radiation=(radiation)
      @radiation = [radiation, 0.0].max
      @fill.width = TRACK_WIDTH * (@radiation / MAX_DISPLAY_RADIATION).clamp(0.0, 1.0)
      @fill.color = @radiation >= MAX_DISPLAY_RADIATION ? '#ef4444' : '#facc15'
      @value_text.content = format('%.0f mSv', @radiation)
      @value_text.x = PANEL_X + PANEL_WIDTH - 9 - @value_text.width
    end

    private

    def draw_panel
      Ruby2D::Rectangle.new(
        x: PANEL_X, y: PANEL_Y, width: PANEL_WIDTH, height: PANEL_HEIGHT,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )
      Ruby2D::Text.new('RADIAÇÃO', x: PANEL_X + 9, y: 20, size: 8, color: '#facc15')
      @value_text = Ruby2D::Text.new('', y: 20, size: 8, color: '#f8fafc')
    end

    def draw_track
      Ruby2D::Rectangle.new(
        x: TRACK_X, y: TRACK_Y, width: TRACK_WIDTH, height: TRACK_HEIGHT,
        color: '#0f172a'
      )
      @fill = Ruby2D::Rectangle.new(
        x: TRACK_X, y: TRACK_Y, width: 0, height: TRACK_HEIGHT,
        color: '#facc15'
      )
    end
  end
end
