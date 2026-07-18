Map<String, Object?> readMap(Object? value) {
  if (value is! Map<Object?, Object?>) {
    throw const FormatException('Expected a map.');
  }
  return value.map((Object? key, Object? item) {
    if (key is! String) {
      throw const FormatException('Expected string map keys.');
    }
    return MapEntry<String, Object?>(key, item);
  });
}

List<Object?> readList(Object? value) {
  if (value is! List<Object?>) {
    throw const FormatException('Expected a list.');
  }
  return value;
}

String readString(Object? value, [String fallback = '']) {
  return value is String ? value : fallback;
}

double readDouble(Object? value, [double fallback = 0]) {
  return value is num ? value.toDouble() : fallback;
}

bool readBool(Object? value, [bool fallback = false]) {
  return value is bool ? value : fallback;
}
