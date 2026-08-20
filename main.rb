require 'ruby2d'
require_relative 'components/day_display'
require_relative 'components/demand_chart'
require_relative 'components/energy_balance_display'
require_relative 'components/exit_button'
require_relative 'components/energy_history_chart'
require_relative 'components/gauge'
require_relative 'components/power_gauge'
require_relative 'components/pressure_gauge'
require_relative 'components/pressure_release_button'
require_relative 'components/reactor'
require_relative 'components/slider'
require_relative 'components/visual_test_capture'

set title: 'Nuclear Power Plant', width: 1145, height: 830, background: '#0b1120'

temperature_gauge = Components::Gauge.new
pressure_gauge = Components::PressureGauge.new
power_gauge = Components::PowerGauge.new
day_display = Components::DayDisplay.new
demand_chart = Components::DemandChart.new
energy_balance_display = Components::EnergyBalanceDisplay.new
energy_history_chart = Components::EnergyHistoryChart.new
reactor = Components::Reactor.new(
  temperature_gauge: temperature_gauge,
  pressure_gauge: pressure_gauge,
  power_gauge: power_gauge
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
pressure_release_button = Components::PressureReleaseButton.new
Components::ExitButton.new
visual_test_capture = Components::VisualTestCapture.new(ENV['VISUAL_TEST_OUTPUT'])

update do |dt|
  if demand_chart.update(dt)
    energy_history_chart.add_day(**energy_balance_display.finish_day)
    day_display.next_day
  end

  simulated_hours = dt * Components::DemandChart::HOURS_PER_DAY / Components::DemandChart::DAY_DURATION
  reactor.emergency_pressure_release = pressure_release_button.active?
  reactor.update(
    dt,
    demand: demand_chart.current_demand
  )
  energy_balance_display.update(
    demand: demand_chart.current_demand,
    production: reactor.power_output,
    elapsed_hours: simulated_hours
  )
  visual_test_capture.update
end

show
