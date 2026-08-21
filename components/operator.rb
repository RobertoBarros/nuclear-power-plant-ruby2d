require 'ruby2d'

module Components
  class Operator
    PANEL_X = 165
    PANEL_Y = 15
    PANEL_WIDTH = 390
    PANEL_HEIGHT = 45
    MAX_RADIATION_EFFECT = 100.0
    DIALOGUE_DURATION = 4.0
    EPSILON = 0.0001
    DIALOGUES = [
      [0.0, ['DETECTEI LIBERAÇÃO RADIOATIVA.', '']],
      [50.0, ['EXPOSIÇÃO ELEVADA.', 'MINHA RESPOSTA ESTÁ MAIS LENTA.']],
      [100.0, ['DOSE CRÍTICA.', 'VOU MANTER OS CONTROLES.']]
    ].freeze

    attr_reader :response_multiplier

    def initialize(reactor:, config:)
      @reactor = reactor
      @config = config
      @targets = {
        rods: reactor.control_rods_withdrawn,
        cooling: reactor.cooling_power
      }
      @queue = []
      @active_control = nil
      @radiation = reactor.radiation
      @response_multiplier = 1.0
      @triggered_dialogues = []
      @dialogue_queue = []
      @dialogue = nil
      @dialogue_time = 0.0
      draw_panel
      draw_avatar
      draw_text
      render
    end

    def request_rods(withdrawal)
      enqueue(:rods, withdrawal)
    end

    def request_cooling(power)
      enqueue(:cooling, power)
    end

    def update(delta_time)
      @radiation = @reactor.radiation
      radiation_ratio = (@radiation / MAX_RADIATION_EFFECT).clamp(0.0, 1.0)
      maximum_multiplier = @config[:max_operator_response_multiplier]
      @response_multiplier = 1.0 + (maximum_multiplier - 1.0) * radiation_ratio
      queue_dialogues
      update_dialogue(delta_time)
      @active_control ||= @queue.shift
      execute_active_command(delta_time)
      render
    end

    private

    def enqueue(control, value)
      target = value.clamp(0.0, 1.0)
      @targets[control] = target
      return if control == @active_control

      if (current_value(control) - target).abs <= EPSILON
        @queue.delete(control)
      elsif !@queue.include?(control)
        @queue << control
      end
    end

    def execute_active_command(delta_time)
      return unless @active_control

      current = current_value(@active_control)
      target = @targets.fetch(@active_control)
      maximum_step = [delta_time, 0.0].max / @response_multiplier
      change = (target - current).clamp(-maximum_step, maximum_step)
      applied = current + change
      apply_value(@active_control, applied)
      @active_control = nil if (applied - target).abs <= EPSILON
    end

    def current_value(control)
      control == :rods ? @reactor.control_rods_withdrawn : @reactor.cooling_power
    end

    def apply_value(control, value)
      if control == :rods
        @reactor.control_rods_withdrawn = value
      else
        @reactor.cooling_power = value
      end
    end

    def queue_dialogues
      DIALOGUES.each_with_index do |(threshold, lines), index|
        reached = threshold.zero? ? @radiation.positive? : @radiation >= threshold
        next unless reached
        next if @triggered_dialogues.include?(index)

        @triggered_dialogues << index
        @dialogue_queue << lines
      end
    end

    def update_dialogue(delta_time)
      if @dialogue
        @dialogue_time -= delta_time
        @dialogue = nil if @dialogue_time <= 0.0
      end

      return if @dialogue || @dialogue_queue.empty?

      @dialogue = @dialogue_queue.shift
      @dialogue_time = DIALOGUE_DURATION
    end

    def draw_panel
      Ruby2D::Rectangle.new(
        x: PANEL_X, y: PANEL_Y, width: PANEL_WIDTH, height: PANEL_HEIGHT,
        color: '#172033', stroke_color: '#334155', stroke_width: 2
      )
    end

    def draw_avatar
      Ruby2D::Rectangle.new(x: 175, y: 40, width: 24, height: 14, color: '#2563eb')
      @face = Ruby2D::Circle.new(
        x: 187, y: 30, radius: 9,
        color: '#fdba74', stroke_color: '#f8fafc', stroke_width: 1
      )
      Ruby2D::Line.new(x1: 178, y1: 27, x2: 178, y2: 36, stroke_width: 2, color: '#94a3b8')
      Ruby2D::Circle.new(x: 178, y: 36, radius: 2, color: '#94a3b8')
    end

    def draw_text
      Ruby2D::Text.new('ALEX', x: 210, y: 18, size: 8, color: '#93c5fd')
      @status_text = Ruby2D::Text.new('', x: 210, y: 31, size: 8, color: '#f8fafc')
      @detail_text = Ruby2D::Text.new('', x: 210, y: 44, size: 8, color: '#94a3b8')
    end

    def render
      if @dialogue
        @status_text.content = @dialogue.first
        @detail_text.content = @dialogue.last
      else
        @status_text.content = status
        @detail_text.content = format('RESPOSTA %.1fx', @response_multiplier)
      end

      debilitated = @radiation >= 50.0
      @status_text.color = debilitated ? '#fca5a5' : '#f8fafc'
      @face.color = debilitated ? '#fca5a5' : '#fdba74'
    end

    def status
      return 'DEBILITADO' if @radiation >= 50.0
      return 'EXECUTANDO' if @active_control || !@queue.empty?

      'PRONTO'
    end
  end
end
