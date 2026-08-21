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
    MAX_THERMAL_PRESSURE = 300.0
    PRESSURE_RESPONSE_RATE = 3.0
    PRESSURE_DAMPING = 3.5
    PRESSURE_TEMPERATURE_EXPONENT = 1.35
    PRESSURE_COOLING_EXPONENT = 1.5
    MAX_COOLING_PRESSURE_REDUCTION = 80.0
    PRESSURE_DEMAND_EXPONENT = 1.4
    MAX_GENERATOR_PRESSURE_CONSUMPTION = 30.0
    POWER_PRESSURE_CONSUMPTION_EXPONENT = 1.25
    MAX_POWER_PRESSURE_CONSUMPTION = 15.0
    EMERGENCY_PRESSURE_RELEASE_RATE = 120.0
    RADIATION_PER_RELEASED_BAR = 0.5
    PRESSURE_RELEASE_RECOVERY_RATE = 0.15
    PRESSURE_AVAILABILITY_EXPONENT = 0.5
    MAX_POWER = 100.0
    POWER_RESPONSE_RATE = 10.0
    POWER_DAMPING = 6.0
    POWER_DEMAND_EXPONENT = 1.15
    POWER_PRESSURE_EXPONENT = 0.65
    PRESSURE_POWER_GAIN = 1.3
    MIN_POWER_PRESSURE_RESPONSE = 0.2
    attr_reader :control_rods_withdrawn, :cooling_power, :power_output,
                :pressure, :radiation, :temperature

    def initialize(temperature_gauge:, pressure_gauge:, power_gauge:)
      @temperature_gauge = temperature_gauge
      @pressure_gauge = pressure_gauge
      @power_gauge = power_gauge
      @control_rods_withdrawn = 0.0
      @cooling_power = 0.0
      @emergency_pressure_release = false
      @pressure_recovery = 1.0
      @temperature = AMBIENT_TEMPERATURE
      @temperature_rate = 0.0
      @pressure = MIN_PRESSURE
      @pressure_rate = 0.0
      @radiation = 0.0
      @power_output = 0.0
      @power_rate = 0.0
      update_displays(0.0)
    end

    def control_rods_withdrawn=(withdrawal)
      @control_rods_withdrawn = withdrawal.clamp(0.0, 1.0)
    end

    def cooling_power=(power)
      @cooling_power = power.clamp(0.0, 1.0)
    end

    def emergency_pressure_release=(active)
      @pressure_rate = 0.0 if @emergency_pressure_release && !active
      @pressure_recovery = 0.0 if active
      @emergency_pressure_release = active
    end

    def update(delta_time, demand:)
      adjust_temperature_rate(delta_time)
      apply_temperature_change(delta_time)
      update_pressure(delta_time, demand)
      update_power_output(delta_time, demand)
      update_displays(delta_time)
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

    def update_pressure(delta_time, demand)
      temperature_ratio = (@temperature - AMBIENT_TEMPERATURE) / (MAX_TEMPERATURE - AMBIENT_TEMPERATURE)
      thermal_pressure = MAX_THERMAL_PRESSURE * temperature_ratio**PRESSURE_TEMPERATURE_EXPONENT
      cooling_pressure = MAX_COOLING_PRESSURE_REDUCTION * @cooling_power**PRESSURE_COOLING_EXPONENT
      target_pressure = (thermal_pressure - cooling_pressure).clamp(MIN_PRESSURE, MAX_THERMAL_PRESSURE)
      demand_ratio = demand.clamp(0.0, MAX_POWER) / MAX_POWER
      power_ratio = @power_output / MAX_POWER
      pressure_ratio = @pressure / MAX_PRESSURE
      pressure_consumption = MAX_GENERATOR_PRESSURE_CONSUMPTION * demand_ratio**PRESSURE_DEMAND_EXPONENT
      pressure_consumption += MAX_POWER_PRESSURE_CONSUMPTION * power_ratio**POWER_PRESSURE_CONSUMPTION_EXPONENT
      pressure_consumption *= pressure_ratio**PRESSURE_AVAILABILITY_EXPONENT
      @pressure_recovery = [@pressure_recovery + PRESSURE_RELEASE_RECOVERY_RATE * delta_time, 1.0].min
      pressure_generation = (target_pressure - @pressure) * PRESSURE_RESPONSE_RATE
      pressure_generation *= @pressure_recovery if pressure_generation.positive?
      pressure_acceleration = pressure_generation
      pressure_acceleration -= @pressure_rate * PRESSURE_DAMPING + pressure_consumption
      @pressure_rate += pressure_acceleration * delta_time
      @pressure += @pressure_rate * delta_time
      @pressure = @pressure.clamp(MIN_PRESSURE, MAX_PRESSURE)
      release_pressure(delta_time) if @emergency_pressure_release

      at_lower_limit = @pressure == MIN_PRESSURE && @pressure_rate.negative?
      at_upper_limit = @pressure == MAX_PRESSURE && @pressure_rate.positive?
      @pressure_rate = 0.0 if at_lower_limit || at_upper_limit
    end

    def release_pressure(delta_time)
      released_pressure = [EMERGENCY_PRESSURE_RELEASE_RATE * delta_time, @pressure].min
      @pressure -= released_pressure
      @radiation += released_pressure * RADIATION_PER_RELEASED_BAR
    end

    def update_power_output(delta_time, demand)
      pressure_ratio = @pressure / MAX_PRESSURE
      demand_ratio = demand.clamp(0.0, MAX_POWER) / MAX_POWER
      pressure_capacity = MAX_POWER * PRESSURE_POWER_GAIN
      pressure_capacity *= pressure_ratio**POWER_PRESSURE_EXPONENT
      remaining_capacity = 1.0 - demand_ratio**POWER_DEMAND_EXPONENT
      target_power = pressure_capacity * remaining_capacity
      pressure_response = MIN_POWER_PRESSURE_RESPONSE
      pressure_response += (1.0 - MIN_POWER_PRESSURE_RESPONSE) * pressure_ratio**POWER_PRESSURE_EXPONENT
      @power_rate = [@power_rate, 0.0].min if @pressure.zero?
      power_acceleration = (target_power - @power_output) * POWER_RESPONSE_RATE * pressure_response
      power_acceleration -= @power_rate * POWER_DAMPING
      @power_rate += power_acceleration * delta_time
      @power_output += @power_rate * delta_time
      @power_output = @power_output.clamp(0.0, MAX_POWER)

      at_lower_limit = @power_output.zero? && @power_rate.negative?
      at_upper_limit = @power_output == MAX_POWER && @power_rate.positive?
      @power_rate = 0.0 if at_lower_limit || at_upper_limit
    end

    def update_displays(delta_time)
      @temperature_gauge.temperature = @temperature
      @pressure_gauge.pressure = @pressure
      @power_gauge.power = @power_output
      @temperature_gauge.update(delta_time)
      @pressure_gauge.update(delta_time)
      @power_gauge.update(delta_time)
    end
  end
end
