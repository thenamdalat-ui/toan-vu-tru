import 'package:material_ui/material_ui.dart';
import '../models/math_models.dart';
import '../services/progress_service.dart';
import '../services/sound_service.dart';
import '../widgets/bibo_mascot.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/cosmic_button.dart';
import '../widgets/space_background.dart';
import 'quiz_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.result,
    required this.progress,
  });

  final LessonResult result;
  final ProgressService progress;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SoundService.instance.playWin();
      SoundService.instance.speak(
        'Chúc mừng bé đã hoàn thành ${metaForTopic(widget.result.topic).title}! Bé nhận được ${widget.result.starsEarned} ngôi sao vàng!',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final meta = metaForTopic(r.topic);
    final headline = r.starsEarned == 3
        ? 'Siêu sao vũ trụ!'
        : (r.starsEarned == 2 ? 'Làm tốt lắm bé ơi!' : 'Cố gắng rất đáng khen!');

    return Scaffold(
      body: SpaceBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BiboMascot(mood: MascotMood.celebrate, size: 120),
                      const SizedBox(height: 10),
                      Text(
                        headline,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFFEF08A),
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        meta.title,
                        style: const TextStyle(
                          color: Color(0xFFBAE6FD),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          final earned = i < r.starsEarned;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Transform.translate(
                              offset: Offset(0, i == 1 ? -12 : 0),
                              child: Icon(
                                Icons.star_rounded,
                                size: i == 1 ? 74 : 60,
                                color: earned
                                    ? const Color(0xFFFDE047)
                                    : Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: meta.color.withValues(alpha: 0.55),
                            width: 1.8,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatItem(
                              label: 'Đúng lần đầu',
                              value: '${r.firstTryCorrect}/${r.totalQuestions}',
                              color: const Color(0xFF34D399),
                            ),
                            Container(width: 1.5, height: 42, color: Colors.white24),
                            _StatItem(
                              label: 'Sao nhận được',
                              value: '+${r.starsEarned}',
                              color: const Color(0xFFFDE047),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      CosmicButton(
                        onTap: () {
                          SoundService.instance.playTap();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => QuizScreen(
                                topic: r.topic,
                                progress: widget.progress,
                              ),
                            ),
                          );
                        },
                        color: const Color(0xFF34D399),
                        shadowColor: const Color(0xFF059669),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.replay_rounded, color: Color(0xFF064E3B), size: 26),
                            SizedBox(width: 8),
                            Text(
                              'Chơi lại',
                              style: TextStyle(
                                color: Color(0xFF064E3B),
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      CosmicButton(
                        onTap: () {
                          SoundService.instance.playTap();
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        color: const Color(0xFF38BDF8),
                        shadowColor: const Color(0xFF0284C7),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.home_rounded, color: Color(0xFF082F49), size: 26),
                            SizedBox(width: 8),
                            Text(
                              'Về bản đồ vũ trụ',
                              style: TextStyle(
                                color: Color(0xFF082F49),
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned.fill(
              child: ConfettiOverlay(
                active: true,
                duration: Duration(milliseconds: 2200),
                particleCount: 48,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
