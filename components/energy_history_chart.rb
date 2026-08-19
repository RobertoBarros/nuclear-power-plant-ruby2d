require 'ruby2d'

module Components
  class EnergyHistoryChart
    MAX_BALANCE = 2_400.0
    VISIBLE_DAYS = 12
    PANEL_X = 15
    PANEL_Y = 700
    PANEL_WIDTH = 1_110
    PANEL_HEIGHT = 115
    PLOT_LEFT = 55
    PLOT_RIGHT = 1_105
    ZERO_Y = 762
    MAX_BAR_HEIGHT = 28

    def initialize
      @days = []
      @start_index = 0
      @objects = []
      draw_panel
      draw_empty_state
    end

    def add_day(required:, produced:, balance:)
      @days << { required: required, produced: produced, balance: balance }
      @start_index = [@days.length - VISIBLE_DAYS, 0].max
      render_days
    end

    private

    def draw_panel
      @panel = Ruby2D::Rectangle.new(
        x: PANEL_X, y: PANEL_Y, width: PANEL_WIDTH, height: PANEL_HEIGHT,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )
      Ruby2D::Text.new('HISTÓRICO DE SALDO DIÁRIO', x: 35, y: 707, size: 15, color: '#e2e8f0')
      Ruby2D::Text.new('ROLE PARA VER OUTROS DIAS', x: 907, y: 710, size: 10, color: '#94a3b8')
      Ruby2D::Line.new(
        x1: PLOT_LEFT, y1: ZERO_Y, x2: PLOT_RIGHT, y2: ZERO_Y,
        stroke_width: 1, color: '#64748b'
      )
      @panel.on :mouse_scroll do |event|
        scroll(event.delta_y.positive? ? -1 : 1)
      end
    end

    def draw_empty_state
      clear_objects
      @objects << Ruby2D::Text.new(
        'O RESULTADO DO PRIMEIRO DIA APARECERÁ AQUI',
        x: 385, y: 779, size: 11, color: '#64748b'
      )
    end

    def render_days
      return draw_empty_state if @days.empty?

      clear_objects
      slot_width = (PLOT_RIGHT - PLOT_LEFT).to_f / VISIBLE_DAYS
      visible_days.each_with_index do |day, index|
        center_x = PLOT_LEFT + slot_width * (index + 0.5)
        draw_day(day, center_x, slot_width, @start_index + index + 1)
      end
    end

    def draw_day(day, center_x, slot_width, day_number)
      balance = day.fetch(:balance)
      height = MAX_BAR_HEIGHT * (balance.abs / MAX_BALANCE).clamp(0.0, 1.0)
      height = 1 if height < 1
      y = balance >= 0 ? ZERO_Y - height : ZERO_Y
      color = balance >= 0 ? '#34d399' : '#fb7185'
      width = slot_width * 0.55

      @objects << Ruby2D::Rectangle.new(
        x: center_x - (width / 2.0), y: y, width: width, height: height,
        color: color
      )
      value = Ruby2D::Text.new(format('%+.0f', balance), y: balance >= 0 ? 733 : 770, size: 9, color: color)
      value.x = center_x - (value.width / 2.0)
      @objects << value
      label = Ruby2D::Text.new("D#{day_number}", y: 797, size: 9, color: '#94a3b8')
      label.x = center_x - (label.width / 2.0)
      @objects << label
    end

    def visible_days
      @days.slice(@start_index, VISIBLE_DAYS) || []
    end

    def scroll(direction)
      maximum_start = [@days.length - VISIBLE_DAYS, 0].max
      new_index = (@start_index + direction).clamp(0, maximum_start)
      return if new_index == @start_index

      @start_index = new_index
      render_days
    end

    def clear_objects
      @objects.each(&:remove)
      @objects.clear
    end
  end
end
