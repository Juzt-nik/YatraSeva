class Trip {
  final String id;
  final List<Map<String, dynamic>> legs;
  final DateTime createdAt;

  Trip({
    required this.id,
    required this.legs,
    required this.createdAt,
  });
}
