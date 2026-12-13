import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../core/errors/app_exceptions.dart';
import '../models/emergency_contact.dart';
import '../models/family_checkin.dart';
import '../models/family_snapshot.dart';
import '../utils/family_sharing.dart';

class FamilyService {
  FamilyService(this._client) : _userId = _client?.auth.currentUser?.id;
  final SupabaseClient? _client;
  final String? _userId;

  SupabaseClient _authenticated() {
    if (_client == null ||
        _userId == null ||
        _client.auth.currentUser?.id != _userId) {
      throw const AppAuthException('Masuk untuk mengelola data kerabat.');
    }
    return _client;
  }

  String _cacheKey(String kind) => 'wero_family_v2_${kind}_$_userId';

  Future<Map<String, dynamic>?> _readCache(String kind) async {
    _authenticated();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey(kind));
      if (raw == null) return null;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      if (data['owner'] != _userId ||
          data['rows'] is! List ||
          DateTime.tryParse(data['syncedAt'] as String? ?? '') == null) {
        return null;
      }
      _authenticated();
      return data;
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCache(String kind, Map<String, dynamic> data) async {
    try {
      _authenticated();
      final prefs = await SharedPreferences.getInstance();
      _authenticated();
      await prefs.setString(_cacheKey(kind), jsonEncode(data));
    } catch (_) {}
  }

  Future<FamilySnapshot<T>> _load<T>(
    String kind,
    Future<List<Map<String, dynamic>>> Function(SupabaseClient) request,
    T Function(Map<String, dynamic>) parse,
  ) async {
    final client = _authenticated();
    try {
      final rows = await request(client).timeout(const Duration(seconds: 12));
      _authenticated();
      final items = rows.map(parse).toList();
      final time = DateTime.now().toUtc();
      await _writeCache(kind, {
        'owner': _userId,
        'syncedAt': time.toIso8601String(),
        'rows': rows,
      });
      return FamilySnapshot(items: items, syncedAt: time);
    } catch (error) {
      _authenticated();
      if (error is PostgrestException &&
          ['42501', 'PGRST301', 'PGRST302'].contains(error.code)) {
        throw const PermissionDeniedException(
          'Data kerabat belum dapat diakses. Masuk kembali atau hubungi pengelola.',
        );
      }
      final cached = await _readCache(kind);
      if (cached != null) {
        try {
          final rows = (cached['rows'] as List).cast<Map<String, dynamic>>();
          return FamilySnapshot(
            items: rows.map(parse).toList(),
            fromCache: true,
            syncedAt: DateTime.parse(cached['syncedAt'] as String),
          );
        } catch (_) {}
      }
      throw const ServerException(
        'Data kerabat belum dapat dimuat. Periksa koneksi lalu coba lagi.',
      );
    }
  }

  Future<FamilySnapshot<EmergencyContact>> loadContacts(String userId) async {
    if (_userId == null) return const FamilySnapshot(items: []);
    if (userId != _userId) {
      throw const AppAuthException('Pemilik kontak tidak valid.');
    }
    return _load(
      'contacts',
      (client) async => await client
          .from('emergency_contacts')
          .select()
          .eq('user_id', _userId)
          .order('created_at', ascending: false),
      EmergencyContact.fromJson,
    );
  }

  Future<List<EmergencyContact>> fetchContacts(String userId) async =>
      (await loadContacts(userId)).items;

  Future<FamilySnapshot<FamilyCheckin>> loadCheckins() async {
    if (_userId == null) return const FamilySnapshot(items: []);
    return _load(
      'checkins',
      (client) async => await client
          .from('family_checkins')
          .select()
          .eq('user_id', _userId)
          .order('created_at', ascending: false)
          .limit(25),
      FamilyCheckin.fromJson,
    );
  }

  Future<List<FamilyCheckin>> fetchRecentCheckins() async =>
      (await loadCheckins()).items;

  Future<void> _patchCache(
    String kind,
    String id,
    Map<String, dynamic>? row,
  ) async {
    final cached = await _readCache(kind);
    if (cached == null) return;
    final rows = (cached['rows'] as List)
        .whereType<Map<String, dynamic>>()
        .where((item) => item['id'] != id)
        .toList();
    if (row != null) rows.insert(0, row);
    cached['rows'] = kind == 'checkins' ? rows.take(25).toList() : rows;
    await _writeCache(kind, cached);
  }

  Map<String, dynamic> _contactValues(
    String name,
    String phone,
    String relationship,
    bool isTrusted,
  ) {
    final normalized = normalizeFamilyPhone(phone);
    if (name.trim().isEmpty ||
        name.trim().length > 100 ||
        normalized == null ||
        relationship.trim().isEmpty ||
        relationship.trim().length > 60) {
      throw const ValidationException(
        'Isi nama, hubungan, dan nomor telepon yang valid.',
      );
    }
    return {
      'name': name.trim(),
      'phone_number': normalized,
      'relationship': relationship.trim(),
      'is_trusted': isTrusted,
    };
  }

