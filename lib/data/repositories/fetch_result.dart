// fromCache is true when the server couldn't be reached and the list comes
// from the last saved response. The screens show the offline banner then.
typedef FetchResult<T> = ({List<T> items, bool fromCache});

// One broken item shouldn't hide the whole list, so it gets skipped
List<T> parseItems<T>(
  List<Map<String, dynamic>> json,
  T Function(Map<String, dynamic>) fromJson,
) {
  final items = <T>[];
  for (final item in json) {
    try {
      items.add(fromJson(item));
    } on FormatException {
      continue;
    }
  }
  return items;
}
