require 'ruby2d'

module Components
  class EnergyBalanceDisplay
    MAX_DAILY_ENERGY = 2_400.0
    PANEL_X = 570
    PANEL_Y = 15
    PANEL_WIDTH = 470
    PANEL_HEIGHT = 45
    TRACK_X = 670
    TRACK_WIDTH = 245
    TRACK_HEIGHT = 9

    attr_reader :produced_energy, :required_energy

    def initialize
      @required_energy = 0.0
      @produced_energy = 0.0
      draw_panel
      draw_bars
      update_display
    end

    def update(demand:, production:, elapsed_hours:)
      @required_energy += demand * elapsed_hours
      @produced_energy += production * elapsed_hours
      update_display
    end

    def finish_day
      result = {
        required: @required_energy,
        produced: @produced_energy,
        balance: @produced_energy - @required_energy
      }
      @required_energy = 0.0
      @produced_energy = 0.0
      update_display
      result
    end

    private

    def draw_panel
      Ruby2D::Rectangle.new(
        x: PANEL_X, y: PANEL_Y, width: PANEL_WIDTH, height: PANEL_HEIGHT,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )
      Ruby2D::Text.new('NECESSÁRIO', x: 582, y: 18, size: 10, color: '#93c5fd')
      Ruby2D::Text.new('PRODUZIDO', x: 582, y: 37, size: 10, color: '#e2e8f0')
    end

    def draw_bars
      Ruby2D::Rectangle.new(x: TRACK_X, y: 23, width: TRACK_WIDTH, height: TRACK_HEIGHT, color: '#0f172a')
      Ruby2D::Rectangle.new(x: TRACK_X, y: 42, width: TRACK_WIDTH, height: TRACK_HEIGHT, color: '#0f172a')
      @required_bar = Ruby2D::Rectangle.new(x: TRACK_X, y: 23, width: 0, height: TRACK_HEIGHT, color: '#38bdf8')
      @produced_bar = Ruby2D::Rectangle.new(x: TRACK_X, y: 42, width: 0, height: TRACK_HEIGHT, color: '#34d399')
      @required_text = Ruby2D::Text.new('', y: 18, size: 10, color: '#f8fafc')
      @produced_text = Ruby2D::Text.new('', y: 37, size: 10, color: '#f8fafc')
    end

    def update_display
      @required_bar.width = bar_width(@required_energy)
      @produced_bar.width = bar_width(@produced_energy)
      @produced_bar.color = @produced_energy >= @required_energy ? '#34d399' : '#fb7185'
      update_value_text(@required_text, @required_energy)
      update_value_text(@produced_text, @produced_energy)
    end

    def bar_width(energy)
      TRACK_WIDTH * (energy / MAX_DAILY_ENERGY).clamp(0.0, 1.0)
    end

    def update_value_text(text, energy)
      text.content = format('%.1f MWh', energy)
      text.x = PANEL_X + PANEL_WIDTH - 10 - text.width
    end
  end
end
