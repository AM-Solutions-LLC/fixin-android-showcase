// Excerpt from fixin for Android's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

class MeasurementUnits {
  const MeasurementUnits({
    required this.temperature,
    required this.distance,
    required this.pressure,
    required this.fuelRate,
  });

  final TemperatureUnit temperature;
  final DistanceUnit    distance;
  final PressureUnit    pressure;
  final FuelRateUnit    fuelRate;

  /// What [region] uses, from CLDR's measurement systems: US customary in the
  /// US, Liberia and Myanmar; the UK's mix — miles, but °C and litres — in
  /// Great Britain; metric everywhere else. Tyre and boost pressure are read
  /// in psi in the UK too.
  factory MeasurementUnits.forRegion(String? region) {
    switch (region?.toUpperCase()) {
      case 'US' || 'LR' || 'MM':
        return const MeasurementUnits(
          temperature: TemperatureUnit.fahrenheit,
          distance:    DistanceUnit.miles,
          pressure:    PressureUnit.psi,
          fuelRate:    FuelRateUnit.gallonsPerHour,
        );
      case 'GB':
        return const MeasurementUnits(
          temperature: TemperatureUnit.celsius,
          distance:    DistanceUnit.miles,
          pressure:    PressureUnit.psi,
          fuelRate:    FuelRateUnit.litersPerHour,
        );
      default:
        return metric;
    }
  }

  static const metric = MeasurementUnits(
    temperature: TemperatureUnit.celsius,
    distance:    DistanceUnit.kilometers,
    pressure:    PressureUnit.kilopascals,
    fuelRate:    FuelRateUnit.litersPerHour,
  );

  /// [value], reported by the reader in the metric [unit], in these units.
  /// Units with no alternative (rpm, %, V, g/s, s, min) come back as they are.
  ({double value, String unit}) convert(double value, String unit) {
    switch (unit) {
      case '°C':
        return temperature == TemperatureUnit.fahrenheit
            ? (value: value * 9 / 5 + 32, unit: '°F')
            : (value: value, unit: unit);
      case 'km/h':
        return distance == DistanceUnit.miles
            ? (value: value * _milesPerKilometer, unit: 'mph')
            : (value: value, unit: unit);
      case 'km':
        return distance == DistanceUnit.miles
            ? (value: value * _milesPerKilometer, unit: 'mi')
            : (value: value, unit: unit);
      case 'kPa':
        return switch (pressure) {
          PressureUnit.psi         => (value: value * _psiPerKilopascal, unit: 'psi'),
          PressureUnit.bar         => (value: value / 100, unit: 'bar'),
          PressureUnit.kilopascals => (value: value, unit: unit),
        };
      case 'L/h':
        return fuelRate == FuelRateUnit.gallonsPerHour
            ? (value: value * _usGallonsPerLiter, unit: 'gal/h')
            : (value: value, unit: unit);
      default:
        return (value: value, unit: unit);
    }
  }

  /// [value] in [unit], converted and formatted as a single string: "224 °F".
  String format(double value, String unit) {
    final shown = convert(value, unit);
    return '${formatReading(shown.value, shown.unit)} ${shown.unit}'.trim();
  }

  static const _milesPerKilometer = 0.621371;
  static const _psiPerKilopascal  = 0.145038;
  static const _usGallonsPerLiter = 0.264172;
