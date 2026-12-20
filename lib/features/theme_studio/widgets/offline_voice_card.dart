import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/offline_ai_voice_service.dart';
import 'package:redawn/core/services/voice_clip_registry.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

/// Multi-voice Studio Manager for ReDawn:
/// - Layer 1: Bundled expressive VieNeu-TTS v3 Turbo clips for all 5 companions
///   (offline out-of-the-box, zero download required).
/// - VoxCPM2 Audition Shelf: 12 cute/petite native Vietnamese voice samples.
/// - Layer 2: Optional downloadable `sherpa_onnx` 2.0.4 voice packs for dynamic
///   To-do titles, dates, and custom nicknames (per-persona distinct timbres).
class OfflineVoicePanel extends ConsumerStatefulWidget {
  const OfflineVoicePanel({super.key, this.onVoiceReady});

  final VoidCallback? onVoiceReady;

  @override
  ConsumerState<OfflineVoicePanel> createState() => _OfflineVoicePanelState();
}

class _OfflineVoicePanelState extends ConsumerState<OfflineVoicePanel> {
  String? _selectedPreviewId;

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final voiceService = ref.watch(offlineAiVoiceProvider);
    final audio = ref.watch(audioAgentProvider);
    final profile = ref.watch(userProfileProvider).asData?.value;
    final onVoiceReady = widget.onVoiceReady;

