require 'tmpdir'
require 'stringio'
require_relative '../components/gameplay_config'

def assert_equal(expected, actual)
  raise "Esperado #{expected.inspect}, recebido #{actual.inspect}" unless expected == actual
end

Dir.mktmpdir do |directory|
  config = Components::GameplayConfig.new(path: File.join(directory, 'gameplay.json'))

  assert_equal 180.0, config[:day_duration]
  assert_equal 1.3, config[:pressure_power_gain]
end

Dir.mktmpdir do |directory|
  path = File.join(directory, 'gameplay.json')
  config = Components::GameplayConfig.new(path: path)

  config.save(config.values.merge(day_duration: 999, pressure_power_gain: 1.34))
  reloaded = Components::GameplayConfig.new(path: path)

  assert_equal 600.0, reloaded[:day_duration]
  assert_equal 1.35, reloaded[:pressure_power_gain]
end

Dir.mktmpdir do |directory|
  path = File.join(directory, 'gameplay.json')
  File.write(path, '{')

  previous_stderr = $stderr
  captured_stderr = StringIO.new
  $stderr = captured_stderr
  config = Components::GameplayConfig.new(path: path)
  assert_equal 180.0, config[:day_duration]
  raise 'Aviso esperado não foi emitido' unless captured_stderr.string.include?('Configuração de jogabilidade ignorada')
ensure
  $stderr = previous_stderr
end

puts 'GameplayConfig: OK'
