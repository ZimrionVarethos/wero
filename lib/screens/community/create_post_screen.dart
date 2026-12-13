import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../core/providers/auth_providers.dart';
import '../../core/providers/community_providers.dart';
import '../../models/community_category.dart';
import '../../models/hazard_tag.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_primary_button.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/cards/app_card.dart';
import 'widgets/image_picker_row.dart';
import 'widgets/post_region_selector.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _picker = ImagePicker();

  String? _selectedRegionId;
  String? _selectedCategoryId;
  final List<String> _selectedHazardIds = [];
  final List<XFile> _images = [];
  bool _isPublishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_images.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maksimal 4 gambar per postingan.')),
      );
      return;
    }
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (picked != null) {
      setState(() => _images.add(picked));
    }
  }

  Future<void> _publish() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi dan kategori wajib diisi.')),
      );
      return;
    }

    if (_selectedRegionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih daerah kejadian informasi.'),
        ),
      );
      return;
    }

    setState(() => _isPublishing = true);
    try {
      await ref
          .read(communityServiceProvider)
          .createPost(
            body: body,
            title: _titleController.text.trim().isEmpty
                ? null
                : _titleController.text.trim(),
            categoryId: _selectedCategoryId!,
            regionId: _selectedRegionId!,
            scope: 'LOCAL',
            images: _images,
            hazardTagIds: _selectedHazardIds,
          );
      await ref.read(communityFeedProvider.notifier).refresh();
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Postingan berhasil diterbitkan.')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPublishing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $e'),
            backgroundColor: AppColors.awas,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        ref.watch(communityCategoriesProvider).asData?.value ?? [];
    final hazardTags = ref.watch(hazardTagsProvider).asData?.value ?? [];
    final profile = ref.watch(userProfileProvider).asData?.value;
    final regions = ref.watch(regionsListProvider).asData?.value ?? [];

    _selectedRegionId ??= profile?.regionId;

    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: const AppHeader(title: 'Tulis Kabar Warga'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: AppCard(
          featured: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Bagikan situasi lingkungan', style: AppTextStyles.screenTitle),
              const SizedBox(height: 4),
              Text(
                'Kabar komunitas membantu tetangga sekitar, terpisah dari peringatan resmi PVMBG.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSpacing.base),
              PostRegionSelector(
                selectedRegionId: _selectedRegionId,
                regions: regions,
                onRegionChanged: (r) => setState(() => _selectedRegionId = r),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildCategorySelector(categories),
              const SizedBox(height: AppSpacing.md),
              _buildHazardTags(hazardTags),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _titleController,
                maxLength: 120,
                decoration: const InputDecoration(
                  hintText: 'Judul topik (opsional)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _bodyController,
                maxLength: 5000,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText:
                      'Tuliskan kondisi lapangan, panduan, atau informasi sekitar…',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ImagePickerRow(
                images: _images,
                onPickImage: _pickImage,
                onRemoveImage: (i) => setState(() => _images.removeAt(i)),
              ),
              const SizedBox(height: AppSpacing.lg),
              AtlasPrimaryButton(
                label: _isPublishing ? 'Menerbitkan…' : 'Terbitkan Kabar',
                icon: WeroIcons.send_rounded,
                onPressed: _isPublishing ? null : _publish,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector(List<CommunityCategory> categories) {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCategoryId,
      hint: const Text('Pilih Kategori (Wajib)'),
      items: categories
          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
          .toList(),
      onChanged: (val) => setState(() => _selectedCategoryId = val),
    );
  }

  Widget _buildHazardTags(List<HazardTag> tags) {
    if (tags.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: tags.map((t) {
        final isSelected = _selectedHazardIds.contains(t.id);
        return FilterChip(
          label: Text(t.name),
          selected: isSelected,
          onSelected: (val) {
            setState(() {
              if (val) {
                _selectedHazardIds.add(t.id);
              } else {
                _selectedHazardIds.remove(t.id);
              }
            });
          },
        );
      }).toList(),
    );
  }
}
