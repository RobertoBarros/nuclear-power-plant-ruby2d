require 'ruby2d'

module Components
  class PressureReleaseButton < Ruby2D::Button
    def initialize
      @active = false

      super(
        x: 590,
        y: 400,
        width: 230,
        height: 28,
        label: 'SEGURE: ALÍVIO DE PRESSÃO',
        color: '#b91c1c',
        hover_color: '#dc2626',
        pressed_color: '#7f1d1d',
        stroke_color: '#fecaca',
        stroke_width: 1,
        label_size: 11
      )

      on(mouse_down: :left) { @active = true }
      on(mouse_held: :left) { @active = true }
      on(mouse_up: :left) { @active = false }
    end

    def active?
      active = @active
      @active = false
      active
    end
  end
end
