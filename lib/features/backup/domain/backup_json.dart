class BackupJson {
  static Map<String, dynamic> object(Object? value, String label) {
    if (value is Map<String, dynamic>) return value;
    throw FormatException('Bagian $label pada cadangan tidak valid');
  }

  static String string(Object? value, String label) {
    if (value is String) return value;
    throw FormatException('Nilai $label pada cadangan tidak valid');
  }

  static bool boolean(Object? value, String label) {
    if (value is bool) return value;
    throw FormatException('Nilai $label pada cadangan tidak valid');
  }

  static int integer(Object? value, String label) {
    if (value is int) return value;
    throw FormatException('Nilai $label pada cadangan tidak valid');
  }

  static int positiveInteger(Object? value, String label) {
    final number = integer(value, label);
    if (number > 0) return number;
    throw FormatException('Nilai $label pada cadangan harus positif');
  }

  static int nonNegativeInteger(Object? value, String label) {
    final number = integer(value, label);
    if (number >= 0) return number;
    throw FormatException('Nilai $label pada cadangan tidak boleh negatif');
  }

  static DateTime dateTime(Object? value, String label) {
    final parsed = DateTime.tryParse(string(value, label));
    if (parsed != null) return parsed;
    throw FormatException('Nilai $label pada cadangan tidak valid');
  }
}
