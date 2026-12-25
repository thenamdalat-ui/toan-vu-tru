import 'package:material_ui/material_ui.dart';
import '../models/math_models.dart';
import '../services/progress_service.dart';
import '../services/sound_service.dart';
import '../widgets/bibo_mascot.dart';
import '../widgets/cosmic_button.dart';
import '../widgets/space_background.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.progress});

  final ProgressService progress;

  void _openTopic(BuildContext context, TopicType topic) {
    SoundService.instance.playTap();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuizScreen(topic: topic, progress: progress),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    SoundService.instance.playTap();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E2248),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _SettingsSheet(progress: progress),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        final width = MediaQuery.sizeOf(context).width;
        final isTablet = width >= 680;
        final crossAxisCount = isTablet ? 3 : 2;

        return Scaffold(
          body: SpaceBackground(
            child: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    sliver: SliverToBoxAdapter(
                      child: _TopBar(
                        totalStars: progress.totalStars,
                        onSettingsTap: () => _openSettings(context),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: _WelcomeBanner(
                        completedCount: progress.totalCompleted(),
                        onGreetTap: () {
                          SoundService.instance.playTap();
                          SoundService.instance.speak(
                            'Xin chào phi hành gia nhí! Cùng Bi-Bo khám phá hành tinh toán học nhé!',
                            force: true,
                          );
                        },
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverToBoxAdapter(
                      child: _MixedMissionCard(
                        bestStars: progress.bestStars[TopicType.mixed] ?? 0,
                        onTap: () => _openTopic(context, TopicType.mixed),
                      ),
                    ),
                  ),
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(18, 4, 18, 10),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Icon(Icons.public_rounded, color: Color(0xFF7DD3FC), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Chọn hành tinh luyện tập',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: isTablet ? 1.15 : 0.94,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final meta = kCoreTopics[index];
                          return _PlanetTopicCard(
                            meta: meta,
                            bestStars: progress.bestStars[meta.type] ?? 0,
                            completed: progress.completedCount[meta.type] ?? 0,
                            onTap: () => _openTopic(context, meta.type),
                          );
                        },
                        childCount: kCoreTopics.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.totalStars,
    required this.onSettingsTap,
  });

  final int totalStars;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            'assets/images/bibo_avatar.png',
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const BiboMascot(size: 44),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Toán Vũ Trụ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
              Text(
                'Toán lớp 1 • Offline',
                style: TextStyle(
                  color: Color(0xFF93C5FD),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B).withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFBBF24), width: 1.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, color: Color(0xFFFDE047), size: 22),
              const SizedBox(width: 4),
              Text(
                '$totalStars',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        CosmicButton(
          onTap: onSettingsTap,
          color: const Color(0xFF334155),
          shadowColor: const Color(0xFF0F172A),
          depth: 3,
          borderRadius: 16,
          padding: const EdgeInsets.all(10),
          child: const Icon(Icons.settings_rounded, color: Colors.white, size: 22),
        ),
      ],
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({
    required this.completedCount,
    required this.onGreetTap,
  });

  final int completedCount;
  final VoidCallback onGreetTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onGreetTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF60A5FA).withValues(alpha: 0.4),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            const BiboMascot(mood: MascotMood.happy, size: 68),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chào phi hành gia nhí!',
                    style: TextStyle(
                      color: Color(0xFFFEF08A),
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    completedCount == 0
                        ? 'Chọn 1 hành tinh để cùng Bi-Bo chinh phục nhé!'
                        : 'Bé đã hoàn thành $completedCount chuyến bay. Giỏi quá!',
                    style: const TextStyle(
                      color: Color(0xFFE2E8F0),
                      fontSize: 13.5,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.25),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.volume_up_rounded,
                color: Color(0xFF7DD3FC),
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MixedMissionCard extends StatelessWidget {
  const _MixedMissionCard({
    required this.bestStars,
    required this.onTap,
  });

  final int bestStars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CosmicButton(
      onTap: onTap,
      color: const Color(0xFF6366F1),
      shadowColor: const Color(0xFF3730A3),
      borderRadius: 24,
      depth: 6,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFDE047), Color(0xFFFB7185)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.rocket_launch_rounded,
              color: Color(0xFF1E1B4B),
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Phiêu lưu hỗn hợp',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  '10 câu tổng hợp cả 5 hành tinh',
                  style: TextStyle(
                    color: Color(0xFFE0E7FF),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (bestStars > 0) ...[
                  const SizedBox(height: 5),
                  _StarRow(earned: bestStars, size: 17),
                ],
              ],
            ),
          ),
          const Icon(
            Icons.play_circle_fill_rounded,
            color: Color(0xFFFEF08A),
            size: 40,
          ),
        ],
      ),
    );
  }
}

