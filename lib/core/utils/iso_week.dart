String isoWeek(DateTime local) {
  final date = DateTime.utc(local.year, local.month, local.day);
  final thursday = date.add(Duration(days: 4 - date.weekday));
  final week = 1 + thursday.difference(DateTime.utc(thursday.year)).inDays ~/ 7;
  return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
}
