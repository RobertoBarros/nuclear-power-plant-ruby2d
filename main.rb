require 'ruby2d'
require_relative 'components/exit_button'
require_relative 'components/gauge'
require_relative 'components/reactor'
require_relative 'components/slider'
require_relative 'components/visual_test_capture'

set title: 'Nuclear Power Plant', width: 640, height: 480, background: '#0b1120'

gauge = Components::Gauge.new
reactor = Components::Reactor.new(gauge)
Components::Slider.new(
  x: 15,
  title: 'BARRAS DE CONTROLE', title_size: 10,
  top_label: 'RETIRADAS', bottom_label: 'INSERIDAS',
  knob_color: '#f59e0b', knob_stroke_color: '#fef3c7'
) { |withdrawal| reactor.control_rods_withdrawn = withdrawal }
Components::Slider.new(
  x: 145,
  title: 'RESFRIAMENTO', title_size: 12,
  top_label: 'MÁXIMO', bottom_label: 'DESLIGADO',
  knob_color: '#38bdf8', knob_stroke_color: '#e0f2fe'
) { |power| reactor.cooling_power = power }
Components::ExitButton.new
visual_test_capture = Components::VisualTestCapture.new(ENV['VISUAL_TEST_OUTPUT'])

update do |dt|
  reactor.update(dt)
  visual_test_capture.update
end

show
