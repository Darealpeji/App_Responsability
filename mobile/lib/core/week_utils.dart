String weekKeyOf(DateTime date) {
  final d = DateTime(date.year, date.month, date.day);
  final monday = d.subtract(Duration(days: (d.weekday + 6) % 7));
  return _fmt(monday);
}

String addDaysToWeek(String weekStart, int days) {
  final d = DateTime.parse('${weekStart}T00:00:00');
  return _fmt(d.add(Duration(days: days)));
}

String _fmt(DateTime d) {
  final y = d.year.toString().padLeft(4, "0");
  final m = d.month.toString().padLeft(2, "0");
  final day = d.day.toString().padLeft(2, "0");
  return '$y-$m-$day';
}

String weekLabel(String weekStart) {
  final start = DateTime.parse('${weekStart}T00:00:00');
  final end = start.add(const Duration(days: 6));
  return 'Semaine du ${_short(start)} au ${_short(end)}';
}

String _short(DateTime d) {
  final day = d.day.toString().padLeft(2, "0");
  final m = d.month.toString().padLeft(2, "0");
  return '$day/$m';
}
