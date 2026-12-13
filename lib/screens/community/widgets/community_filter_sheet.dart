import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/community_providers.dart';
import '../../../models/community_category.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_scaffold.dart';
import '../../../widgets/cards/app_card.dart';

class CommunityFilterSheet extends ConsumerStatefulWidget {
  const CommunityFilterSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (_) => const CommunityFilterSheet(),
  );

  @override
  ConsumerState<CommunityFilterSheet> createState() =>
      _CommunityFilterSheetState();
}

class _CommunityFilterSheetState extends ConsumerState<CommunityFilterSheet> {
  late String _scope;
  String? _category;

  @override
  void initState() {
    super.initState();
    final state = ref.read(communityFeedProvider);
    _scope = state.scope;
    _category = state.selectedCategoryId;
  }

  void _apply() {
    ref
        .read(communityFeedProvider.notifier)
        .applyFilters(scope: _scope, categoryId: _category);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(communityCategoriesProvider);
    final region = ref.watch(userProfileProvider).asData?.value?.regionName;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      padding: const EdgeInsets.all(20),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .88,
      ),
      decoration: AtlasSurfaces.card(featured: true),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const WeroIconDisc(icon: Icons.tune_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Filter Berita Komunitas',
                    style: AppTextStyles.cardTitle,
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup filter',
                  style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const Divider(height: 28, color: AppColors.line),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Cakupan berita', style: AppTextStyles.label),
                    const SizedBox(height: 6),
                    Text(
                      'Pilih laporan dari wilayahmu atau seluruh Indonesia.',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 16),
                    _scopeOption(
                      'LOCAL',
                      'Lokal',
                      region ?? 'Wilayah Anda',
                      Icons.place_outlined,
                    ),
                    const SizedBox(height: 12),
                    _scopeOption(
                      'NATIONAL',
                      'Nasional',
                      'Seluruh Indonesia',
                      Icons.public_rounded,
                    ),
                    const SizedBox(height: 24),
                    Text('Kategori topik', style: AppTextStyles.label),
                    const SizedBox(height: 6),
                    Text(
                      'Pilih jenis informasi yang ingin dibaca.',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 12),
                    categories.when(
                      data: _categoryChips,
                      loading: () => const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, _) => AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Kategori belum dapat dimuat.'),
                            TextButton.icon(
                              onPressed: () =>
                                  ref.invalidate(communityCategoriesProvider),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton(
                  onPressed: () => setState(() {
                    _scope = 'LOCAL';
                    _category = null;
                  }),
                  child: const Text('Reset'),
                ),
                FilledButton.icon(
                  onPressed: _apply,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Terapkan Filter'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _scopeOption(
    String value,
    String label,
    String description,
    IconData icon,
  ) {
    final selected = _scope == value;
    return Semantics(
      selected: selected,
      button: true,
      child: AppCard(
        featured: selected,
        backgroundColor: selected ? AppColors.peach : AppColors.surface,
        onTap: () => setState(() => _scope = value),
        child: Row(
          children: [
            WeroIconDisc(icon: icon, peach: selected),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.label),
                  const SizedBox(height: 4),
                  Text(description, style: AppTextStyles.caption),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.navy,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChips(List<CommunityCategory> categories) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _chip(null, 'Semua Kategori'),
      for (final category in categories) _chip(category.id, category.name),
    ],
  );

  Widget _chip(String? id, String label) => ChoiceChip(
    selected: _category == id,
    label: Text(label),
    labelStyle: AppTextStyles.caption.copyWith(color: AppColors.navy),
    selectedColor: AppColors.peach,
    backgroundColor: AppColors.surface,
    side: const BorderSide(color: AppColors.navy),
    shape: const StadiumBorder(),
    showCheckmark: true,
    checkmarkColor: AppColors.orange,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    onSelected: (_) => setState(() => _category = id),
  );
}
