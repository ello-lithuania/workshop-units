# frozen_string_literal: true

require "minitest/autorun"
require "workshop_units"

# Expected numbers come from the Python version in ../../src.
class WorkshopUnitsTest < Minitest::Test
  CONVERSIONS = [
    ["Nm", "kgf.m", 0.7647871597334462],
    ["Nm", "kgf.cm", 76.47871597334462],
    ["Nm", "lbf.ft", 5.5317161195794915],
    ["Nm", "lbf.in", 66.3805934349539],
    ["Pa", "kPa", 0.0075],
    ["Pa", "MPa", 7.5e-06],
    ["Pa", "bar", 7.5e-05],
    ["Pa", "psi", 0.0010877830329765691],
    ["Pa", "atm", 7.401924500370096e-05],
    ["Pa", "at", 7.647871597334461e-05],
    ["l/min", "l/s", 0.125],
    ["l/min", "m3/h", 0.44999999999999996],
    ["l/min", "cfm", 0.26486000041116453],
    ["W", "kW", 0.0075],
    ["W", "PS", 0.010197162129779282],
    ["W", "hp", 0.010057665671962712],
    ["kg", "g", 7500.0],
    ["kg", "t", 0.0075],
    ["kg", "lb", 16.534669663865817],
    ["kg", "oz", 264.55471462185307],
    ["kg", "short-ton", 0.00826733483193291],
    ["mm", "cm", 0.75],
    ["mm", "m", 0.0075],
    ["mm", "in", 0.2952755905511811],
    ["mm", "ft", 0.024606299212598427],
  ].freeze

  def test_conversions
    CONVERSIONS.each do |from, to, expected|
      assert_in_delta expected, WorkshopUnits.convert(7.5, from, to), expected * 1e-12, "#{from} to #{to}"
      assert_in_delta 7.5, WorkshopUnits.convert(expected, to, from), 1e-11, "#{to} to #{from}"
    end
    assert_equal %w[mm cm m ft], WorkshopUnits.convert_all(1, "in").keys
  end

  def test_names
    assert_equal [:torque, "lbf.ft"], WorkshopUnits.find("Ft-Lb")
    assert_equal [:pressure, "MPa"], WorkshopUnits.find("mpa")
    assert_equal [:length, "in"], WorkshopUnits.find('"')
    WorkshopUnits::ALIASES.each { |name, unit| assert_equal unit, WorkshopUnits.find(name).last }
    assert_raises(ArgumentError) { WorkshopUnits.find("parsec") }
    assert_raises(ArgumentError) { WorkshopUnits.convert(1, "Nm", "bar") }
  end

  def test_numbers
    { "12.5" => 12.5, "12,5" => 12.5, "3/8" => 0.375, "1-3/8" => 1.375, "1 3/8" => 1.375, "-1/2" => -0.5, ".5" => 0.5 }
      .each { |text, value| assert_in_delta value, WorkshopUnits.parse_number(text), 1e-12, text }
    ["", "x", "1/0", "1/", "3/8/2", "1.2.3"].each do |bad|
      assert_raises(ArgumentError, bad) { WorkshopUnits.parse_number(bad) }
    end
  end

  def test_fractions
    assert_equal "25/64", WorkshopUnits.format_fraction(WorkshopUnits.nearest_fraction(10, 64).first)
    assert_equal "1 3/8", WorkshopUnits.format_fraction(WorkshopUnits.nearest_fraction(34.925, 64).first)
    assert_equal "1", WorkshopUnits.format_fraction(WorkshopUnits.nearest_fraction(25.4, 64).first)
    assert_equal "-1/2", WorkshopUnits.format_fraction(WorkshopUnits.nearest_fraction(-13, 32).first)
    assert_equal "0", WorkshopUnits.format_fraction(WorkshopUnits.nearest_fraction(0, 64).first)
    assert_equal "11/16", WorkshopUnits.format_fraction(WorkshopUnits.nearest_fraction(17, 16).first)
    assert_in_delta -0.078125, WorkshopUnits.nearest_fraction(10).last, 1e-12
    assert_raises(ArgumentError) { WorkshopUnits.nearest_fraction(10, 0) }
    assert_raises(ArgumentError) { WorkshopUnits.nearest_fraction(Float::NAN) }
  end
end
