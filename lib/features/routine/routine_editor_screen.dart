import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';

class RoutineEditorScreen extends ConsumerStatefulWidget {
  const RoutineEditorScreen({super.key});

  @override
  ConsumerState<RoutineEditorScreen> createState() =>
      _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  String _dayType = 'weekday';

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final blocks = ref.watch(routineBlocksProvider).asData?.value ?? const [];
    final filtered = blocks.where((b) => b.dayType == _dayType).toList();
    final db = ref.read(appDatabaseProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Lịch trình hằng ngày')),
      body: LiquidGlassBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Chọn nhanh mẫu lịch trình hoặc nhấn vào từng khung giờ để chỉnh sửa.',
            style: TextStyle(color: t.textSecondary),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _presetButton(db, 'office', 'Văn phòng'),
              _presetButton(db, 'student', 'Sinh viên'),
              _presetButton(db, 'freelancer', 'Freelancer'),
              _presetButton(db, 'night_owl', 'Ca đêm'),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'weekday', label: Text('Ngày thường')),
              ButtonSegment(value: 'weekend', label: Text('Cuối tuần')),
            ],
            selected: {_dayType},
            onSelectionChanged: (s) => setState(() => _dayType = s.first),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Chưa có khung giờ riêng cho cuối tuần (hệ thống sẽ dùng tạm khung ngày thường).',
                  style: TextStyle(color: t.textSecondary),
                ),
              ),
            )
          else
            ...filtered.map((blk) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      title: Text(
                        blk.label,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${_fmt(blk.startMinute)} – ${_fmt(blk.endMinute)}'
                        '${blk.strictDnd ? ' · Không làm phiền (DND)' : ''}',
                      ),
                      trailing: Switch(
                        value: blk.strictDnd,
                        onChanged: (v) {
                          (db.update(db.dailyRoutineBlocks)
                                ..where((r) => r.id.equals(blk.id)))
                              .write(
                            DailyRoutineBlocksCompanion(
                              strictDnd: Value(v),
                            ),
                          );
                        },
                      ),
                      onTap: () => _editBlockTimes(context, db, blk),
                    ),
                  ),
                )),
        ],
      ),
        ),
      ),
    );
  }

  Widget _presetButton(AppDatabase db, String key, String label) {
    return OutlinedButton(
      onPressed: () async {
        await db.applyRoutinePreset(key);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Đã áp dụng lịch $label')),
          );
        }
      },
      child: Text(label),
    );
  }

  Future<void> _editBlockTimes(
    BuildContext context,
    AppDatabase db,
    DailyRoutineBlock blk,
  ) async {
    final start = await showTimePicker(
      context: context,
      helpText: 'Giờ bắt đầu: ${blk.label}',
      initialTime: TimeOfDay(
        hour: blk.startMinute ~/ 60,
        minute: blk.startMinute % 60,
      ),
    );
    if (start == null || !context.mounted) return;
    final end = await showTimePicker(
      context: context,
      helpText: 'Giờ kết thúc: ${blk.label}',
      initialTime: TimeOfDay(
        hour: blk.endMinute ~/ 60,
        minute: blk.endMinute % 60,
      ),
    );
    if (end == null) return;
    await (db.update(db.dailyRoutineBlocks)..where((r) => r.id.equals(blk.id)))
        .write(
      DailyRoutineBlocksCompanion(
        startMinute: Value(start.hour * 60 + start.minute),
        endMinute: Value(end.hour * 60 + end.minute),
      ),
    );
  }

  String _fmt(int min) {
    return '${(min ~/ 60).toString().padLeft(2, '0')}:${(min % 60).toString().padLeft(2, '0')}';
  }
}
