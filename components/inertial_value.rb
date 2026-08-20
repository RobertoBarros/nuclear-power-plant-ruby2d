module Components
  class InertialValue
    RESPONSE = 24.0
    DAMPING = 10.0
    MAX_DELTA_TIME = 0.1
    MAX_STEP = 1.0 / 120.0

    attr_reader :value

    def initialize(value, min:, max:, response: RESPONSE, damping: DAMPING)
      @min = min
      @max = max
      @response = response
      @damping = damping
      @value = value.clamp(@min, @max)
      @target = @value
      @velocity = 0.0
    end

    def target=(target)
      @target = target.clamp(@min, @max)
    end

    def update(delta_time)
      remaining_time = delta_time.clamp(0.0, MAX_DELTA_TIME)

      while remaining_time.positive?
        step = [remaining_time, MAX_STEP].min
        acceleration = (@target - @value) * @response - @velocity * @damping
        @velocity += acceleration * step
        @value += @velocity * step
        remaining_time -= step
      end

      @value = @value.clamp(@min, @max)
    end
  end
end
