require 'ruby2d'
require_relative 'components/exit_button'

set title: 'Hello World', width: 640, height: 480, background: 'navy'

Text.new(
  'Hello World!',
  x: 200,
  y: 210,
  size: 40,
  color: 'white'
)

Components::ExitButton.new

show
