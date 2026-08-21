require 'ruby2d'
require_relative 'components/day_display'
require_relative 'components/config_screen'
require_relative 'components/demand_chart'
require_relative 'components/energy_balance_display'
require_relative 'components/exit_button'
require_relative 'components/gauge'
require_relative 'components/gameplay_config'
require_relative 'components/operator'
require_relative 'components/power_gauge'
require_relative 'components/pressure_gauge'
require_relative 'components/pressure_release_button'
require_relative 'components/radiation_gauge'
require_relative 'components/reactor'
require_relative 'components/slider'
require_relative 'components/visual_test_capture'

set title: 'Nuclear Power Plant', width: 1145, height: 700, background: '#0b1120'

temperature_gauge = Components::Gauge.new
pressure_gauge = Components::PressureGauge.new
power_gauge = Components::PowerGauge.new
gameplay_config = Components::GameplayConfig.new
demand_chart = Components::DemandChart.new(config: gameplay_config)
energy_balance_display = Components::EnergyBalanceDisplay.new(
  daily_required_energy: demand_chart.daily_required_energy
)
reactor = Components::Reactor.new(
  temperature_gauge: temperature_gauge,
  pressure_gauge: pressure_gauge,
  power_gauge: power_gauge,
  config: gameplay_config
)
day_display = Components::DayDisplay.new
radiation_gauge = Components::RadiationGauge.new
operator = Components::Operator.new(reactor: reactor, config: gameplay_config)
rods_slider = Components::Slider.new(
  x: 15,
  title: 'BARRAS DE CONTROLE', title_size: 10,
  top_label: 'RETIRADAS', bottom_label: 'INSERIDAS',
  knob_color: '#f59e0b', knob_stroke_color: '#fef3c7'
) { |withdrawal| operator.request_rods(withdrawal) }
cooling_slider = Components::Slider.new(
  x: 145,
  title: 'RESFRIAMENTO', title_size: 12,
  top_label: 'MÁXIMO', bottom_label: 'DESLIGADO',
  knob_color: '#38bdf8', knob_stroke_color: '#e0f2fe'
) { |power| operator.request_cooling(power) }
pressure_release_button = Components::PressureReleaseButton.new
config_screen = Components::ConfigScreen.new(config: gameplay_config)
Components::ExitButton.new
visual_test_capture = Components::VisualTestCapture.new(ENV['VISUAL_TEST_OUTPUT'])

update do |dt|
  if config_screen.open?
    visual_test_capture.update
    next
  end

  if demand_chart.update(dt)
    energy_balance_display.reset(daily_required_energy: demand_chart.daily_required_energy)
    day_display.next_day
  end

  simulated_hours = dt * Components::DemandChart::HOURS_PER_DAY / demand_chart.day_duration
  reactor.emergency_pressure_release = pressure_release_button.active?
  reactor.update(
    dt,
    demand: demand_chart.current_demand
  )
  operator.update(dt)
  rods_slider.applied_value = reactor.control_rods_withdrawn
  cooling_slider.applied_value = reactor.cooling_power
  radiation_gauge.radiation = reactor.radiation
  radiation_gauge.update(dt)
  energy_balance_display.update(
    required_energy: demand_chart.required_energy,
    production: reactor.power_output,
    elapsed_hours: simulated_hours
  )
  visual_test_capture.update
end

show
