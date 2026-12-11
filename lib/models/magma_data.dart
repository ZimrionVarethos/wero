class MagmaData {
  const MagmaData({
    required this.items,
    required this.fetchedAt,
    required this.expiresAt,
    required this.stale,
    this.offline = false,
  });
  final List<Map<String, dynamic>> items;
  final DateTime fetchedAt;
  final DateTime expiresAt;
  final bool stale;
  final bool offline;

  factory MagmaData.fromJson(
    Map<String, dynamic> json, {
    bool offline = false,
  }) {
    if (json['success'] != true || json['data'] is! List) {
      throw const FormatException('Data MAGMA tidak valid');
    }
    final expires = DateTime.parse(json['expiresAt'] as String);
    return MagmaData(
      items: (json['data'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList(),
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      expiresAt: expires,
      stale:
          offline || json['stale'] == true || DateTime.now().isAfter(expires),
      offline: offline,
    );
  }
}
