class FamilySnapshot<T> {
  const FamilySnapshot({
    required this.items,
    this.fromCache = false,
    this.syncedAt,
  });
  final List<T> items;
  final bool fromCache;
  final DateTime? syncedAt;
}
