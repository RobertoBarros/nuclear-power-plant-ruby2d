require 'ruby2d'
require_relative 'components/exit_button'
require_relative 'components/gauge'
require_relative 'components/slider'
require_relative 'components/visual_test_capture'

set title: 'Nuclear Power Plant', width: 640, height: 480, background: '#0b1120'

gauge = Components::Gauge.new
Components::Slider.new { |value| gauge.value = value }
Components::ExitButton.new
Components::VisualTestCapture.new(ENV['VISUAL_TEST_OUTPUT'])

show
