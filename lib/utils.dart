String isoToday([DateTime? d]) {
  final dt = d ?? DateTime.now();
  final y = dt.year.toString().padLeft(4, "0");
  final m = dt.month.toString().padLeft(2, "0");
  final day = dt.day.toString().padLeft(2, "0");
  return "$y-$m-$day";
}

DateTime parseISODate(String iso) => DateTime.parse("${iso}T00:00:00");

String weekStartISO([DateTime? d]) {
  final dt = d ?? DateTime.now();
  final weekday = dt.weekday; // 1=Mon
  final monday = dt.subtract(Duration(days: weekday - 1));
  return isoToday(monday);
}

List<double> movingAverage(List<double> values, int window) {
  final out = <double>[];
  for (int i = 0; i < values.length; i++) {
    final start = (i - window + 1) < 0 ? 0 : (i - window + 1);
    final slice = values.sublist(start, i + 1);
    final avg = slice.reduce((a, b) => a + b) / slice.length;
    out.add(avg);
  }
  return out;
}
