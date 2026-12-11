import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../../core/providers/supabase_providers.dart';

class VolunteerTasksScreen extends ConsumerStatefulWidget {
  const VolunteerTasksScreen({super.key});
  @override
  ConsumerState<VolunteerTasksScreen> createState() =>
      _VolunteerTasksScreenState();
}

class _VolunteerTasksScreenState extends ConsumerState<VolunteerTasksScreen> {
  List<dynamic> _tasks = [];
  String? _error;
  bool _busy = false;
  bool _loading = false;
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    scheduleMicrotask(_load);
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!_busy) _load();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization':
        'Bearer ${ref.read(supabaseClientProvider)?.auth.currentSession?.accessToken ?? ''}',
  };
  Future<void> _load() async {
    if (_loading || !mounted) return;
    _loading = true;
    try {
      final response = await http
          .get(
            Uri.parse('${AppConfig.webBackendUrl}/api/volunteer'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw const FormatException('Tugas belum tersedia.');
      }
      if (mounted) {
        setState(() {
          _tasks =
              (jsonDecode(response.body) as Map<String, dynamic>)['data']
                  as List;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Pembaruan belum tersedia. Status di bawah adalah salinan terakhir; coba lagi.',
        );
      }
    } finally {
      _loading = false;
    }
  }

  Future<void> _respond(String id, String status) async {
    setState(() => _busy = true);
    try {
      final response = await http
          .post(
            Uri.parse('${AppConfig.webBackendUrl}/api/volunteer'),
            headers: _headers,
            body: jsonEncode({'sos_id': id, 'status': status}),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw const FormatException(
          'Perubahan belum terkonfirmasi. Muat ulang sebelum mencoba kembali.',
        );
      }
      await _load();
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Perubahan belum terkonfirmasi. Muat ulang sebelum mencoba kembali.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tugas relawan')),
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_error != null) Text(_error!),
          if (_tasks.isEmpty) const Text('Belum ada penawaran tugas aktif.'),
          for (final task in _tasks)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Status: ${task['status']}'),
                    Text('Pembaruan server: ${task['stage_changed_at']}'),
                    Text(task['note'] as String? ?? 'Bantuan evakuasi'),
                    Text(
                      'Lokasi penugasan: ${task['latitude']}, ${task['longitude']}',
                    ),
                    const Text(
                      'Lokasi ini hanya untuk petugas yang ditugaskan. Ikuti arahan posko.',
                    ),
                    if (task['status'] == 'OFFERED')
                      Wrap(
                        spacing: 8,
                        children: [
                          FilledButton(
                            onPressed: _busy
                                ? null
                                : () => _respond(
                                    task['sos_id'] as String,
                                    'ACCEPTED',
                                  ),
                            child: const Text('Terima tugas'),
                          ),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _respond(
                                    task['sos_id'] as String,
                                    'DECLINED',
                                  ),
                            child: const Text('Tolak'),
                          ),
                        ],
                      ),
                    if (task['status'] == 'ACCEPTED')
                      FilledButton(
                        onPressed: _busy
                            ? null
                            : () => _respond(
                                task['sos_id'] as String,
                                'EN_ROUTE',
                              ),
                        child: const Text('Konfirmasi sudah berangkat'),
                      ),
                    if (task['status'] == 'EN_ROUTE')
                      FilledButton(
                        onPressed: _busy
                            ? null
                            : () =>
                                  _respond(task['sos_id'] as String, 'ARRIVED'),
                        child: const Text('Konfirmasi sudah tiba'),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
