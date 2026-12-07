/// Konverter satuan — semua faktor terhadap satuan dasar tiap kategori.
class ConverterCategory {
  final String name;
  final List<String> units;
  final Map<String, double> toBase; // faktor ke satuan dasar, kecuali suhu
  final bool isTemperature;
  const ConverterCategory({
    required this.name,
    required this.units,
    required this.toBase,
    this.isTemperature = false,
  });
}

const List<ConverterCategory> converterCategories = [
  ConverterCategory(
    name: 'Panjang',
    units: ['Milimeter', 'Sentimeter', 'Meter', 'Kilometer', 'Inci', 'Kaki', 'Yard', 'Mil'],
    toBase: {
      'Milimeter': 0.001,
      'Sentimeter': 0.01,
      'Meter': 1,
      'Kilometer': 1000,
      'Inci': 0.0254,
      'Kaki': 0.3048,
      'Yard': 0.9144,
      'Mil': 1609.344,
    },
  ),
  ConverterCategory(
    name: 'Berat',
    units: ['Gram', 'Kilogram', 'Ton', 'Ons', 'Pound', 'Miligram'],
    toBase: {
      'Miligram': 0.001,
      'Gram': 1,
      'Kilogram': 1000,
      'Ton': 1000000,
      'Ons': 28.349523125,
      'Pound': 453.59237,
    },
  ),
  ConverterCategory(
    name: 'Suhu',
    units: ['Celsius', 'Fahrenheit', 'Kelvin'],
    toBase: {},
    isTemperature: true,
  ),
  ConverterCategory(
    name: 'Volume',
    units: ['Mililiter', 'Liter', 'Meter kubik', 'Galon', 'Cangkir', 'Sendok makan'],
    toBase: {
      'Mililiter': 0.001,
      'Liter': 1,
      'Meter kubik': 1000,
      'Galon': 3.78541,
      'Cangkir': 0.236588,
      'Sendok makan': 0.0147868,
    },
  ),
  ConverterCategory(
    name: 'Luas',
    units: ['Meter persegi', 'Kilometer persegi', 'Hektar', 'Acre', 'Kaki persegi'],
    toBase: {
      'Meter persegi': 1,
      'Kilometer persegi': 1000000,
      'Hektar': 10000,
      'Acre': 4046.86,
      'Kaki persegi': 0.092903,
    },
  ),
  ConverterCategory(
    name: 'Kecepatan',
    units: ['Meter/detik', 'Km/jam', 'Mil/jam', 'Knot'],
    toBase: {
      'Meter/detik': 1,
      'Km/jam': 0.277778,
      'Mil/jam': 0.44704,
      'Knot': 0.514444,
    },
  ),
  ConverterCategory(
    name: 'Waktu',
    units: ['Detik', 'Menit', 'Jam', 'Hari', 'Minggu'],
    toBase: {
      'Detik': 1,
      'Menit': 60,
      'Jam': 3600,
      'Hari': 86400,
      'Minggu': 604800,
    },
  ),
  ConverterCategory(
    name: 'Data',
    units: ['Byte', 'Kilobyte', 'Megabyte', 'Gigabyte', 'Terabyte'],
    toBase: {
      'Byte': 1,
      'Kilobyte': 1024,
      'Megabyte': 1048576,
      'Gigabyte': 1073741824,
      'Terabyte': 1099511627776,
    },
  ),
];

double convertValue(ConverterCategory cat, double value, String from, String to) {
  if (from == to) return value;
  if (cat.isTemperature) {
    double c;
    if (from == 'Celsius') {
      c = value;
    } else if (from == 'Fahrenheit') {
      c = (value - 32) * 5 / 9;
    } else {
      c = value - 273.15;
    }
    if (to == 'Celsius') return c;
    if (to == 'Fahrenheit') return c * 9 / 5 + 32;
    return c + 273.15;
  }
  final base = value * (cat.toBase[from] ?? 1);
  return base / (cat.toBase[to] ?? 1);
}

/// Logika Programmer: satu nilai integer 64-bit, tampil di 4 basis.
class ProgrammerValue {
  int value = 0;
  String base = 'DEC'; // DEC, HEX, OCT, BIN
  String bitWidth = 'QWORD'; // QWORD 64, DWORD 32, WORD 16, BYTE 8

  int get width {
    switch (bitWidth) {
      case 'DWORD':
        return 32;
      case 'WORD':
        return 16;
      case 'BYTE':
        return 8;
      default:
        return 64;
    }
  }

  int get masked {
    if (width >= 64) return value;
    final mask = (1 << width) - 1;
    return value & mask;
  }

  String get dec => masked.toString();
  String get hex => masked.toRadixString(16).toUpperCase();
  String get oct => masked.toRadixString(8);
  String get bin => masked.toRadixString(2);

  void setFrom(String text, String fromBase) {
    if (text.isEmpty) {
      value = 0;
      return;
    }
    final radix = fromBase == 'HEX'
        ? 16
        : fromBase == 'OCT'
            ? 8
            : fromBase == 'BIN'
                ? 2
                : 10;
    value = int.tryParse(text, radix: radix) ?? 0;
  }
}
