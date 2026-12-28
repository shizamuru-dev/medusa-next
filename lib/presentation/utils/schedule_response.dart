Map<String, dynamic> scheduleDaysFromResponse(Map<String, dynamic> data) {
  final nested = data['schedule'];
  return nested is Map ? Map<String, dynamic>.from(nested) : data;
}

Iterable<Map<String, dynamic>> classEntries(dynamic dayData) {
  if (dayData is List) {
    return dayData.whereType<Map<Object?, Object?>>().map(
      (entry) => Map<String, dynamic>.from(entry),
    );
  }
  if (dayData is Map) {
    if (dayData.containsKey('classes')) return classEntries(dayData['classes']);
    if (dayData.containsKey('schedule')) {
      return classEntries(dayData['schedule']);
    }
    if (dayData.containsKey('name') || dayData.containsKey('subject')) {
      return [Map<String, dynamic>.from(dayData)];
    }
    return dayData.values.expand(classEntries);
  }
  return const <Map<String, dynamic>>[];
}