class _PlanetTopicCard extends StatelessWidget {
  const _PlanetTopicCard({
    required this.meta,
    required this.bestStars,
    required this.completed,
    required this.onTap,
  });

  final TopicMeta meta;
  final int bestStars;
  final int completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CosmicButton(
      onTap: onTap,
      color: Colors.white,
      shadowColor: meta.secondaryColor,
      borderColor: meta.color.withValues(alpha: 0.7),
      borderWidth: 2,
      borderRadius: 24,
      depth: 6,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [meta.color, meta.secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(meta.icon, color: Colors.white, size: 28),
              ),
              if (completed > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: meta.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$completed lần',
                    style: TextStyle(
                      color: meta.secondaryColor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meta.title,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                meta.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ],
          ),
          _StarRow(earned: bestStars, size: 20, emptyColor: const Color(0xFFCBD5E1)),
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({
    required this.earned,
    this.size = 18,
    this.emptyColor = const Color(0x44FFFFFF),
  });

  final int earned;
  final double size;
  final Color emptyColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final filled = i < earned;
        return Padding(
          padding: const EdgeInsets.only(right: 2),
          child: Icon(
            Icons.star_rounded,
            size: size,
            color: filled ? const Color(0xFFF59E0B) : emptyColor,
          ),
        );
      }),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.progress});

  final ProgressService progress;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        final ttsReady = SoundService.instance.ttsAvailable;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Cài đặt & Góc phụ huynh',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: const Color(0xFF34D399),
                  title: const Text(
                    'Hiệu ứng âm thanh vui nhộn',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  value: progress.soundEnabled,
                  onChanged: (v) async {
                    await progress.setSoundEnabled(v);
                    SoundService.instance.soundEnabled = v;
                    if (v) SoundService.instance.playTap();
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: const Color(0xFF38BDF8),
                  title: const Text(
                    'Giọng đọc tiếng Việt',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  value: progress.voiceEnabled,
                  onChanged: (v) async {
                    await progress.setVoiceEnabled(v);
                    SoundService.instance.voiceEnabled = v;
                    if (v) {
                      SoundService.instance.speak('Xin chào bé!');
                    } else {
                      SoundService.instance.stopSpeaking();
                    }
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: const Color(0xFFA78BFA),
                  title: const Text(
                    'Tự động đọc đề khi qua câu mới',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  value: progress.autoRead,
                  onChanged: progress.voiceEnabled
                      ? (v) => progress.setAutoRead(v)
                      : null,
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ttsReady
                        ? const Color(0xFF065F46).withValues(alpha: 0.45)
                        : const Color(0xFF78350F).withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: ttsReady
                          ? const Color(0xFF34D399)
                          : const Color(0xFFFBBF24),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        ttsReady ? Icons.check_circle_rounded : Icons.info_rounded,
                        color: ttsReady
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFFFDE68A),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ttsReady
                              ? 'Giọng đọc tiếng Việt offline đã sẵn sàng trên thiết bị!'
                              : 'Chưa thấy gói giọng nói Tiếng Việt offline trên máy. Bố mẹ vào Cài đặt → Ngôn ngữ → Chuyển văn bản thành giọng nói để tải gói Tiếng Việt nhé.',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: Color(0xFF7DD3FC), size: 18),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Hoạt động 100% offline • Không quảng cáo',
                        style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Xóa toàn bộ tiến độ?'),
                            content: const Text(
                              'Số sao và lịch sử hoàn thành của bé sẽ được đặt lại về 0.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Hủy'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFE11D48),
                                ),
                                child: const Text('Xóa'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await progress.resetAll();
                        }
                      },
                      child: const Text(
                        'Đặt lại sao',
                        style: TextStyle(color: Color(0xFFFB7185)),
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
