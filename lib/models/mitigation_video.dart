class MitigationVideo {
  const MitigationVideo._(this.id);

  final String id;

  static MitigationVideo? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    return id is String && RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id)
        ? MitigationVideo._(id)
        : null;
  }

  Uri get watchUri => Uri.https('www.youtube.com', '/watch', {'v': id});
}
