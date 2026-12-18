import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _nicknameController = TextEditingController(text: 'Bạn');
  int _step = 0;
  String _selectedPersonaId = 'gentle_female';
  String _selectedPreset = 'office';
  String _chronotype = 'balanced';

  @override
  void dispose() {
    _pageController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    final db = ref.read(appDatabaseProvider);
    final persona = builtinPersonas.firstWhere(
      (p) => p.id == _selectedPersonaId,
      orElse: () => builtinPersonas.first,
    );
    final nick = _nicknameController.text.trim().isEmpty
        ? 'Bạn'
        : _nicknameController.text.trim();

    await db.applyRoutinePreset(_selectedPreset);
    await db.updateProfile(
      UserProfilesCompanion(
        nickname: Value(nick),
        userPronoun: Value(persona.defaultUserPronoun),
        companionPronoun: Value(persona.defaultCompanionPronoun),
        chronotype: Value(_chronotype),
        activePersonaId: Value(persona.id),
        activePetId: Value(persona.defaultPetId),
        onboardingCompleted: const Value(true),
      ),
    );
  }

  void _nextStep() {
    if (_step < 3) {
      setState(() => _step++);
      _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
              child: Row(
                children: [
                  Text(
                    'ReDawn',
                    style: TextStyle(
                      fontFamily: t.displayFontFamily,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: t.primary,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finishOnboarding,
                    child: Text(
                      'Bỏ qua',
                      style: TextStyle(color: t.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: LinearProgressIndicator(
                value: (_step + 1) / 4,
                minHeight: 6,
                borderRadius: BorderRadius.circular(99),
                backgroundColor: t.surfaceVariant,
                color: t.primary,
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomeStep(t),
                  _buildPersonaStep(t),
                  _buildRoutineStep(t),
                  _buildPermissionsStep(t),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  if (_step > 0)
                    OutlinedButton(
                      onPressed: () {
                        setState(() => _step--);
                        _pageController.animateToPage(
                          _step,
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                        );
                      },
                      child: const Text('Quay lại'),
                    ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _nextStep,
                    icon: Icon(
                      _step == 3
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(_step == 3 ? 'Bắt đầu ngay' : 'Tiếp tục'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(RedawnThemeTokens t) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 12),
        Center(
          child: PetCharacterView(
            imagePath: 'assets/pets/gentle_female/idle.png',
            size: 148,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Chào mừng đến với ReDawn',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: t.displayFontFamily,
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: t.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Báo thức, việc cần làm & người bạn đồng hành 100% riêng tư trên máy của bạn — không tài khoản, không thu thập dữ liệu.',
          textAlign: TextAlign.center,
          style: TextStyle(color: t.textSecondary, height: 1.45),
        ),
        const SizedBox(height: 24),
        Text(
          'Bạn muốn được gọi là gì?',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: t.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nicknameController,
          decoration: const InputDecoration(
            hintText: 'Ví dụ: Minh, Lan, Cậu chủ...',
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Nhịp sinh hoạt tự nhiên của bạn?',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: t.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _choiceChip('Dậy sớm', 'early_bird', _chronotype, (v) {
              setState(() => _chronotype = v);
            }),
            _choiceChip('Bình thường', 'balanced', _chronotype, (v) {
              setState(() => _chronotype = v);
            }),
            _choiceChip('Cú đêm', 'night_owl', _chronotype, (v) {
              setState(() => _chronotype = v);
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildPersonaStep(RedawnThemeTokens t) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Chọn Bạn đồng hành / Quản gia',
          style: TextStyle(
            fontFamily: t.displayFontFamily,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Mỗi cá tính có cách nói chuyện và chất giọng riêng. Bạn có thể đổi hoặc phối tự do với hình Pet bất cứ lúc nào.',
          style: TextStyle(color: t.textSecondary),
        ),
        const SizedBox(height: 16),
        ...builtinPersonas.map((p) {
          final pet = builtinPets.firstWhere((e) => e.id == p.defaultPetId);
          final selected = _selectedPersonaId == p.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => setState(() => _selectedPersonaId = p.id),
              borderRadius: BorderRadius.circular(t.cardRadius),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected
                      ? t.primary.withValues(alpha: 0.12)
                      : t.surface,
                  borderRadius: BorderRadius.circular(t.cardRadius),
                  border: Border.all(
                    color: selected
                        ? t.primary
                        : t.textSecondary.withValues(alpha: 0.15),
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    PetCharacterView(
                      imagePath: pet.sprites['idle']!,
                      size: 68,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            p.tagline,
                            style: TextStyle(
                              fontSize: 13,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle_rounded, color: t.primary),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRoutineStep(RedawnThemeTokens t) {
    final items = [
      ('office', 'Dân văn phòng', 'Dậy 06:45 · Làm 08:30–17:00 · Ngủ 23:00'),
      ('student', 'Sinh viên', 'Dậy 07:15 · Học 08:00–17:00 · Ngủ 23:45'),
      ('freelancer', 'Freelancer', 'Dậy 08:30 · Deep work · Ngủ 00:30'),
      ('night_owl', 'Ca đêm / Cú đêm', 'Dậy 13:30 · Làm 20:00–05:00 · Ngủ 07:00'),
    ];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Lịch trình hằng ngày',
          style: TextStyle(
            fontFamily: t.displayFontFamily,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Giúp ReDawn biết giờ nào bạn tập trung hoặc ngủ để không làm phiền, và nhận ra đúng lúc bạn thức khuya hay quá tải.',
          style: TextStyle(color: t.textSecondary),
        ),
        const SizedBox(height: 16),
        ...items.map((item) {
          final selected = _selectedPreset == item.$1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(t.cardRadius),
                side: BorderSide(
                  color: selected
                      ? t.primary
                      : t.textSecondary.withValues(alpha: 0.16),
                  width: selected ? 2 : 1,
                ),
              ),
              tileColor:
                  selected ? t.primary.withValues(alpha: 0.1) : t.surface,
              title: Text(
                item.$2,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(item.$3),
              trailing: selected
                  ? Icon(Icons.check_circle_rounded, color: t.primary)
                  : null,
              onTap: () => setState(() => _selectedPreset = item.$1),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPermissionsStep(RedawnThemeTokens t) {
    final display = ref.read(companionDisplayProvider);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Cấp quyền gọn nhẹ',
          style: TextStyle(
            fontFamily: t.displayFontFamily,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Bạn có thể cấp ngay hoặc bật sau trong phần Cài đặt bất cứ lúc nào.',
          style: TextStyle(color: t.textSecondary),
        ),
        const SizedBox(height: 16),
        _PermissionTile(
          icon: Icons.notifications_active_outlined,
          title: 'Thông báo & Báo thức',
          subtitle: 'Để chuông báo thức đánh thức đúng giờ khi tắt màn hình.',
          onGrant: () async {
            await Permission.notification.request();
            await Permission.scheduleExactAlarm.request();
          },
        ),
        const SizedBox(height: 10),
        _PermissionTile(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Pet Overlay nổi trên màn hình',
          subtitle:
              'Cho phép bạn đồng hành hiện bong bóng truyện tranh khi dùng app khác.',
          onGrant: () async {
            await display.requestOverlayPermission();
          },
        ),
      ],
    );
  }

  Widget _choiceChip(
    String label,
    String value,
    String current,
    ValueChanged<String> onSelected,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: value == current,
      onSelected: (_) => onSelected(value),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onGrant,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: t.primary.withValues(alpha: 0.14),
              foregroundColor: t.primary,
              child: Icon(icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12.5, color: t.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: onGrant,
              child: const Text('Cấp quyền'),
            ),
          ],
        ),
      ),
    );
  }
}
