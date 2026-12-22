import 'dart:io';
import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/media_storage.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:share_plus/share_plus.dart';

class CustomThemeEditorScreen extends ConsumerStatefulWidget {
  const CustomThemeEditorScreen({super.key, required this.baseTheme});

  final RedawnThemeConfig baseTheme;

  @override
  ConsumerState<CustomThemeEditorScreen> createState() =>
      _CustomThemeEditorScreenState();
}

class _CustomThemeEditorScreenState
    extends ConsumerState<CustomThemeEditorScreen> {
  late TextEditingController _nameCtrl;
  late RedawnThemeConfig _draft;

  static const _primaryPalette = [
    '#D97B59',
    '#E6A15C',
    '#5D8760',
    '#C97B93',
    '#3B6396',
    '#8E6C88',
  ];

  static const _bgPalette = [
    '#FBF7F0',
    '#F3F7F1',
    '#FDF4F5',
    '#FAF9F5',
    '#1B1918',
    '#1E2421',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: '${widget.baseTheme.name} (Riêng)');
    _draft = widget.baseTheme.copyWith(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: '${widget.baseTheme.name} (Riêng)',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = parseHexColor(_draft.primary);
    final bgColor = parseHexColor(_draft.background);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Tạo Theme Cá nhân'),
        actions: [
          IconButton(
            tooltip: 'Chia sẻ JSON',
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: () {
              SharePlus.instance.share(
                ShareParams(
                  text: _draft.toJsonString(),
                  subject: 'ReDawn Theme: ${_draft.name}',
                ),
              );
            },
          ),
        ],
      ),
      body: LiquidGlassBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Tên Theme'),
            onChanged: (v) => setState(() => _draft = _draft.copyWith(name: v)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Màu nhấn chính',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: _primaryPalette.map((hex) {
              final c = parseHexColor(hex);
              final selected = _draft.primary.toUpperCase() == hex;
              return GestureDetector(
                onTap: () => setState(() => _draft = _draft.copyWith(primary: hex)),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: c,
                  child: selected
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Màu nền chính',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: _bgPalette.map((hex) {
              final c = parseHexColor(hex);
              final isDarkBg = hex.startsWith('#1');
              final selected = _draft.background.toUpperCase() == hex;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _draft = _draft.copyWith(
                      background: hex,
                      isDark: isDarkBg,
                      surface: isDarkBg ? '#262321' : '#FFFFFF',
                      surfaceVariant: isDarkBg ? '#332E2B' : '#EFE9E0',
                      textPrimary: isDarkBg ? '#F5EDE4' : '#2F2621',
                      textSecondary: isDarkBg ? '#B3A599' : '#7A6C63',
                    );
                  });
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? primaryColor : Colors.grey.shade400,
                      width: selected ? 3 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              const Text(
                'Ảnh nền từ thư viện',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_draft.backgroundImagePath != null)
                    TextButton(
                      onPressed: () => setState(
                        () =>
                            _draft = _draft.copyWith(clearBackgroundImage: true),
                      ),
                      child: const Text('Gỡ ảnh'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final img =
                          await picker.pickImage(source: ImageSource.gallery);
                      if (img != null) {
                        final persistedPath = await persistPickedImage(
                          img.path,
                          subfolder: 'theme_bg',
                        );
                        if (mounted) {
                          setState(
                            () => _draft = _draft.copyWith(
                              backgroundImagePath: persistedPath,
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.photo_outlined, size: 18),
                    label: const Text('Chọn ảnh'),
                  ),
                ],
              ),
            ],
          ),
          if (_draft.backgroundImagePath != null &&
              _draft.backgroundImagePath!.isNotEmpty) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 100,
                width: double.infinity,
                child: Opacity(
                  opacity: _draft.backgroundOpacity,
                  child: Image.file(
                    File(_draft.backgroundImagePath!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: bgColor,
                      child: const Center(
                        child: Text('Không tải được ảnh nền'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Slider(
              value: _draft.backgroundOpacity,
              min: 0.05,
              max: 0.45,
              label: '${(_draft.backgroundOpacity * 100).round()}%',
              onChanged: (v) => setState(
                () => _draft = _draft.copyWith(backgroundOpacity: v),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text('Bo góc thẻ: ${_draft.cardRadius.round()}px'),
          Slider(
            value: _draft.cardRadius,
            min: 10,
            max: 28,
            onChanged: (v) => setState(
              () => _draft = _draft.copyWith(cardRadius: v),
            ),
          ),
          Text('Viền bong bóng thoại: ${_draft.bubbleBorderWidth.toStringAsFixed(1)}px'),
          Slider(
            value: _draft.bubbleBorderWidth,
            min: 1.0,
            max: 3.0,
            onChanged: (v) => setState(
              () => _draft = _draft.copyWith(bubbleBorderWidth: v),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(_draft.cardRadius),
              border: Border.all(color: primaryColor.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: primaryColor, radius: 14),
                const SizedBox(width: 10),
                Text(
                  'Xem trước: ${_nameCtrl.text}',
                  style: TextStyle(
                    color: parseHexColor(_draft.textPrimary),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () async {
              final finalName = _nameCtrl.text.trim().isEmpty
                  ? 'Theme Cá nhân'
                  : _nameCtrl.text.trim();
              final finalCfg = _draft.copyWith(name: finalName);
              final db = ref.read(appDatabaseProvider);
              await db.into(db.installedThemes).insert(
                    InstalledThemesCompanion.insert(
                      id: finalCfg.id,
                      name: finalName,
                      isBuiltin: const Value(false),
                      isCustom: const Value(true),
                      configJson: finalCfg.toJsonString(),
                    ),
                    mode: InsertMode.insertOrReplace,
                  );
              await db.updateProfile(
                UserProfilesCompanion(activeThemeId: Value(finalCfg.id)),
              );
              if (context.mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.save_rounded),
            label: const Text('Lưu & Áp dụng Theme'),
          ),
        ],
      ),
        ),
      ),
    );
  }
}
