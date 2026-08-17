require 'ruby2d'

module Components
  class ExitButton < Ruby2D::Button
    def initialize
      super(
        x: 1057,
        y: 12,
        width: 76,
        height: 36,
        label: 'Sair',
        color: '#b91c1c',
        hover_color: '#dc2626',
        pressed_color: '#991b1b',
        stroke_color: 'white',
        stroke_width: 1,
        label_size: 18
      ) { Ruby2D::Window.close }
    end
  end
end
