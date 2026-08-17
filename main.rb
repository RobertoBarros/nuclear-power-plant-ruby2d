require 'ruby2d'
require_relative 'components/exit_button'
require_relative 'components/gauge'
require_relative 'components/slider'

set title: 'Nuclear Power Plant', width: 640, height: 480, background: '#0b1120'

gauge = Components::Gauge.new
Components::Slider.new { |value| gauge.value = value }
Components::ExitButton.new

show
