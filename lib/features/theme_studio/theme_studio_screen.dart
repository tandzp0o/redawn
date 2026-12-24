import 'dart:io';
import 'package:drift/drift.dart' hide Column;
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/desktop_window_service.dart';
import 'package:redawn/core/theme/builtin_themes.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/test_lab/test_lab_section.dart';
import 'package:redawn/features/theme_studio/custom_theme_editor_screen.dart';
import 'package:redawn/features/theme_studio/widgets/app_update_card.dart';
import 'package:redawn/features/theme_studio/widgets/offline_voice_card.dart';
import 'package:share_plus/share_plus.dart';

class ThemeStudioScreen extends ConsumerStatefulWidget {
  const ThemeStudioScreen({super.key});

  @override
  ConsumerState<ThemeStudioScreen> createState() => _ThemeStudioScreenState();
}

class _ThemeStudioScreenState extends ConsumerState<ThemeStudioScreen> {
  TtsDiagnosticReport? _ttsReport;
  bool _checkingVoice = false;

  Future<void> _testVietnameseVoice(UserProfile profile) async {
    setState(() => _checkingVoice = true);
    try {
      final addr = profile.useCustomPronouns
          ? PersonaAddressing(
              userPronoun: profile.userPronoun,
              companionPronoun: profile.companionPronoun,
              greetingCall: profile.nickname,
              shortTag: '',
            )
          : resolvePersonaAddressing(
              personaId: profile.activePersonaId,
              userGender: profile.userGender,
              userAge: profile.userAge,
              nickname: profile.nickname,
            );
      final sample =
          'Chào ${addr.greetingCall}, giọng đọc tiếng Việt của ReDawn đã hoạt động rồi nhé.';
      final activeVoice = ref.read(activeVoiceProfileProvider);
      final activeCustom = ref.read(activePetCustomizationProvider);
      final report = await ref
          .read(audioAgentProvider)
          .speakDiagnosticSample(
            personaId: profile.activePersonaId,
            sampleText: sample,
            voiceProfile: activeVoice,
            strictVoiceLock: activeCustom.strictVoiceLock,
          )
          .timeout(const Duration(seconds: 8));
      if (mounted) {
        setState(() => _ttsReport = report);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _ttsReport = TtsDiagnosticReport(
            isInitialized: false,
            hasVietnamese: false,
            engineName: 'Không xác định',
            selectedVoice: 'Chưa sẵn sàng',
            availableViVoiceCount: 0,
            message:
                'Không kiểm tra được giọng đọc kịp thời ($e). Hãy kiểm tra Google Speech Services và gói Tiếng Việt trong Cài đặt Android.',
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() => _checkingVoice = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final profile = ref.watch(userProfileProvider).asData?.value;
    final themes = ref.watch(themesProvider).asData?.value ?? const [];
    final activeTheme = ref.watch(activeThemeConfigProvider);

    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final db = ref.read(appDatabaseProvider);
    final display = ref.read(companionDisplayProvider);
    final orchestrator = ref.read(companionOrchestratorProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            GlassFloatingNavBar.clearanceFor(context),
          ),
          children: [
            Text(
              'Giao diện & Cài đặt',
              style: TextStyle(
                fontFamily: t.displayFontFamily,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Mẫu Theme Cozy & Kính',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CustomThemeEditorScreen(baseTheme: activeTheme),
                      ),
                    );
                    await orchestrator.syncIdleOverlay();
                  },
                  icon: const Icon(Icons.palette_outlined, size: 18),
                  label: const Text('Tạo Theme'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 108,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: themes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final row = themes[idx];
                  RedawnThemeConfig cfg;
                  try {
                    cfg = RedawnThemeConfig.fromJsonString(row.configJson);
                  } catch (_) {
                    cfg = findBuiltinTheme(row.id);
                  }
                  final selected = profile.activeThemeId == row.id;
                  final bg = parseHexColor(cfg.background);
                  final pri = parseHexColor(cfg.primary);
                  final txt = parseHexColor(cfg.textPrimary);

                  return GlassBubbleSurface(
                    borderRadius: 22,
                    tintColor: bg,
                    highlighted: selected,
                    highlightColor: pri,
                    opacity: cfg.isDark ? 0.85 : 0.82,
                    padding: const EdgeInsets.all(12),
                    onTap: () async {
                      await db.updateProfile(
                        UserProfilesCompanion(activeThemeId: Value(row.id)),
                      );
                      await orchestrator.syncIdleOverlay();
                    },
                    child: SizedBox(
                      width: 106,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(radius: 10, backgroundColor: pri),
                              const Spacer(),
                              if (selected)
                                Icon(Icons.check_circle, color: pri, size: 18),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            cfg.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w700,
                              color: txt,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pet Overlay & Bong bóng Truyện tranh',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (DesktopWindowService.isSupported)
                      ValueListenableBuilder<bool>(
                        valueListenable:
                            DesktopWindowService.instance.isMiniPetModeNotifier,
                        builder: (context, isMini, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text(
                                  'Chế độ Pet Mini luôn nổi trên Desktop',
                                ),
                                subtitle: const Text(
                                  'Thu gọn thành cửa sổ Pet nhỏ luôn nổi trên các ứng dụng Windows khác (kéo thả tự do)',
                                ),
                                value: isMini,
                                onChanged: (_) =>
                                    DesktopWindowService.instance
                                        .toggleMiniPetMode(
                                  edgeSide: profile.overlayEdgeSide,
                                  scale: profile.overlaySize,
                                ),
                              ),
                              const SizedBox(height: 4),
                              FilledButton.tonalIcon(
                                onPressed: () =>
                                    DesktopWindowService.instance
                                        .enterMiniPetMode(
                                  edgeSide: profile.overlayEdgeSide,
                                  scale: profile.overlaySize,
                                ),
                                icon: const Icon(
                                  Icons.picture_in_picture_alt_rounded,
                                  size: 18,
                                ),
                                label: const Text('Bật Pet Mini góc màn hình ngay'),
                              ),
                            ],
                          );
                        },
                      )
                    else ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Bật Pet nổi trên màn hình khác'),
                        subtitle: const Text(
                          'Nhỏ gọn bám mép màn hình, bung thoại truyện tranh khi có tin nhắn',
                        ),
                        value: profile.overlayEnabled,
                        onChanged: (v) async {
                          if (v && !await display.hasOverlayPermission()) {
                            final ok = await display.requestOverlayPermission();
                            if (!ok) return;
                          }
                          await db.updateProfile(
                            UserProfilesCompanion(overlayEnabled: Value(v)),
                          );
                          await orchestrator.syncIdleOverlay();
                        },
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('Cạnh bám:'),
                          SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'left', label: Text('Trái')),
                              ButtonSegment(value: 'right', label: Text('Phải')),
                            ],
                            selected: {profile.overlayEdgeSide},
                            onSelectionChanged: (s) async {
                              await db.updateProfile(
                                UserProfilesCompanion(
                                  overlayEdgeSide: Value(s.first),
                                ),
                              );
                              await orchestrator.syncIdleOverlay();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Kích thước Pet: ${(profile.overlaySize * 100).round()}%',
                      ),
                      Slider(
                        value: profile.overlaySize,
                        min: 0.8,
                        max: 1.3,
                        onChanged: (v) => db.updateProfile(
                          UserProfilesCompanion(overlaySize: Value(v)),
                        ),
                        onChangeEnd: (_) => orchestrator.syncIdleOverlay(),
                      ),
                      Text(
                        'Độ mờ khi nghỉ: ${(profile.overlayOpacity * 100).round()}%',
                      ),
                      Slider(
                        value: profile.overlayOpacity,
                        min: 0.45,
                        max: 1.0,
                        onChanged: (v) => db.updateProfile(
                          UserProfilesCompanion(overlayOpacity: Value(v)),
                        ),
                        onChangeEnd: (_) => orchestrator.syncIdleOverlay(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Chế độ Âm thanh & Hiển thị',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'text_only',
                          label: Text('Chỉ chữ'),
                        ),
                        ButtonSegment(
                          value: 'sound_only',
                          label: Text('Chỉ tiếng'),
                        ),
                        ButtonSegment(
                          value: 'both',
                          label: Text('Cả hai'),
                        ),
                      ],
                      selected: {profile.outputMode},
                      onSelectionChanged: (s) async {
                        await db.updateProfile(
                          UserProfilesCompanion(outputMode: Value(s.first)),
                        );
                        await orchestrator.syncIdleOverlay();
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Chế độ Yên tĩnh hoàn toàn'),
                      subtitle: const Text(
                        'Pet không tự bật tin nhắn chủ động, chỉ nói khi bạn chạm vào',
                      ),
                      value: profile.quietModeEnabled,
                      onChanged: (v) async {
                        await db.updateProfile(
                          UserProfilesCompanion(quietModeEnabled: Value(v)),
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    const OfflineVoicePanel(),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _checkingVoice
                          ? null
                          : () => _testVietnameseVoice(profile),
                      icon: _checkingVoice
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.record_voice_over_rounded, size: 18),
                      label: const Text('Kiểm tra giọng nói tiếng Việt'),
                    ),
                    if (_ttsReport != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _ttsReport!.hasVietnamese
                              ? t.secondary.withValues(alpha: 0.14)
                              : t.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _ttsReport!.hasVietnamese
                                  ? '✓ Giọng đọc: ${_ttsReport!.selectedVoice}'
                                  : '⚠ Cần gói giọng tiếng Việt',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _ttsReport!.message,
                              style: TextStyle(
                                fontSize: 12,
                                color: t.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            const AppUpdateCard(),
            const SizedBox(height: 14),
            const TestLabSection(),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sao lưu Cục bộ & Quyền riêng tư (0 Telemetry)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Toàn bộ dữ liệu nằm hoàn toàn trên máy bạn. ReDawn không gửi bất kỳ dữ liệu nào ra ngoài.',
                      style: TextStyle(fontSize: 12.5, color: t.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _exportBackup(context, db),
                          icon: const Icon(Icons.upload_file_outlined, size: 18),
                          label: const Text('Xuất file sao lưu'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _importBackup(context, db),
                          icon:
                              const Icon(Icons.download_for_offline_outlined, size: 18),
                          label: const Text('Khôi phục backup'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFD16666),
                          ),
                          onPressed: () => _confirmWipe(context, db, display),
                          icon: const Icon(Icons.delete_forever_outlined, size: 18),
                          label: const Text('Xóa sạch dữ liệu'),
                        ),
                      ],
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

  Future<void> _exportBackup(BuildContext context, AppDatabase db) async {
    final json = await db.exportBackupJson();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/redawn_backup.json');
    await file.writeAsString(json);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'ReDawn Local Backup',
      ),
    );
  }

  Future<void> _importBackup(BuildContext context, AppDatabase db) async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (files.isEmpty || files.first.path == null) return;
      final raw = await File(files.first.path!).readAsString();
      await db.importBackupJson(raw);
      final orchestrator = ref.read(companionOrchestratorProvider);
      await orchestrator.rescheduleAllEnabledAlarms();
      await orchestrator.syncIdleOverlay();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã khôi phục dữ liệu thành công')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File backup không hợp lệ: $e')),
        );
      }
    }
  }

  Future<void> _confirmWipe(
    BuildContext context,
    AppDatabase db,
    dynamic display,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa toàn bộ dữ liệu?'),
        content: const Text(
          'Tất cả To-do, báo thức, lịch trình và theme tự tạo trên máy sẽ bị xóa về trạng thái ban đầu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa sạch'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await display.stopOverlay();
      await ref.read(alarmEngineProvider).stopAllAlarms();
      await db.wipeAllUserData();
    }
  }
}