  Future<EmergencyContact> addContact({
    required String userId,
    required String name,
    required String phoneNumber,
    required String relationship,
    bool isTrusted = true,
  }) async {
    final client = _authenticated();
    if (userId != _userId) {
      throw const AppAuthException('Pemilik kontak tidak valid.');
    }
    final values = _contactValues(name, phoneNumber, relationship, isTrusted);
    try {
      final row = await client
          .from('emergency_contacts')
          .insert({...values, 'user_id': _userId, 'status': 'UNKNOWN'})
          .select()
          .single()
          .timeout(const Duration(seconds: 12));
      _authenticated();
      final contact = EmergencyContact.fromJson(row);
      await _patchCache('contacts', contact.id, row);
      return contact;
    } catch (error) {
      throw ServerException(
        'Kontak belum terkonfirmasi tersimpan. Periksa daftar sebelum mencoba lagi.',
        error,
      );
    }
  }

  Future<bool> updateContact(EmergencyContact contact) async {
    final client = _authenticated();
    if (contact.userId != _userId) {
      throw const AppAuthException('Pemilik kontak tidak valid.');
    }
    final values = _contactValues(
      contact.name,
      contact.phoneNumber,
      contact.relationship,
      contact.isTrusted,
    );
    try {
      final row = await client
          .from('emergency_contacts')
          .update(values)
          .eq('id', contact.id)
          .eq('user_id', _userId!)
          .select()
          .maybeSingle()
          .timeout(const Duration(seconds: 12));
      _authenticated();
      if (row == null) throw const NotFoundException('Kontak tidak ditemukan.');
      await _patchCache('contacts', contact.id, row);
      return true;
    } catch (error) {
      throw ServerException(
        'Perubahan kontak belum terkonfirmasi. Coba muat ulang daftar.',
        error,
      );
    }
  }

  Future<bool> deleteContact(String contactId) async {
    final client = _authenticated();
    try {
      final rows = await client
          .from('emergency_contacts')
          .delete()
          .eq('id', contactId)
          .eq('user_id', _userId!)
          .select('id')
          .timeout(const Duration(seconds: 12));
      _authenticated();
      if (rows.isEmpty) {
        throw const NotFoundException('Kontak tidak ditemukan.');
      }
      await _patchCache('contacts', contactId, null);
      return true;
    } catch (error) {
      throw ServerException(
        'Penghapusan kontak belum terkonfirmasi. Coba muat ulang daftar.',
        error,
      );
    }
  }

  Future<FamilyCheckin> submitCheckin({
    required String userId,
    required String userName,
    required String status,
    String? requestId,
    String? note,
    double? latitude,
    double? longitude,
    String? address,
  }) async {
    final client = _authenticated();
    if (userId != _userId) {
      throw const AppAuthException('Pemilik check-in tidak valid.');
    }
    if (!['SAFE', 'EVACUATING', 'NEED_HELP'].contains(status) ||
        userName.trim().isEmpty ||
        userName.trim().length > 100 ||
        (note?.length ?? 0) > 500 ||
        (address?.length ?? 0) > 250 ||
        (latitude == null) != (longitude == null) ||
        (latitude != null && (!latitude.isFinite || latitude.abs() > 90)) ||
        (longitude != null && (!longitude.isFinite || longitude.abs() > 180))) {
      throw const ValidationException(
        'Isi kondisi dan lokasi check-in yang valid.',
      );
    }
    final id = requestId ?? const Uuid().v4();
    try {
      final rows = await client
          .from('family_checkins')
          .upsert(
            {
              'id': id,
              'user_id': _userId,
              'user_name': userName.trim(),
              'status': status,
              'note': note?.trim(),
              'latitude': latitude,
              'longitude': longitude,
              'address': address?.trim(),
            },
            onConflict: 'id',
            ignoreDuplicates: true,
          )
          .select()
          .timeout(const Duration(seconds: 12));
      final Map<String, dynamic> row;
      if (rows.isEmpty) {
        row = await client
            .from('family_checkins')
            .select()
            .eq('id', id)
            .eq('user_id', _userId!)
            .single()
            .timeout(const Duration(seconds: 12));
      } else {
        row = rows.single;
      }
      _authenticated();
      final checkin = FamilyCheckin.fromJson(row);
      await _patchCache('checkins', checkin.id, row);
      return checkin;
    } catch (error) {
      throw ServerException(
        'Penyimpanan check-in belum terkonfirmasi. Coba lagi pada formulir yang sama atau periksa riwayat.',
        error,
      );
    }
  }
}
