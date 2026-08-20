require 'ruby2d'
require_relative 'inertial_value'

module Components
  class Gauge
    CENTER_X = 420
    CENTER_Y = 275
    RADIUS = 120
    MIN_ANGLE = 150
    MAX_ANGLE = 390
    MAX_TEMPERATURE = 1_000.0

    def initialize
      draw_panel
      draw_dial
      draw_ticks
      draw_pointer
      @motion = InertialValue.new(20.0, min: 0.0, max: MAX_TEMPERATURE)
      render_temperature(@motion.value)
    end

    def temperature=(temperature)
      @motion.target = temperature
    end

    def update(delta_time)
      render_temperature(@motion.update(delta_time))
    end

    private

    def render_temperature(temperature)
      value = temperature / MAX_TEMPERATURE
      angle = degrees_to_radians(MIN_ANGLE + (MAX_ANGLE - MIN_ANGLE) * value)

      @pointer.x2 = CENTER_X + Math.cos(angle) * 82
      @pointer.y2 = CENTER_Y + Math.sin(angle) * 82
      @value_text.content = "#{temperature.round} °C"
      @value_text.x = CENTER_X - (@value_text.width / 2.0)
    end

    def draw_panel
      Ruby2D::Rectangle.new(
        x: 285, y: 75, width: 270, height: 360,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )
      Ruby2D::Text.new('TEMPERATURA', x: 346, y: 92, size: 22, color: '#e2e8f0')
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
        inner_radius = index.even? ? 94 : 100

        Ruby2D::Line.new(
          x1: CENTER_X + Math.cos(angle) * inner_radius,
          y1: CENTER_Y + Math.sin(angle) * inner_radius,
          x2: CENTER_X + Math.cos(angle) * 108,
          y2: CENTER_Y + Math.sin(angle) * 108,
          stroke_width: index.even? ? 3 : 2,
          color: index < 7 ? '#38bdf8' : '#fb7185'
        )
      end

      Ruby2D::Text.new('0', x: 324, y: 335, size: 16, color: '#94a3b8')
      Ruby2D::Text.new('500', x: 403, y: 170, size: 16, color: '#94a3b8')
      Ruby2D::Text.new('1000', x: 487, y: 335, size: 16, color: '#94a3b8')
    end

    def draw_pointer
      @pointer = Ruby2D::Line.new(
        x1: CENTER_X, y1: CENTER_Y,
        x2: CENTER_X, y2: CENTER_Y,
        z: 2, stroke_width: 5, color: '#f8fafc'
      )
      Ruby2D::Circle.new(
        x: CENTER_X, y: CENTER_Y, z: 3, radius: 10,
        color: '#f59e0b', stroke_color: '#fef3c7', stroke_width: 2
      )
      @value_text = Ruby2D::Text.new(
        '', x: CENTER_X - 22, y: 365, size: 22, color: '#e2e8f0'
      )
    end

    def degrees_to_radians(degrees)
      degrees * Math::PI / 180
    end
  end
end
