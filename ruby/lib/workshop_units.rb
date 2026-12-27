# frozen_string_literal: true

# Unit conversions used in a workshop.
#
#   WorkshopUnits.convert(100, "Nm", "lbf.ft").round(2)              # => 73.76
#   WorkshopUnits.format_fraction(WorkshopUnits.nearest_fraction(10).first)  # => "25/64"
module WorkshopUnits
  VERSION = "1.0.0"

  INCH = 0.0254
  LB = 0.45359237
  G = 9.80665
  LBF = LB * G
  private_constant :INCH, :LB, :G, :LBF

  # Factor to the base unit of each quantity. Exact by definition where possible.
  UNITS = {
    torque: { "Nm" => 1.0, "kgf.m" => G, "kgf.cm" => G / 100, "lbf.ft" => LBF * 12 * INCH, "lbf.in" => LBF * INCH },
    pressure: { "Pa" => 1.0, "kPa" => 1e3, "MPa" => 1e6, "bar" => 1e5, "psi" => LBF / INCH**2,
                "atm" => 101_325.0, "at" => G * 1e4 },
    flow: { "l/min" => 1.0, "l/s" => 60.0, "m3/h" => 1000.0 / 60, "cfm" => (12 * INCH)**3 * 1000 },
    power: { "W" => 1.0, "kW" => 1e3, "PS" => 75 * G, "hp" => 550 * LBF * 12 * INCH },
    mass: { "kg" => 1.0, "g" => 1e-3, "t" => 1e3, "lb" => LB, "oz" => LB / 16, "short-ton" => 2000 * LB },
    length: { "mm" => 1e-3, "cm" => 1e-2, "m" => 1.0, "in" => INCH, "ft" => 12 * INCH }
  }.each_value(&:freeze).freeze

  # Other common spellings, in lower case.
  ALIASES = {
    "n.m" => "Nm", "n-m" => "Nm", "kgm" => "kgf.m", "kgcm" => "kgf.cm",
    "kg.m" => "kgf.m", "kg.cm" => "kgf.cm", "ftlb" => "lbf.ft", "ft-lb" => "lbf.ft",
    "ft.lb" => "lbf.ft", "lb-ft" => "lbf.ft", "lb.ft" => "lbf.ft", "lbft" => "lbf.ft",
    "inlb" => "lbf.in", "in-lb" => "lbf.in", "in.lb" => "lbf.in", "lb-in" => "lbf.in",
    "lpm" => "l/min", "lps" => "l/s", "m3h" => "m3/h", "ft3/min" => "cfm",
    "inch" => "in", "\"" => "in", "lbs" => "lb"
  }.freeze

  NUMBER = %r{\A([+-]?)(?:(?:(\d+)[ -])?(\d+)/(\d+)|(\d+(?:\.\d+)?|\.\d+))\z}.freeze
  private_constant :NUMBER

  module_function

  # Reads 12.5, 12,5, 3/8, 1-3/8 or "1 3/8".
  # @param text [String]
  # @return [Float]
  # @raise [ArgumentError] if the text is not a number
  def parse_number(text)
    match = NUMBER.match(text.strip.tr(",", "."))
    raise ArgumentError, "not a number: #{text}" if match.nil? || match[4].to_s.match?(/\A0+\z/)

    value = match[5] ? match[5].to_f : match[2].to_i + match[3].to_f / match[4].to_i
    match[1] == "-" ? -value : value
  end

  # Finds a unit written in any common way.
  # @param unit [String] for example "ft-lb"
  # @return [Array(Symbol, String)] quantity and unit name
  # @raise [ArgumentError] if the unit is unknown or could mean two units
  def find(unit)
    key = ALIASES.fetch(unit.downcase, unit)
    UNITS.each { |quantity, units| return [quantity, key] if units.key?(key) }
    hits = UNITS.flat_map do |quantity, units|
      units.keys.select { |name| name.casecmp?(key) }.map { |name| [quantity, name] }
    end
    raise ArgumentError, "unknown unit: #{unit}" unless hits.length == 1

    hits.first
  end

  # Converts a value between two units of the same quantity.
  # @param value [Numeric]
  # @param source [String] unit of the value
  # @param target [String] unit you want
  # @return [Float]
  # @raise [ArgumentError] if a unit is unknown or the quantities differ
  def convert(value, source, target)
    from_quantity, from = find(source)
    to_quantity, to = find(target)
    raise ArgumentError, "cannot convert #{from_quantity} to #{to_quantity}" unless from_quantity == to_quantity

    Float(value) * UNITS[from_quantity][from] / UNITS[to_quantity][to]
  end

  # Converts a value to every other unit of its quantity.
  # @param value [Numeric]
  # @param source [String] unit of the value
  # @return [Hash{String => Float}]
  def convert_all(value, source)
    quantity, unit = find(source)
    UNITS[quantity].keys.reject { |name| name == unit }.to_h { |name| [name, convert(value, unit, name)] }
  end

  # Nearest inch fraction to a length.
  # @param millimetres [Numeric]
  # @param denominator [Integer] finest fraction, for example 64 for 1/64
  # @return [Array(Rational, Float)] the fraction and how much longer it is, in millimetres
  # @raise [ArgumentError] if the denominator is below 1
  def nearest_fraction(millimetres, denominator = 64)
    raise ArgumentError, "denominator must be at least 1" if denominator < 1

    millimetres = Float(millimetres)
    raise ArgumentError, "length must be finite" unless millimetres.finite?

    fraction = Rational((millimetres / 25.4 * denominator).round(half: :even), denominator)
    [fraction, fraction.to_f * 25.4 - millimetres]
  end

  # Writes a fraction the way it is marked on tools, for example "1 3/8".
  # @param fraction [Rational]
  # @return [String]
  def format_fraction(fraction)
    sign = fraction.negative? ? "-" : ""
    whole, rest = fraction.numerator.abs.divmod(fraction.denominator)
    return "#{sign}#{whole}" if rest.zero?

    "#{sign}#{"#{whole} " unless whole.zero?}#{rest}/#{fraction.denominator}"
  end
end
