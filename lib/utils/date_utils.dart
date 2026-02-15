String isoToday([DateTime? d]) {
  final dt = d ?? DateTime.now();
  final mm = dt.month.toString().padLeft(2, '0');
  final dd = dt.day.toString().padLeft(2, '0');
  return "${dt.year}-$mm-$dd";
}

String weekStartISO([DateTime? d]) {
  final dt = d ?? DateTime.now();
  final weekday = dt.weekday; // Mon=1..Sun=7
  final start = dt.subtract(Duration(days: weekday - 1));
  return isoToday(DateTime(start.year, start.month, start.day));
}
