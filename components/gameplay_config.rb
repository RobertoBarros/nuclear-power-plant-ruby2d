require 'fileutils'
require 'json'

module Components
  class GameplayConfig
    DEFAULT_PATH = File.expand_path('../config/gameplay.json', __dir__)
    DEFINITIONS = {
      day_duration: {
        label: 'Duração do dia', unit: 's', default: 180.0, min: 60.0, max: 600.0, step: 10.0, decimals: 0
      },
      heating_acceleration: {
        label: 'Aceleração de aquecimento', unit: '°C/s²', default: 1.5, min: 0.5, max: 5.0, step: 0.1, decimals: 1
      },
      max_heating_rate: {
        label: 'Aquecimento máximo', unit: '°C/s', default: 75.0, min: 25.0, max: 150.0, step: 1.0, decimals: 0
      },
      cooling_acceleration: {
        label: 'Aceleração de resfriamento', unit: '°C/s²', default: 4.0, min: 0.5, max: 10.0, step: 0.1, decimals: 1
      },
      max_active_cooling_rate: {
        label: 'Resfriamento máximo', unit: '°C/s', default: 90.0, min: 30.0, max: 180.0, step: 1.0, decimals: 0
      },
      max_thermal_pressure: {
        label: 'Pressão térmica máxima', unit: 'bar', default: 300.0, min: 200.0, max: 500.0, step: 5.0, decimals: 0
      },
      pressure_response_rate: {
        label: 'Resposta da pressão', unit: 'x', default: 3.0, min: 0.5, max: 8.0, step: 0.1, decimals: 1
      },
      pressure_damping: {
        label: 'Amortecimento da pressão', unit: 'x', default: 3.5, min: 0.5, max: 10.0, step: 0.1, decimals: 1
      },
      max_generator_pressure_consumption: {
        label: 'Consumo pela demanda', unit: 'x', default: 30.0, min: 0.0, max: 60.0, step: 1.0, decimals: 0
      },
      power_response_rate: {
        label: 'Resposta da potência', unit: 'x', default: 10.0, min: 1.0, max: 20.0, step: 0.5, decimals: 1
      },
      power_damping: {
        label: 'Amortecimento da potência', unit: 'x', default: 6.0, min: 1.0, max: 12.0, step: 0.5, decimals: 1
      },
      pressure_power_gain: {
        label: 'Ganho de potência da pressão', unit: 'x', default: 1.3, min: 0.5, max: 2.0, step: 0.05, decimals: 2
      },
      emergency_pressure_release_rate: {
        label: 'Velocidade do alívio', unit: 'bar/s', default: 120.0, min: 30.0, max: 240.0, step: 5.0, decimals: 0
      },
      radiation_per_released_bar: {
        label: 'Radiação por bar aliviado', unit: 'mSv/bar', default: 0.5, min: 0.0, max: 2.0, step: 0.05, decimals: 2
      },
      max_operator_response_multiplier: {
        label: 'Atraso máximo do operador', unit: 'x', default: 10.0, min: 1.0, max: 20.0, step: 0.5, decimals: 1
      }
    }.freeze

    attr_reader :path

    def initialize(path: DEFAULT_PATH)
      @path = path
      @values = load_values
    end

    def [](key)
      @values.fetch(key)
    end

    def values
      @values.dup
    end

    def save(values)
      normalized = normalize(values)
      FileUtils.mkdir_p(File.dirname(@path))
      temporary_path = "#{@path}.tmp"
      File.write(temporary_path, JSON.pretty_generate(stringify_keys(normalized)) + "\n")
      File.rename(temporary_path, @path)
      @values = normalized
    ensure
      File.delete(temporary_path) if defined?(temporary_path) && File.exist?(temporary_path)
    end

    private

    def load_values
      return defaults unless File.exist?(@path)

      parsed = JSON.parse(File.read(@path))
      raise TypeError, 'a configuração deve ser um objeto JSON' unless parsed.is_a?(Hash)

      normalize(parsed)
    rescue JSON::ParserError, TypeError, SystemCallError => error
      warn "Configuração de jogabilidade ignorada: #{error.message}"
      defaults
    end

    def normalize(values)
      DEFINITIONS.each_with_object({}) do |(key, definition), normalized|
        raw_value = values.fetch(key, values.fetch(key.to_s, definition[:default]))
        normalized[key] = normalize_value(raw_value, definition)
      end
    end

    def normalize_value(value, definition)
      number = Float(value)
      raise TypeError, "valor inválido para #{definition[:label]}" unless number.finite?

      number = number.clamp(definition[:min], definition[:max])
      steps = ((number - definition[:min]) / definition[:step]).round
      (definition[:min] + steps * definition[:step]).clamp(definition[:min], definition[:max]).round(4)
    rescue ArgumentError
      definition[:default]
    end

    def defaults
      DEFINITIONS.transform_values { |definition| definition[:default] }
    end

    def stringify_keys(values)
      values.transform_keys(&:to_s)
    end
  end
end
