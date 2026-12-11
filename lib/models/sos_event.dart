/// SOS event domain model corresponding to public.sos_events.
final class SosEvent {
  const SosEvent({
    required this.id,
    required this.victimId,
    required this.mode,
    required this.status,
    this.stage = 1,
    this.isStale = false,
    this.lastConfirmedAt,
    this.responderStatuses = const [],
    this.note,
    this.latitude,
    this.longitude,
    this.accuracyM,
    required this.createdAt,
    this.resolvedAt,
  });

  final String id;
  final String victimId;
  final String mode; // 'PUBLIC' | 'PRIVATE'
  final String
  status; // 'ACTIVE' | 'CLAIMED' | 'RESOLVED' | 'CANCELLED' | 'EXPIRED'
  final int stage;
  final bool isStale;
  final DateTime? lastConfirmedAt;
  final List<String> responderStatuses;
  final String? note;
  final double? latitude;
  final double? longitude;
  final double? accuracyM;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  bool get isActive => status == 'ACTIVE' || status == 'CLAIMED';
  bool get isClaimed => status == 'CLAIMED';
  bool get isPublic => mode == 'PUBLIC';

  String get residentStatus {
    switch (status) {
      case 'RESOLVED':
        return 'Bantuan selesai';
      case 'CANCELLED':
        return 'SOS dibatalkan';
      case 'EXPIRED':
        return 'SOS kedaluwarsa';
    }
    if (responderStatuses.contains('ARRIVED')) return 'Relawan sudah tiba';
    if (responderStatuses.contains('EN_ROUTE')) {
      return 'Relawan sudah berangkat';
    }
    if (responderStatuses.contains('ACCEPTED')) return 'Tim menerima tugas';
    if (responderStatuses.contains('OFFERED')) return 'Menunggu jawaban tim';
    if (isClaimed) return 'Penugasan sedang diproses';
    return 'Tercatat di posko';
  }

  factory SosEvent.fromJson(Map<String, dynamic> json) {
    return SosEvent(
      id: json['id'] as String,
      isStale: json['is_stale'] == true,
      lastConfirmedAt: DateTime.tryParse(
        json['last_confirmed_at'] as String? ?? '',
      ),
      victimId: (json['victim_id'] as String?) ?? '',
      mode: (json['mode'] as String?) ?? 'PUBLIC',
      status: (json['status'] as String?) ?? 'ACTIVE',
      stage: (json['stage'] as num?)?.toInt() ?? 1,
      responderStatuses: [
        for (final claim in json['responder_claims'] as List? ?? const [])
          if (claim is Map && claim['status'] is String)
            claim['status'] as String,
      ],
      note: json['note'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      accuracyM: (json['accuracy_m'] as num?)?.toDouble(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      resolvedAt: json['resolved_at'] != null
          ? DateTime.tryParse(json['resolved_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'is_stale': isStale,
    'last_confirmed_at': lastConfirmedAt?.toIso8601String(),
    'victim_id': victimId,
    'mode': mode,
    'status': status,
    'stage': stage,
    'responder_claims': responderStatuses
        .map((status) => {'status': status})
        .toList(),
    'note': note,
    'latitude': latitude,
    'longitude': longitude,
    'accuracy_m': accuracyM,
    'created_at': createdAt.toIso8601String(),
    'resolved_at': resolvedAt?.toIso8601String(),
  };
}
