module Components
  class Reactor
    AMBIENT_TEMPERATURE = 20.0
    MAX_TEMPERATURE = 1_000.0
    HEATING_ACCELERATION = 1.5
    MAX_HEATING_RATE = 75.0
    COOLING_ACCELERATION = 4.0
    MAX_PASSIVE_COOLING_RATE = 18.0
    MAX_ACTIVE_COOLING_RATE = 90.0
    MIN_PRESSURE = 0.0
    MAX_PRESSURE = 200.0
    PRESSURE_RESPONSE_RATE = 1.0
    MAX_POWER = 100.0
    attr_reader :energy_produced, :power_output, :pressure, :temperature

    def initialize(temperature_gauge:, pressure_gauge:, power_gauge:, energy_display:)
      @temperature_gauge = temperature_gauge
      @pressure_gauge = pressure_gauge
      @power_gauge = power_gauge
      @energy_display = energy_display
      @control_rods_withdrawn = 0.0
      @cooling_power = 0.0
      @temperature = AMBIENT_TEMPERATURE
      @temperature_rate = 0.0
      @pressure = MIN_PRESSURE
      @power_output = 0.0
      @energy_produced = 0.0
      update_displays
    end

    def control_rods_withdrawn=(withdrawal)
      @control_rods_withdrawn = withdrawal.clamp(0.0, 1.0)
    end

    def cooling_power=(power)
      @cooling_power = power.clamp(0.0, 1.0)
    end

    def update(delta_time, simulated_hours:)
      adjust_temperature_rate(delta_time)
      apply_temperature_change(delta_time)
      update_power_output
      update_pressure(delta_time)
      accumulate_energy(simulated_hours)
      update_displays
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

    def update_pressure(delta_time)
      temperature_ratio = (@temperature - AMBIENT_TEMPERATURE) / (MAX_TEMPERATURE - AMBIENT_TEMPERATURE)
      target_pressure = MAX_PRESSURE * (temperature_ratio - @cooling_power).clamp(0.0, 1.0)
      response = [PRESSURE_RESPONSE_RATE * delta_time, 1.0].min
      @pressure += (target_pressure - @pressure) * response
      @pressure = @pressure.clamp(MIN_PRESSURE, MAX_PRESSURE)
    end

    def update_power_output
      operating_temperature = @temperature - AMBIENT_TEMPERATURE
      temperature_range = MAX_TEMPERATURE - AMBIENT_TEMPERATURE
      @power_output = MAX_POWER * operating_temperature / temperature_range
    end

    def accumulate_energy(simulated_hours)
      @energy_produced += @power_output * simulated_hours
    end

    def update_displays
      @temperature_gauge.temperature = @temperature
      @pressure_gauge.pressure = @pressure
      @power_gauge.power = @power_output
      @energy_display.energy = @energy_produced
    end
  end
end
