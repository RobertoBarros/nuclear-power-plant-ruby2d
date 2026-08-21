require 'ruby2d'
require_relative 'inertial_value'

module Components
  class RadiationGauge
    CENTER_X = 1_015
    CENTER_Y = 275
    RADIUS = 88
    MIN_ANGLE = 150
    MAX_ANGLE = 390
    MAX_DISPLAY_RADIATION = 100.0

    def initialize
      @radiation = 0.0
      draw_panel
      draw_dial
      draw_ticks
      draw_pointer
      @motion = InertialValue.new(0.0, min: 0.0, max: MAX_DISPLAY_RADIATION)
      render_radiation(@motion.value)
    end

    def radiation=(radiation)
      @radiation = [radiation, 0.0].max
      @motion.target = @radiation
    end

    def update(delta_time)
      render_radiation(@motion.update(delta_time))
    end

    private

    def render_radiation(display_radiation)
      value = display_radiation / MAX_DISPLAY_RADIATION
      angle = degrees_to_radians(MIN_ANGLE + (MAX_ANGLE - MIN_ANGLE) * value)

      @pointer.x2 = CENTER_X + Math.cos(angle) * 60
      @pointer.y2 = CENTER_Y + Math.sin(angle) * 60
      @value_text.content = format('%.0f mSv', @radiation)
      @value_text.x = CENTER_X - (@value_text.width / 2.0)
    end

    def draw_panel
      Ruby2D::Rectangle.new(
        x: 915, y: 75, width: 200, height: 360,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )
      title = Ruby2D::Text.new('RADIAÇÃO', y: 92, size: 17, color: '#e2e8f0')
      title.x = CENTER_X - (title.width / 2.0)
    end

    def draw_dial
      Ruby2D::Circle.new(
        x: CENTER_X, y: CENTER_Y, radius: RADIUS,
        color: '#0f172a', stroke_color: '#475569', stroke_width: 3
      )
    end

    def draw_ticks
      11.times do |index|
        angle = degrees_to_radians(MIN_ANGLE + index * 24)
        inner_radius = index.even? ? 68 : 73

        Ruby2D::Line.new(
          x1: CENTER_X + Math.cos(angle) * inner_radius,
          y1: CENTER_Y + Math.sin(angle) * inner_radius,
          x2: CENTER_X + Math.cos(angle) * 80,
          y2: CENTER_Y + Math.sin(angle) * 80,
          stroke_width: index.even? ? 3 : 2,
          color: index < 7 ? '#facc15' : '#ef4444'
        )
      end

      Ruby2D::Text.new('0', x: 945, y: 330, size: 13, color: '#94a3b8')
      Ruby2D::Text.new('50', x: 1_007, y: 198, size: 13, color: '#94a3b8')
      Ruby2D::Text.new('100', x: 1_063, y: 330, size: 13, color: '#94a3b8')
    end

    def draw_pointer
      @pointer = Ruby2D::Line.new(
        x1: CENTER_X, y1: CENTER_Y,
        x2: CENTER_X, y2: CENTER_Y,
        z: 2, stroke_width: 5, color: '#f8fafc'
      )
      Ruby2D::Circle.new(
        x: CENTER_X, y: CENTER_Y, z: 3, radius: 8,
        color: '#facc15', stroke_color: '#fef9c3', stroke_width: 2
      )
      @value_text = Ruby2D::Text.new(
        '', x: CENTER_X - 22, y: 365, size: 20, color: '#e2e8f0'
      )
    end

    def degrees_to_radians(degrees)
      degrees * Math::PI / 180
    end
  end
end