    const previewPersonas = [
      ('gentle_female', 'Linh'),
      ('cheerful_female', 'Na'),
      ('attentive_butler', 'Sebastian'),
      ('cold_ceo_male', 'Minh Triết'),
      ('mochi_cat', 'Mochi'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Layer 1: Always-ready bundled studio clips
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.secondary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.secondary.withValues(alpha: 0.42)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 18, color: t.secondary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Giọng Studio 5 nhân vật (Có sẵn Offline)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Tạo từ VieNeu-TTS v3 Turbo (Apache-2.0, 48 kHz) — mỗi nhân vật 1 giọng riêng, ngắt nghỉ tự nhiên, không cần Google TTS hay mạng.',
                style: TextStyle(fontSize: 11.8, color: t.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: previewPersonas
                    .map(
                      (item) => ActionChip(
                        avatar: const Icon(Icons.volume_up_rounded, size: 15),
                        label: Text(
                          item.$2,
                          style: const TextStyle(fontSize: 12),
                        ),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          setState(() => _selectedPreviewId = null);
                          audio.playStudioSample(item.$1);
                        },
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // VoxCPM2 12 new cute/petite native Vietnamese audition clips
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.primary.withValues(alpha: 0.30)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.hearing_rounded, size: 18, color: t.primary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '12 mẫu giọng nữ nhỏ nhắn mới (VoxCPM2 · 48 kHz)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_selectedPreviewId != null)
                    TextButton.icon(
                      onPressed: () {
                        setState(() => _selectedPreviewId = null);
                        audio.stopVoicePreview();
                      },
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.stop_rounded, size: 16),
                      label: const Text('Dừng', style: TextStyle(fontSize: 11.5)),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Tạo bằng openbmb/VoxCPM2 (Apache-2.0, tiếng Việt gốc). Bấm nghe từng mẫu và nhắn tên mẫu bạn thích nhất (vd: 03 · Nam ngọt #1 hoặc 04 · Bắc dịu #1) để xuất trọn bộ thoại!',
                style: TextStyle(fontSize: 11.6, color: t.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: kVoxCpmPreviewSamples.map((entry) {
                  final isActive = _selectedPreviewId == entry.id;
                  return ChoiceChip(
                    selected: isActive,
                    avatar: Icon(
                      isActive
                          ? Icons.graphic_eq_rounded
                          : Icons.play_arrow_rounded,
                      size: 15,
                    ),
                    label: Text(
                      entry.label,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) {
                      setState(() => _selectedPreviewId = entry.id);
                      audio.playAssetFile(entry.asset);
                    },
                  );
                }).toList(),
              ),
              if (_selectedPreviewId != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Đang phát: ${kVoxCpmPreviewSamples.firstWhere((e) => e.id == _selectedPreviewId).description}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: t.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Layer 2: Multi-voice on-device sherpa_onnx packs for dynamic lines
        ValueListenableBuilder<Map<String, OfflineVoiceStatus>>(
          valueListenable: voiceService.packStatusesNotifier,
          builder: (context, statusMap, _) {
            final anyBusy = statusMap.values.any((s) => s.isBusy);
            final allStudioInstalled = const ['altotram', 'diemdam', 'tramvang']
                .every((id) => statusMap[id]?.isReady == true);

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.primary.withValues(alpha: 0.24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.graphic_eq_rounded, size: 18, color: t.primary),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Giọng đọc động ONNX (Đọc To-do & Tên riêng)',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dùng để đọc tiêu đề việc cần làm, ngày giờ & tên gọi tùy chỉnh bằng đúng giọng Nam/Nữ của từng nhân vật (kể cả máy Trung Quốc ROM nội địa).',
                    style: TextStyle(fontSize: 11.8, color: t.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  if (!allStudioInstalled) ...[
                    FilledButton.icon(
                      onPressed: anyBusy
                          ? null
                          : () async {
                              final ok = await voiceService
                                  .downloadRecommendedCharacterPack();
                              if (ok && context.mounted) {
                                onVoiceReady?.call();
                              }
                            },
                      icon: const Icon(Icons.download_for_offline_rounded, size: 18),
                      label: const Text(
                        'Tải trọn bộ 3 giọng nhân vật (~183 MB)',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  ...kOfflineVoicePacks.map((pack) {
                    final st = statusMap[pack.id] ??
                        const OfflineVoiceStatus(
                          state: OfflineVoiceState.notInstalled,
                        );
                    return _PackRow(
                      pack: pack,
                      status: st,
                      anyOtherBusy: anyBusy && !st.isBusy,
                      onDownload: () async {
                        final ok =
                            await voiceService.downloadAndInstallPack(pack.id);
                        if (ok && context.mounted) {
                          onVoiceReady?.call();
                        }
                      },
                      onCancel: () => voiceService.cancelDownload(pack.id),
                      onDelete: () => voiceService.deletePack(pack.id),
                      onPreview: () async {
                        final personaId = switch (pack.id) {
                          'altotram' => 'gentle_female',
                          'diemdam' => 'attentive_butler',
                          'tramvang' => 'cold_ceo_male',
                          _ => 'cheerful_female',
                        };
                        final addr = profile == null
                            ? const PersonaAddressing(
                                userPronoun: 'bạn',
                                companionPronoun: 'mình',
                                greetingCall: 'bạn',
                                shortTag: '',
                              )
                            : resolvePersonaAddressing(
                                personaId: personaId,
                                userGender: profile.userGender,
                                userAge: profile.userAge,
                                nickname: profile.nickname,
                              );
                        final sample = switch (pack.id) {
                          'tramvang' =>
                            'Chào em. Hôm nay có hai việc chính, làm gọn rồi nghỉ đi.',
                          'diemdam' =>
                            'Thưa ${addr.userPronoun}, lịch trình hôm nay gồm hai hạng mục quan trọng ạ.',
                          'altotram' =>
                            'Chào ${addr.greetingCall}, hôm nay mình còn hai việc nhỏ, làm từ từ thôi nhé.',
                          _ =>
                            'Chào ${addr.greetingCall}! Hôm nay có hai việc chờ xử gọn đó!',
                        };
                        final wav = await voiceService.synthesizeToWavFile(
                          text: sample,
                          personaId: personaId,
                          packIdOverride: pack.id,
                        );
                        if (wav != null && context.mounted) {
                          await audio.playLocalWavFile(wav);
                        }
                      },
                    );
                  }),
                  const SizedBox(height: 4),
                  Text(
                    'Nguồn mở miễn phí: VieNeu-TTS v3 Turbo (Apache-2.0) · VAIS-1000 (CC BY 4.0) · Altotram / Điềm Đạm / Trầm Vang (VoxCPM2/Lessac, phi thương mại).',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: t.textSecondary.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PackRow extends StatelessWidget {
  const _PackRow({
    required this.pack,
    required this.status,
    required this.anyOtherBusy,
    required this.onDownload,
    required this.onCancel,
    required this.onDelete,
    required this.onPreview,
  });

  final OfflineVoicePack pack;
  final OfflineVoiceStatus status;
  final bool anyOtherBusy;
  final VoidCallback onDownload;
  final VoidCallback onCancel;
  final VoidCallback onDelete;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: status.isReady
              ? t.secondary.withValues(alpha: 0.45)
              : t.textSecondary.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                status.isReady
                    ? Icons.check_circle_rounded
                    : status.isBusy
                        ? Icons.downloading_rounded
                        : Icons.record_voice_over_rounded,
                size: 16,
                color: status.isReady ? t.secondary : t.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  pack.displayName,
                  style: const TextStyle(
                    fontSize: 12.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: t.surfaceVariant,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  pack.roleHint,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: t.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${pack.subtitle} · ~${pack.approxSizeMb} MB',
            style: TextStyle(fontSize: 11, color: t.textSecondary),
          ),
          if (status.isBusy) ...[
            const SizedBox(height: 6),
            Text(
              status.stageLabel,
              style: TextStyle(fontSize: 11.2, color: t.textPrimary),
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: status.progress.clamp(0.0, 1.0),
              minHeight: 6,
              borderRadius: BorderRadius.circular(99),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onCancel,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Hủy'),
              ),
            ),
          ] else ...[
            if (status.state == OfflineVoiceState.error &&
                status.errorMessage != null) ...[
              const SizedBox(height: 3),
              Text(
                status.errorMessage!,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Color(0xFFD16666)),
              ),
            ],
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (!status.isReady)
                  FilledButton.tonalIcon(
                    onPressed: anyOtherBusy ? null : onDownload,
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.download_rounded, size: 15),
                    label: Text(
                      status.state == OfflineVoiceState.error
                          ? 'Thử tải lại'
                          : 'Tải (~${pack.approxSizeMb} MB)',
                      style: const TextStyle(fontSize: 11.8),
                    ),
                  )
                else ...[
                  FilledButton.tonalIcon(
                    onPressed: onPreview,
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 15),
                    label: const Text(
                      'Thử giọng động',
                      style: TextStyle(fontSize: 11.8),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onDelete,
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 15),
                    label: const Text('Xóa', style: TextStyle(fontSize: 11.8)),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Helper kept referenced so VoiceClipRegistry metadata stays linked cleanly.
String studioVoiceBadge(String personaId) =>
    VoiceClipRegistry.metaForPersona(personaId).shortLabel;
