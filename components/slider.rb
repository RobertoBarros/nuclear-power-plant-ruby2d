require 'ruby2d'

module Components
  class Slider
    TRACK_TOP = 145
    TRACK_BOTTOM = 365

    attr_reader :value

    def initialize(&on_change)
      @value = 0.5
      @on_change = on_change

      draw_panel
      draw_track
      draw_knob
    end

    private

    def draw_panel
      Ruby2D::Rectangle.new(
        x: 70, y: 75, width: 190, height: 360,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )

      Ruby2D::Text.new('CONTROLE', x: 110, y: 92, size: 22, color: '#e2e8f0')
      Ruby2D::Text.new('100%', x: 105, y: TRACK_TOP - 12, size: 15, color: '#94a3b8')
      Ruby2D::Text.new('0%', x: 115, y: TRACK_BOTTOM - 12, size: 15, color: '#94a3b8')
    end

    def draw_track
      Ruby2D::Line.new(
        x1: 165, y1: TRACK_TOP, x2: 165, y2: TRACK_BOTTOM,
        stroke_width: 10, color: '#0f172a'
      )
      Ruby2D::Circle.new(x: 165, y: TRACK_TOP, radius: 5, color: '#0f172a')
      Ruby2D::Circle.new(x: 165, y: TRACK_BOTTOM, radius: 5, color: '#0f172a')
    end

    def draw_knob
      @knob = Ruby2D::Circle.new(
        x: 165,
        y: knob_y,
        z: 2,
        radius: 19,
        color: '#f59e0b',
        stroke_color: '#fef3c7',
        stroke_width: 3
      )
      @knob.on(drag: :left) { |event| move_to(event.y) }
    end

    def move_to(mouse_y)
      @knob.y = mouse_y.clamp(TRACK_TOP, TRACK_BOTTOM)
      @value = (TRACK_BOTTOM - @knob.y).to_f / (TRACK_BOTTOM - TRACK_TOP)
      @on_change&.call(@value)
    end

    def knob_y
      TRACK_BOTTOM - (@value * (TRACK_BOTTOM - TRACK_TOP))
    end
  end
end
