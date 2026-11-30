// Small helpers for fromJson. A missing or wrong field becomes a
// FormatException instead of a TypeError, so the caller can skip one bad item
// and keep the rest of the list.

T readField<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is T) {
    return value;
  }
  throw FormatException('"$key" should be $T but was ${value.runtimeType}');
}

// JSON numbers like 300 come back as int, so read num and convert
double readDouble(Map<String, dynamic> json, String key) {
  return readField<num>(json, key).toDouble();
}

E readEnum<E extends Enum>(
  Map<String, dynamic> json,
  String key,
  List<E> values,
) {
  final name = readField<String>(json, key);
  for (final value in values) {
    if (value.name == name) {
      return value;
    }
  }
  throw FormatException('"$key" has an unknown value: $name');
}

DateTime readDate(Map<String, dynamic> json, String key) {
  // DateTime.parse already throws a FormatException on bad input
  return DateTime.parse(readField<String>(json, key));
}
