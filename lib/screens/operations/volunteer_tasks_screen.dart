import '../../widgets/app_header.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/atlas_section_hero.dart';
import '../../widgets/cards/app_card.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/atlas_scaffold.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wero/theme/wero_icons.dart';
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
  Widget build(BuildContext context) => AtlasScaffold(
    appBar: const AppHeader(title: 'Tugas relawan'),
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const AtlasSectionHero(
            eyebrow: 'Koordinasi posko',
            title: 'Bergerak bersama,\nbantu dengan jelas.',
            description: 'Tawaran, penerimaan, keberangkatan, dan kedatangan adalah tahap yang berbeda.',
            icon: WeroIcons.volunteer_activism_outlined,
          ),
          const SizedBox(height: 18),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppFeedbackCard(
                kind: AppFeedbackKind.error,
                title: 'Pembaruan belum terkonfirmasi',
                message: _error!,
                onRetry: _load,
                compact: true,
              ),
            ),
          if (_tasks.isEmpty)
            const AppFeedbackCard(
              kind: AppFeedbackKind.empty,
              title: 'Belum ada tugas aktif',
              message: 'Penawaran dari posko akan muncul di sini. Tetap periksa status sebelum berangkat.',
            ),
          for (final task in _tasks)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(WeroIcons.assignment_outlined),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(switch (task['status']) {
                            'OFFERED' => 'Tawaran baru',
                            'ACCEPTED' => 'Tugas diterima',
                            'EN_ROUTE' => 'Dalam perjalanan',
                            'ARRIVED' => 'Sudah tiba',
                            _ => 'Penugasan',
                          }, style: AppTextStyles.screenTitle),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      task['note'] as String? ?? 'Bantuan evakuasi',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pembaruan server: ${task['stage_changed_at']}',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 10),
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        'Lokasi penugasan',
                        style: AppTextStyles.cardTitle,
                      ),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: SelectableText(
                            '${task['latitude']}, ${task['longitude']}',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Detail ini hanya untuk relawan yang ditugaskan. Ikuti arahan posko.',
                          style: AppTextStyles.caption,
                        ),
                      ],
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
