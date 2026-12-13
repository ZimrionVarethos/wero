import 'dart:convert';

import 'package:wero/models/user_profile.dart';

final class DisasterEvent {
  const DisasterEvent({
    required this.id,
    required this.source,
    required this.sourceEventId,
    required this.disasterType,
    required this.severity,
    this.magnitude,
    this.depthKm,
    required this.headline,
    this.message,
    this.occurredAt,
    this.sourceUrl,
    this.regionId,
    this.targetType = 'ALL',
    this.targetRegionIds = const [],
    this.targetRegions = const [],
  });

  final String id;
  final String source;
  final String sourceEventId;
  final String disasterType;
  final String severity;
  final double? magnitude;
  final double? depthKm;
  final String headline;
  final String? message;
  final DateTime? occurredAt;
  final String? sourceUrl;
  final String? regionId;
  final String targetType;
  final List<String> targetRegionIds;
  final List<String> targetRegions;

  bool get isAwas => severity == 'AWAS';
  bool get isSiaga => severity == 'SIAGA';
  bool get isWaspada => severity == 'WASPADA';
  bool get isInfo => severity == 'INFO';

  bool isTargetedFor(UserProfile? profile) {
    if (targetType == 'ALL') {
      return true;
    }

    if (targetType != 'SPECIFIC') return false;
    final hasTargets =
        targetRegionIds.isNotEmpty ||
        targetRegions.isNotEmpty ||
        (regionId != null && regionId!.isNotEmpty);
    if (!hasTargets) {
      return false;
    }

    if (profile == null) {
      return false;
    }

    if (profile.regionId != null && profile.regionId!.isNotEmpty) {
      if (targetRegionIds.isNotEmpty || regionId != null) {
        return profile.regionId == regionId ||
            targetRegionIds.contains(profile.regionId);
      }
    }
    if (targetRegionIds.isNotEmpty || regionId != null) return false;

    if (profile.regionName != null && profile.regionName!.trim().isNotEmpty) {
      final userReg = profile.regionName!.trim().toLowerCase();

      for (final tr in targetRegions) {
        final t = tr.trim().toLowerCase();
        if (t.isNotEmpty && t == userReg) {
          return true;
        }
      }
    }

    return false;
  }

  factory DisasterEvent.fromJson(Map<String, dynamic> json) {
    final rawSeverity = ((json['severity'] as String?) ?? 'INFO').toUpperCase();
    final normalizedSeverity = switch (rawSeverity) {
      'CRITICAL' || 'AWAS' => 'AWAS',
      'WARNING' || 'SIAGA' => 'SIAGA',
      'ADVISORY' || 'WASPADA' => 'WASPADA',
      'AMAN' => 'AMAN',
      _ => 'INFO',
    };

    Map<String, dynamic> payload = {};
    final rawPayload = json['source_payload'];
    if (rawPayload is Map<String, dynamic>) {
      payload = rawPayload;
    } else if (rawPayload is Map) {
      payload = Map<String, dynamic>.from(rawPayload);
    } else if (rawPayload is String && rawPayload.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPayload);
        if (decoded is Map<String, dynamic>) {
          payload = decoded;
        } else if (decoded is Map) {
          payload = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    final targetType =
        (payload['target_type'] as String?) ??
        (json['target_type'] as String?) ??
        (json['region_id'] != null ? 'SPECIFIC' : 'ALL');

    final targetRegionIds =
        ((payload['target_region_ids'] ?? json['target_region_ids']) as List?)
            ?.map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toList() ??
        <String>[];

    final targetRegions =
        ((payload['target_regions'] ?? json['target_regions']) as List?)
            ?.map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toList() ??
        <String>[];

    final mainRegId = json['region_id'] as String?;
    if (mainRegId != null &&
        mainRegId.isNotEmpty &&
        !targetRegionIds.contains(mainRegId)) {
      targetRegionIds.add(mainRegId);
    }

    return DisasterEvent(
      id: json['id'] as String,
      source: (json['source'] as String?) ?? 'BMKG',
      sourceEventId: (json['source_event_id'] as String?) ?? '',
      disasterType: (json['disaster_type'] as String?) ?? 'Peringatan',
      severity: normalizedSeverity,
      magnitude: (json['magnitude'] as num?)?.toDouble(),
      depthKm: (json['depth_km'] as num?)?.toDouble(),
      headline: (json['headline'] as String?) ?? '',
      message: (payload['message'] as String?) ?? (json['message'] as String?),
      occurredAt: json['occurred_at'] != null
          ? DateTime.tryParse(json['occurred_at'] as String)
          : null,
      sourceUrl: json['source_url'] as String?,
      regionId: mainRegId,
      targetType: targetType,
      targetRegionIds: targetRegionIds,
      targetRegions: targetRegions,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'source': source,
    'source_event_id': sourceEventId,
    'disaster_type': disasterType,
    'severity': severity,
    'magnitude': magnitude,
    'depth_km': depthKm,
    'headline': headline,
    'message': message,
    'occurred_at': occurredAt?.toIso8601String(),
    'source_url': sourceUrl,
    'region_id': regionId,
    'target_type': targetType,
    'target_region_ids': targetRegionIds,
    'target_regions': targetRegions,
  };
}
