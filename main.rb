require 'ruby2d'
require_relative 'components/energy_display'
require_relative 'components/exit_button'
require_relative 'components/gauge'
require_relative 'components/power_gauge'
require_relative 'components/pressure_gauge'
require_relative 'components/reactor'
require_relative 'components/slider'
require_relative 'components/visual_test_capture'

set title: 'Nuclear Power Plant', width: 1145, height: 480, background: '#0b1120'

temperature_gauge = Components::Gauge.new
pressure_gauge = Components::PressureGauge.new
power_gauge = Components::PowerGauge.new
energy_display = Components::EnergyDisplay.new
reactor = Components::Reactor.new(
  temperature_gauge: temperature_gauge,
  pressure_gauge: pressure_gauge,
  power_gauge: power_gauge,
  energy_display: energy_display
)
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
