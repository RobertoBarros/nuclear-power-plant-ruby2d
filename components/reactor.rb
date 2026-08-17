module Components
  class Reactor
    AMBIENT_TEMPERATURE = 20.0
    MAX_TEMPERATURE = 1_000.0
    HEATING_ACCELERATION = 3.0
    MAX_HEATING_RATE = 75.0
    COOLING_ACCELERATION = 8.0
    MAX_PASSIVE_COOLING_RATE = 18.0
    MAX_ACTIVE_COOLING_RATE = 90.0

    attr_reader :temperature

    def initialize(gauge)
      @gauge = gauge
      @control_rods_withdrawn = 0.0
      @cooling_power = 0.0
      @temperature = AMBIENT_TEMPERATURE
      @temperature_rate = 0.0
      update_gauge
    end

    def control_rods_withdrawn=(withdrawal)
      @control_rods_withdrawn = withdrawal.clamp(0.0, 1.0)
    end

    def cooling_power=(power)
      @cooling_power = power.clamp(0.0, 1.0)
    end

    def update(delta_time)
      adjust_temperature_rate(delta_time)
      apply_temperature_change(delta_time)
      update_gauge
    end

    private

    def adjust_temperature_rate(delta_time)
      target_rate = target_temperature_rate

      if @temperature_rate < target_rate
        @temperature_rate = [@temperature_rate + HEATING_ACCELERATION * delta_time, target_rate].min
      else
        @temperature_rate = [@temperature_rate - COOLING_ACCELERATION * delta_time, target_rate].max
      end
    end

    def target_temperature_rate
      heating_rate = MAX_HEATING_RATE * @control_rods_withdrawn
      active_cooling_rate = MAX_ACTIVE_COOLING_RATE * @cooling_power
      passive_cooling_rate = @control_rods_withdrawn.positive? ? 0.0 : MAX_PASSIVE_COOLING_RATE

      heating_rate - active_cooling_rate - passive_cooling_rate
    end

    def apply_temperature_change(delta_time)
      @temperature += @temperature_rate * delta_time
      @temperature = @temperature.clamp(AMBIENT_TEMPERATURE, MAX_TEMPERATURE)

      at_lower_limit = @temperature == AMBIENT_TEMPERATURE && @temperature_rate.negative?
      at_upper_limit = @temperature == MAX_TEMPERATURE && @temperature_rate.positive?
      @temperature_rate = 0.0 if at_lower_limit || at_upper_limit
    end

    def update_gauge
      @gauge.temperature = @temperature
    end
  end
end
