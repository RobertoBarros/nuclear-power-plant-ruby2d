require 'ruby2d'

module Components
  class ConfigSlider
    TRACK_OFFSET = 30

    attr_reader :value

    def initialize(x:, y:, width:, definition:)
      @x = x
      @width = width
      @definition = definition
      @elements = []

      draw_label(y)
      draw_track(y + TRACK_OFFSET)
      draw_knob(y + TRACK_OFFSET)
      create_hit_area(y + TRACK_OFFSET)
      self.value = definition[:default]
    end

    def value=(value)
      @value = snap(value)
      progress = (@value - @definition[:min]) / (@definition[:max] - @definition[:min])
      @knob.x = @x + @width * progress
      @value_text.content = formatted_value
      @value_text.x = @x + @width - @value_text.width
    end

    def add
      @elements.each(&:add)
      @hit_area.add
    end

    def remove
      @elements.each(&:remove)
      @hit_area.remove
    end

    private

    def draw_label(y)
      @elements << Ruby2D::Text.new(
        @definition[:label], x: @x, y: y, z: 103,
        size: 13, color: '#e2e8f0', add: false
      )
      @value_text = Ruby2D::Text.new('', y: y, z: 103, size: 13, color: '#93c5fd', add: false)
      @elements << @value_text
    end

    def draw_track(y)
      @elements << Ruby2D::Line.new(
        x1: @x, y1: y, x2: @x + @width, y2: y,
        z: 103, stroke_width: 6, color: '#334155', add: false
      )
    end

    def draw_knob(y)
      @knob = Ruby2D::Circle.new(
        x: @x, y: y, z: 105, radius: 9,
        color: '#38bdf8', stroke_color: '#e0f2fe', stroke_width: 2, add: false
      )
      @elements << @knob
    end

    def create_hit_area(y)
      @hit_area = Ruby2D::Button.new(
        x: @x - 8, y: y - 13, z: 104,
        width: @width + 16, height: 26, add: false
      )
      @hit_area.on(mouse_down: :left) { |event| move_to(event.x) }
      @hit_area.on(drag: :left) { |event| move_to(event.x) }
      @hit_area.remove
    end

    def move_to(mouse_x)
      progress = (mouse_x - @x).clamp(0.0, @width).to_f / @width
      self.value = @definition[:min] + progress * (@definition[:max] - @definition[:min])
    end

    def snap(value)
      value = value.to_f.clamp(@definition[:min], @definition[:max])
      steps = ((value - @definition[:min]) / @definition[:step]).round
      (@definition[:min] + steps * @definition[:step]).round(4)
    end

    def formatted_value
      number = format("%.#{@definition[:decimals]}f", @value)
      @definition[:unit] == 'x' ? "#{number}x" : "#{number} #{@definition[:unit]}"
    end
  end
end
