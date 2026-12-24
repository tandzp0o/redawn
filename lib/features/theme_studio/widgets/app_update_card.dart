import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/app_update_service.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';

/// Compact Liquid Glass banner shown at the top of HomeScreen ONLY when a
/// newer version is available on GitHub Releases (stays hidden otherwise).
class AppUpdateBanner extends ConsumerWidget {
  const AppUpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.redawn;
    final updater = ref.watch(appUpdateServiceProvider);

    return ValueListenableBuilder<AppUpdateStatus>(
      valueListenable: updater.statusNotifier,
      builder: (context, st, _) {
        final rel = st.release;
        final visible = rel != null &&
            !st.dismissedInBanner &&
            (st.stage == AppUpdateStage.available ||
                st.stage == AppUpdateStage.downloading ||
                st.stage == AppUpdateStage.readyToInstall ||
                st.stage == AppUpdateStage.installing ||
                st.stage == AppUpdateStage.needsPermission);
        if (!visible) return const SizedBox.shrink();

        final isWindows = !kIsWeb && Platform.isWindows;
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: GlassBubbleSurface(
            enableBlur: true,
            blurSigma: 16,
            borderRadius: 22,
            highlighted: true,
            tintColor: t.primary.withValues(alpha: 0.14),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.system_update_rounded, size: 19, color: t.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Có bản cập nhật mới ${rel.tagName}!',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                    ),
                    if (!st.isBusy)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Để sau',
                        onPressed: updater.dismissBanner,
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: t.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  st.message ??
                      (isWindows
                          ? 'Gói Windows (${rel.assetSizeMb.toStringAsFixed(1)} MB) — tự cập nhật & mở lại ReDawn.'
                          : 'Gói Android (${rel.assetSizeMb.toStringAsFixed(1)} MB) — cập nhật giữ nguyên toàn bộ dữ liệu.'),
                  style: TextStyle(fontSize: 12, color: t.textSecondary),
                ),
                if (st.stage == AppUpdateStage.downloading) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: st.progress > 0 ? st.progress : null,
                      minHeight: 6,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (st.stage == AppUpdateStage.downloading)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: updater.cancelDownload,
                        icon: const Icon(Icons.close_rounded, size: 16),
                        label: const Text('Hủy tải'),
                      )
                    else
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: st.stage == AppUpdateStage.installing
                            ? null
                            : () => unawaited(
                                  updater.downloadAndInstallUpdate(rel),
                                ),
                        icon: Icon(
                          st.stage == AppUpdateStage.needsPermission ||
                                  st.stage == AppUpdateStage.readyToInstall
                              ? Icons.install_mobile_rounded
                              : Icons.download_rounded,
                          size: 16,
                        ),
                        label: Text(
                          st.stage == AppUpdateStage.needsPermission ||
                                  st.stage == AppUpdateStage.readyToInstall
                              ? 'Cài đặt ngay'
                              : 'Cập nhật ngay (${rel.assetSizeMb.toStringAsFixed(1)} MB)',
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Full "Cập nhật ứng dụng Online (OTA)" Settings card in ThemeStudioScreen.
class AppUpdateCard extends ConsumerWidget {
  const AppUpdateCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.redawn;
    final updater = ref.watch(appUpdateServiceProvider);
    final platformLabel = !kIsWeb && Platform.isWindows
        ? 'Windows x64 (.exe)'
        : (!kIsWeb && Platform.isAndroid ? 'Android (.apk)' : 'Khác');

    return ValueListenableBuilder<AppUpdateStatus>(
      valueListenable: updater.statusNotifier,
      builder: (context, st, _) {
        final rel = st.release;
        final hasUpdate = rel != null &&
            AppUpdateService.isNewerVersion(rel.tagName);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.system_update_alt_rounded,
                        size: 20, color: t.primary),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Cập nhật trực tuyến (Online Update)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    GlassPillBadge(
                      tintColor: t.primary.withValues(alpha: 0.14),
                      child: Text(
                        AppUpdateService.currentTagLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: t.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Phiên bản hiện tại: ${AppUpdateService.currentVersion} (Build ${AppUpdateService.currentBuildNumber}) · $platformLabel\nKênh phát hành: GitHub Releases (${AppUpdateService.githubRepo}) — tự kiểm tra & cập nhật giữ nguyên 100% dữ liệu cục bộ.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: t.textSecondary,
                  ),
                ),
                if (st.message != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: st.stage == AppUpdateStage.error
                          ? const Color(0xFFD16666).withValues(alpha: 0.14)
                          : (hasUpdate
                              ? t.primary.withValues(alpha: 0.12)
                              : t.secondary.withValues(alpha: 0.12)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          st.message!,
                          style: TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w600,
                            color: t.textPrimary,
                          ),
                        ),
                        if (hasUpdate && rel.notes.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            rel.notes,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.35,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (st.stage == AppUpdateStage.downloading) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: st.progress > 0 ? st.progress : null,
                      minHeight: 7,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: st.isBusy
                          ? null
                          : () => unawaited(
                                updater.checkForUpdates(silent: false),
                              ),
                      icon: st.stage == AppUpdateStage.checking
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded, size: 17),
                      label: Text(
                        st.stage == AppUpdateStage.checking
                            ? 'Đang kiểm tra...'
                            : 'Kiểm tra bản mới',
                      ),
                    ),
                    if (hasUpdate && st.stage != AppUpdateStage.downloading)
                      FilledButton.icon(
                        onPressed: st.stage == AppUpdateStage.installing
                            ? null
                            : () => unawaited(
                                  updater.downloadAndInstallUpdate(rel),
                                ),
                        icon: Icon(
                          st.stage == AppUpdateStage.needsPermission ||
                                  st.stage == AppUpdateStage.readyToInstall
                              ? Icons.install_desktop_rounded
                              : Icons.download_rounded,
                          size: 17,
                        ),
                        label: Text(
                          st.stage == AppUpdateStage.needsPermission ||
                                  st.stage == AppUpdateStage.readyToInstall
                              ? 'Cài đặt ${rel.tagName}'
                              : 'Tải & Cập nhật ${rel.tagName} (${rel.assetSizeMb.toStringAsFixed(1)} MB)',
                        ),
                      ),
                    if (st.stage == AppUpdateStage.downloading)
                      OutlinedButton.icon(
                        onPressed: updater.cancelDownload,
                        icon: const Icon(Icons.cancel_outlined, size: 17),
                        label: const Text('Hủy tải'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
