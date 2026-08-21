require 'ruby2d'

module Components
  class DemandChart
    HOURS_PER_DAY = 24.0
    MIN_DEMAND = 20.0
    MAX_DEMAND = 90.0
    SAMPLES_PER_HOUR = 4
    PANEL_X = 15
    PANEL_Y = 450
    PANEL_WIDTH = 1_110
    PANEL_HEIGHT = 235
    PLOT_LEFT = 70
    PLOT_RIGHT = 1_100
    PLOT_TOP = 505
    PLOT_BOTTOM = 645
    BASE_DEMAND = [
      35, 32, 29, 26, 24, 27, 38, 55, 65, 62, 57, 54, 58,
      63, 61, 57, 55, 62, 76, 85, 82, 70, 55, 43, 35
    ].freeze

    attr_reader :current_demand, :daily_required_energy, :day_duration, :required_energy

    def initialize(config:)
      @config = config
      @day_duration = config[:day_duration]
      @elapsed_time = 0.0
      @curve = nil
      @samples = generate_samples
      calculate_required_energy
      draw_panel
      draw_grid
      draw_curve
      draw_marker
      update_marker
    end

    def update(delta_time)
      sync_day_duration
      @elapsed_time += delta_time
      day_started = false

      while @elapsed_time >= @day_duration
        @elapsed_time -= @day_duration
        @samples = generate_samples(previous_demand: @samples.last)
        calculate_required_energy
        draw_curve
        day_started = true
      end

      update_marker
      day_started
    end

    private

    def sync_day_duration
      configured_duration = @config[:day_duration]
      return if configured_duration == @day_duration

      progress = @elapsed_time / @day_duration
      @day_duration = configured_duration
      @elapsed_time = progress * @day_duration
    end

    def generate_samples(previous_demand: nil)
      hourly_demands = BASE_DEMAND.map do |demand|
        (demand + rand(-7.0..7.0)).clamp(MIN_DEMAND, MAX_DEMAND)
      end
      hourly_demands[0] = previous_demand if previous_demand

      (0...(BASE_DEMAND.length - 1)).flat_map do |hour|
        SAMPLES_PER_HOUR.times.map do |step|
          progress = step.to_f / SAMPLES_PER_HOUR
          smooth_progress = (1.0 - Math.cos(Math::PI * progress)) / 2.0
          interpolate(hourly_demands[hour], hourly_demands[hour + 1], smooth_progress)
        end
      end + [hourly_demands.last]
    end

    def calculate_required_energy
      segment_duration = HOURS_PER_DAY / (@samples.length - 1).to_f
      @cumulative_required_energy = @samples.each_cons(2).each_with_object([0.0]) do |(start_demand, end_demand), totals|
        totals << totals.last + (start_demand + end_demand) * segment_duration / 2.0
      end
      @daily_required_energy = @cumulative_required_energy.last
    end

    def draw_panel
      Ruby2D::Rectangle.new(
        x: PANEL_X, y: PANEL_Y, width: PANEL_WIDTH, height: PANEL_HEIGHT,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )
      Ruby2D::Text.new('CONSUMO AO LONGO DO DIA', x: 35, y: 462, size: 18, color: '#e2e8f0')
      @status_text = Ruby2D::Text.new('', y: 460, size: 19, color: '#f8fafc')
    end

    def draw_grid
      [0, 50, 100].each do |megawatts|
        y = demand_y(megawatts)
        Ruby2D::Line.new(
          x1: PLOT_LEFT, y1: y, x2: PLOT_RIGHT, y2: y,
          stroke_width: 1, color: '#334155'
        )
        Ruby2D::Text.new(megawatts.to_s, x: 31, y: y - 8, size: 11, color: '#94a3b8')
      end

      [0, 6, 12, 18, 24].each do |hour|
        x = hour_x(hour)
        Ruby2D::Line.new(
          x1: x, y1: PLOT_TOP, x2: x, y2: PLOT_BOTTOM,
          stroke_width: 1, color: '#334155'
        )
        label = Ruby2D::Text.new(format('%02dh', hour), y: 653, size: 11, color: '#94a3b8')
        label.x = x - (label.width / 2.0)
      end
    end

    def draw_curve
      @curve&.remove
      points = @samples.each_with_index.map do |demand, index|
        progress = index.to_f / (@samples.length - 1)
        [PLOT_LEFT + (PLOT_RIGHT - PLOT_LEFT) * progress, demand_y(demand)]
      end
      @curve = Ruby2D::Polyline.new(points: points, z: 2, stroke_width: 3, color: '#38bdf8')
    end

    def draw_marker
      @playhead = Ruby2D::Line.new(
        x1: PLOT_LEFT, y1: PLOT_TOP, x2: PLOT_LEFT, y2: PLOT_BOTTOM,
        z: 3, stroke_width: 2, color: '#f59e0b'
      )
      @marker = Ruby2D::Circle.new(
        x: PLOT_LEFT, y: PLOT_BOTTOM, z: 4, radius: 6,
        color: '#f59e0b', stroke_color: '#fef3c7', stroke_width: 2
      )
    end

    def update_marker
      day_progress = @elapsed_time / @day_duration
      sample_position = day_progress * (@samples.length - 1)
      sample_index = sample_position.floor
      next_index = [sample_index + 1, @samples.length - 1].min
      @current_demand = interpolate(
        @samples[sample_index], @samples[next_index], sample_position - sample_index
      )
      sample_progress = sample_position - sample_index
      segment_duration = HOURS_PER_DAY / (@samples.length - 1).to_f
      partial_energy = (@samples[sample_index] + @current_demand) * segment_duration * sample_progress / 2.0
      @required_energy = @cumulative_required_energy[sample_index] + partial_energy

      x = PLOT_LEFT + (PLOT_RIGHT - PLOT_LEFT) * day_progress
      @playhead.x1 = x
      @playhead.x2 = x
      @marker.x = x
      @marker.y = demand_y(@current_demand)

      simulated_minutes = (day_progress * HOURS_PER_DAY * 60).floor
      hour, minute = simulated_minutes.divmod(60)
      @status_text.content = format('DEMANDA: %d MW   %02d:%02d', @current_demand.round, hour, minute)
      @status_text.x = PANEL_X + PANEL_WIDTH - 20 - @status_text.width
    end

    def hour_x(hour)
      PLOT_LEFT + (PLOT_RIGHT - PLOT_LEFT) * hour / HOURS_PER_DAY
    end

    def demand_y(demand)
      PLOT_BOTTOM - (PLOT_BOTTOM - PLOT_TOP) * demand / 100.0
    end

    def interpolate(start_value, end_value, progress)
      start_value + (end_value - start_value) * progress
    end
  end
end
