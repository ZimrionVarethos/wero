import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/errors/app_exceptions.dart';
import '../models/emergency_contact.dart';
import '../models/family_checkin.dart';

class FamilyService {
  FamilyService(this._client) : _userId = _client?.auth.currentUser?.id;
  final SupabaseClient? _client;
  final String? _userId;

  SupabaseClient _authenticated() {
    if (_client == null ||
        _userId == null ||
        _client.auth.currentUser?.id != _userId) {
      throw const AppAuthException('Masuk untuk mengelola data keluarga.');
    }
    return _client;
  }

  Future<List<Map<String, dynamic>>> _cache(
    String kind, [
    List<Map<String, dynamic>>? value,
  ]) async {
    if (_userId == null) return [];
    final prefs = await SharedPreferences.getInstance();
    final key = 'wero_family_${kind}_$_userId';
    if (value != null) {
      await prefs.setString(key, jsonEncode(value));
      return value;
    }
    try {
      final data = jsonDecode(prefs.getString(key) ?? '[]') as List;
      return data.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<EmergencyContact>> fetchContacts(String userId) async {
    if (_userId == null || userId != _userId) return [];
    List<Map<String, dynamic>> rows;
    try {
      rows = await _authenticated()
          .from('emergency_contacts')
          .select()
          .eq('user_id', _userId)
          .order('created_at', ascending: false);
      await _cache('contacts', rows);
    } catch (_) {
      rows = await _cache('contacts');
    }
    return rows.map(EmergencyContact.fromJson).toList();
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
    try {
      final row = await client
          .from('emergency_contacts')
          .insert({
            'user_id': _userId,
            'name': name.trim(),
            'phone_number': phoneNumber.trim(),
            'relationship': relationship.trim(),
            'is_trusted': isTrusted,
            'status': 'UNKNOWN',
          })
          .select()
          .single();
      await fetchContacts(userId);
      return EmergencyContact.fromJson(row);
    } catch (error) {
      throw ServerException(
        'Kontak belum tersimpan di server. Coba lagi.',
        error,
      );
    }
  }

  Future<bool> updateContact(EmergencyContact contact) async {
    final client = _authenticated();
    try {
      final row = await client
          .from('emergency_contacts')
          .update({
            'name': contact.name,
            'phone_number': contact.phoneNumber,
            'relationship': contact.relationship,
            'is_trusted': contact.isTrusted,
          })
          .eq('id', contact.id)
          .eq('user_id', _userId!)
          .select('id')
          .maybeSingle();
      if (row == null) throw const NotFoundException('Kontak tidak ditemukan.');
      await fetchContacts(_userId);
      return true;
    } catch (error) {
      throw ServerException('Perubahan kontak belum terkonfirmasi.', error);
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
          .select('id');
      if (rows.isEmpty) {
        throw const NotFoundException('Kontak tidak ditemukan.');
      }
      await fetchContacts(_userId);
      return true;
    } catch (error) {
      throw ServerException('Penghapusan kontak belum terkonfirmasi.', error);
    }
  }

  Future<FamilyCheckin> submitCheckin({
    required String userId,
    required String userName,
    required String status,
    String? note,
    double? latitude,
    double? longitude,
    String? address,
  }) async {
    final client = _authenticated();
    if (userId != _userId) {
      throw const AppAuthException('Pemilik check-in tidak valid.');
    }
    try {
      final row = await client
          .from('family_checkins')
          .insert({
            'user_id': _userId,
            'user_name': userName,
            'status': status,
            'note': note?.trim(),
            'latitude': latitude,
            'longitude': longitude,
            'address': address?.trim(),
          })
          .select()
          .single();
      await fetchRecentCheckins();
      return FamilyCheckin.fromJson(row);
    } catch (error) {
      throw ServerException(
        'Check-in belum terkirim. Coba lagi saat terhubung.',
        error,
      );
    }
  }

  Future<List<FamilyCheckin>> fetchRecentCheckins() async {
    if (_userId == null) return [];
    List<Map<String, dynamic>> rows;
    try {
      rows = await _authenticated()
          .from('family_checkins')
          .select()
          .eq('user_id', _userId)
          .order('created_at', ascending: false)
          .limit(25);
      await _cache('checkins', rows);
    } catch (_) {
      rows = await _cache('checkins');
    }
    return rows.map(FamilyCheckin.fromJson).toList();
  }
}
