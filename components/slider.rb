require 'ruby2d'

module Components
  class Slider
    PANEL_WIDTH = 125
    TRACK_TOP = 170
    TRACK_BOTTOM = 365

    attr_reader :value

    def initialize(x:, title:, title_size:, top_label:, bottom_label:, knob_color:, knob_stroke_color:, &on_change)
      @panel_x = x
      @track_x = x + (PANEL_WIDTH / 2.0)
      @title = title
      @title_size = title_size
      @top_label = top_label
      @bottom_label = bottom_label
      @knob_color = knob_color
      @knob_stroke_color = knob_stroke_color
      @value = 0.0
      @applied_value = 0.0
      @on_change = on_change

      draw_panel
      draw_track
      draw_applied_marker
      draw_knob
    end

    def applied_value=(value)
      @applied_value = value.clamp(0.0, 1.0)
      y = value_y(@applied_value)
      @applied_marker.y1 = y
      @applied_marker.y2 = y
    end

    private

    def draw_panel
      Ruby2D::Rectangle.new(
        x: @panel_x, y: 75, width: PANEL_WIDTH, height: 360,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )

      draw_centered_text(@title, y: 96, size: @title_size, color: '#e2e8f0')
      draw_centered_text(@top_label, y: 126, size: 11, color: '#94a3b8')
      draw_centered_text(@bottom_label, y: 397, size: 11, color: '#94a3b8')
    end

    def draw_track
      Ruby2D::Line.new(
        x1: @track_x, y1: TRACK_TOP, x2: @track_x, y2: TRACK_BOTTOM,
        stroke_width: 10, color: '#0f172a'
      )
      Ruby2D::Circle.new(x: @track_x, y: TRACK_TOP, radius: 5, color: '#0f172a')
      Ruby2D::Circle.new(x: @track_x, y: TRACK_BOTTOM, radius: 5, color: '#0f172a')
    end

    def draw_knob
      @knob = Ruby2D::Circle.new(
        x: @track_x,
        y: knob_y,
        z: 2,
        radius: 19,
        color: @knob_color,
        stroke_color: @knob_stroke_color,
        stroke_width: 3
      )
      @knob.on(drag: :left) { |event| move_to(event.y) }
    end

    def draw_applied_marker
      y = value_y(@applied_value)
      @applied_marker = Ruby2D::Line.new(
        x1: @track_x - 27, y1: y, x2: @track_x + 27, y2: y,
        z: 1, stroke_width: 4, color: '#f8fafc'
      )
    end

    def move_to(mouse_y)
      @knob.y = mouse_y.clamp(TRACK_TOP, TRACK_BOTTOM)
      @value = (TRACK_BOTTOM - @knob.y).to_f / (TRACK_BOTTOM - TRACK_TOP)
      @on_change&.call(@value)
    end

    def knob_y
      value_y(@value)
    end

    def value_y(value)
      TRACK_BOTTOM - (value * (TRACK_BOTTOM - TRACK_TOP))
    end

    def draw_centered_text(content, y:, size:, color:)
      text = Ruby2D::Text.new(content, y: y, size: size, color: color)
      text.x = @track_x - (text.width / 2.0)
    end
  end
end
