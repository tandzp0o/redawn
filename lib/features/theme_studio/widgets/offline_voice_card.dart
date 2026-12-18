import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/offline_ai_voice_service.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

/// Compact 1-tap downloader & status panel for the built-in offline Vietnamese
/// AI voice pack (sherpa_onnx Piper VITS). Works on China-ROM phones with no Google TTS.
class OfflineVoicePanel extends ConsumerWidget {
  const OfflineVoicePanel({super.key, this.onVoiceReady});

  final VoidCallback? onVoiceReady;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.redawn;
    final voiceService = ref.watch(offlineAiVoiceProvider);
    final profile = ref.watch(userProfileProvider).asData?.value;

    return ValueListenableBuilder<OfflineVoiceStatus>(
      valueListenable: voiceService.statusNotifier,
      builder: (context, status, _) {
        final accentBg = status.isReady
            ? t.secondary.withValues(alpha: 0.14)
            : status.state == OfflineVoiceState.error
                ? const Color(0xFFD16666).withValues(alpha: 0.10)
                : t.primary.withValues(alpha: 0.08);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: accentBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: status.isReady
                  ? t.secondary.withValues(alpha: 0.45)
                  : t.primary.withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    status.isReady
                        ? Icons.verified_rounded
                        : status.isBusy
                            ? Icons.downloading_rounded
                            : Icons.graphic_eq_rounded,
                    size: 18,
                    color: status.isReady ? t.secondary : t.primary,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Giọng AI tiếng Việt Offline (Không cần Google)',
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
                status.stageLabel.isNotEmpty
                    ? status.stageLabel
                    : 'Tải 1 lần (~22 MB) từ GitHub, dùng mãi mãi offline trên mọi máy Android kể cả ROM nội địa.',
                style: TextStyle(fontSize: 12, color: t.textSecondary),
              ),
              if (status.state == OfflineVoiceState.error &&
                  status.errorMessage != null) ...[
                const SizedBox(height: 3),
                Text(
                  status.errorMessage!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFFD16666),
                  ),
                ),
              ],
              if (status.isBusy) ...[
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: status.progress.clamp(0.0, 1.0),
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(99),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '${(status.progress * 100).round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.primary,
                      ),
                    ),
                    const Spacer(),
                    if (status.state == OfflineVoiceState.downloading)
                      TextButton(
                        onPressed: voiceService.cancelDownload,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Hủy'),
                      ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (!status.isReady)
                      FilledButton.icon(
                        onPressed: () async {
                          final ok = await voiceService.downloadAndInstall();
                          if (ok && context.mounted) {
                            onVoiceReady?.call();
                            final audio = ref.read(audioAgentProvider);
                            final nick = profile?.nickname ?? 'bạn';
                            await audio.speakPersonaLine(
                              text:
                                  'Xin chào $nick, giọng đọc tiếng Việt offline của ReDawn đã sẵn sàng rồi nhé.',
                              personaId:
                                  profile?.activePersonaId ?? 'gentle_female',
                            );
                          }
                        },
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: Text(
                          status.state == OfflineVoiceState.error
                              ? 'Thử tải lại (~22 MB)'
                              : 'Tải giọng AI ngay (~22 MB)',
                        ),
                      )
                    else ...[
                      FilledButton.icon(
                        onPressed: () async {
                          final audio = ref.read(audioAgentProvider);
                          final addr = profile == null
                              ? const PersonaAddressing(
                                  userPronoun: 'bạn',
                                  companionPronoun: 'mình',
                                  greetingCall: 'bạn',
                                  shortTag: '',
                                )
                              : (profile.useCustomPronouns
                                  ? PersonaAddressing(
                                      userPronoun: profile.userPronoun,
                                      companionPronoun:
                                          profile.companionPronoun,
                                      greetingCall: profile.nickname,
                                      shortTag: '',
                                    )
                                  : resolvePersonaAddressing(
                                      personaId: profile.activePersonaId,
                                      userGender: profile.userGender,
                                      userAge: profile.userAge,
                                      nickname: profile.nickname,
                                    ));
                          await audio.speakPersonaLine(
                            text:
                                'Chào ${addr.greetingCall}, giọng AI tiếng Việt offline của ReDawn đã hoạt động mượt mà rồi nhé.',
                            personaId:
                                profile?.activePersonaId ?? 'gentle_female',
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: const Text('Phát thử giọng AI'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await voiceService.deleteInstalledModel();
                        },
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: Text(
                          status.installedSizeMb != null
                              ? 'Xóa (${status.installedSizeMb!.toStringAsFixed(0)} MB)'
                              : 'Xóa gói giọng',
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
