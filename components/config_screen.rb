require 'ruby2d'
require_relative 'config_slider'
require_relative 'gameplay_config'

module Components
  class ConfigScreen
    COLUMN_X = [65, 585].freeze
    ROW_Y = [100, 165, 230, 295, 360, 425, 490, 555].freeze
    SLIDER_WIDTH = 455

    def initialize(config:)
      @config = config
      @open = false
      @elements = []
      @sliders = {}
      draw_open_button
      build_modal
    end

    def open?
      @open
    end

    private

    def draw_open_button
      Ruby2D::Button.new(
        x: 720, y: 400, z: 10, width: 170, height: 28,
        label: 'CONFIGURAÇÕES', label_size: 11,
        color: '#1d4ed8', hover_color: '#2563eb', pressed_color: '#1e3a8a',
        stroke_color: '#bfdbfe', stroke_width: 1
      ) { open }
    end

    def build_modal
      draw_modal_background
      draw_modal_text
      draw_sliders
      draw_actions
    end

    def draw_modal_background
      @backdrop = Ruby2D::Rectangle.new(
        x: 0, y: 0, z: 100, width: 1_145, height: 700,
        color: '#020617', add: false
      )
      @backdrop.on(mouse_down: :left) {}
      @elements << @backdrop
      @elements << Ruby2D::Rectangle.new(
        x: 25, y: 20, z: 101, width: 1_095, height: 660,
        color: '#172033', stroke_color: '#475569', stroke_width: 2, add: false
      )
    end

    def draw_modal_text
      @elements << Ruby2D::Text.new(
        'CONFIGURAÇÃO DE JOGABILIDADE', x: 55, y: 38, z: 102,
        size: 23, color: '#f8fafc', add: false
      )
      @elements << Ruby2D::Text.new(
        'A simulação fica pausada. As alterações só entram em vigor ao salvar.',
        x: 55, y: 70, z: 102, size: 12, color: '#94a3b8', add: false
      )
      @status_text = Ruby2D::Text.new('', x: 55, y: 641, z: 103, size: 11, color: '#fca5a5', add: false)
      @elements << @status_text
    end

    def draw_sliders
      GameplayConfig::DEFINITIONS.each_with_index do |(key, definition), index|
        column = index / ROW_Y.length
        row = index % ROW_Y.length
        @sliders[key] = ConfigSlider.new(
          x: COLUMN_X.fetch(column), y: ROW_Y.fetch(row),
          width: SLIDER_WIDTH, definition: definition
        )
      end
    end

    def draw_actions
      @cancel_button = Ruby2D::Button.new(
        x: 835, y: 625, z: 104, width: 120, height: 34,
        label: 'Cancelar', label_size: 14,
        color: '#475569', hover_color: '#64748b', pressed_color: '#334155',
        stroke_color: '#cbd5e1', stroke_width: 1, add: false
      ) { close }
      @save_button = Ruby2D::Button.new(
        x: 970, y: 625, z: 104, width: 120, height: 34,
        label: 'Salvar', label_size: 14,
        color: '#047857', hover_color: '#059669', pressed_color: '#065f46',
        stroke_color: '#a7f3d0', stroke_width: 1, add: false
      ) { save }
      @elements.concat([@cancel_button, @save_button])
    end

    def open
      @status_text.content = ''
      @sliders.each { |key, slider| slider.value = @config[key] }
      @elements.each(&:add)
      @sliders.each_value(&:add)
      @open = true
    end

    def close
      @elements.each(&:remove)
      @sliders.each_value(&:remove)
      @open = false
    end

    def save
      @config.save(@sliders.transform_values(&:value))
      close
    rescue StandardError => error
      @status_text.content = "Não foi possível salvar: #{error.message}"
    end
  end
end
