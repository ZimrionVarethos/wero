import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../models/volcano_tour.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/cards/app_card.dart';
import '../../widgets/volcano/volcano_scene.dart';

class VolcanoTourScreen extends StatefulWidget {
  const VolcanoTourScreen({super.key});
  @override
  State<VolcanoTourScreen> createState() => _VolcanoTourScreenState();
}

class _VolcanoTourScreenState extends State<VolcanoTourScreen> {
  int _selected = 0;
  @override
  Widget build(BuildContext context) {
    final stop = volcanoTourStops[_selected];
    return AtlasScaffold(
      appBar: AppHeader(
        title: 'Tur gunung 3D',
        showBackButton: context.canPop(),
        actions: [
          IconButton(
            tooltip: 'Pantauan MAGMA',
            onPressed: () => context.push('/magma'),
            icon: const Icon(WeroIcons.volcano_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            'RUANG BELAJAR · OFFLINE',
            style: AppTextStyles.badge.copyWith(
              color: AppColors.accentOrange,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Lihat lebih dekat.\nPahami gunung api.',
            style: AppTextStyles.display,
          ),
          const SizedBox(height: 10),
          Text(
            'Putar model dengan menggeser. Cubit atau gunakan tombol untuk memperbesar.',
            style: AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 18),
          VolcanoScene(stop: _selected),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < volcanoTourStops.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      showCheckmark: false,
                      selected: i == _selected,
                      avatar: Icon(
                        volcanoTourStops[i].icon,
                        size: 17,
                        color: AppColors.primaryNavy,
                      ),
                      label: Text(volcanoTourStops[i].title),
                      onSelected: (_) => setState(() => _selected = i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(stop.icon, color: AppColors.accentOrange),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(stop.subtitle, style: AppTextStyles.caption),
                    ),
                    Text(
                      '${_selected + 1} / ${volcanoTourStops.length}',
                      style: AppTextStyles.badge,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(stop.title, style: AppTextStyles.screenTitle),
                const SizedBox(height: 8),
                Text(stop.description, style: AppTextStyles.body),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _selected == 0
                            ? null
                            : () => setState(() => _selected--),
                        child: const Text('Sebelumnya'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => setState(
                          () => _selected =
                              (_selected + 1) % volcanoTourStops.length,
                        ),
                        child: Text(
                          _selected == volcanoTourStops.length - 1
                              ? 'Ulangi tur'
                              : 'Lanjut',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            backgroundColor: const Color(0xFFFFF0E3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ilustrasi untuk belajar', style: AppTextStyles.cardTitle),
                const SizedBox(height: 6),
                Text(
                  'Bentuk, arah, dan sebaran material di model ini adalah rekaan. Tur ini tidak menunjukkan kondisi gunung nyata, zona bahaya, atau jalur evakuasi.',
                  style: AppTextStyles.bodySecondary,
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => context.push('/magma'),
                  icon: const Icon(WeroIcons.open_in_new_rounded, size: 17),
                  label: const Text('Lihat laporan MAGMA'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/belajar/gunung-api'),
            icon: const Icon(WeroIcons.school_outlined, size: 18),
            label: const Text('Belajar mitigasi gunung api'),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(
                'https://www.usgs.gov/glossary/volcano-hazards-program-glossary',
              ),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(WeroIcons.menu_book_outlined, size: 17),
            label: const Text('Sumber istilah: USGS'),
          ),
        ],
      ),
    );
  }
}
