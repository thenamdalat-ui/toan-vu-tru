import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/math_models.dart';
import '../services/progress_service.dart';
import '../services/question_generator.dart';
import '../services/sound_service.dart';
import '../widgets/bibo_mascot.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/cosmic_button.dart';
import '../widgets/space_art.dart';
import '../widgets/space_background.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.topic,
    required this.progress,
  });

  final TopicType topic;
  final ProgressService progress;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final QuestionGenerator _generator = QuestionGenerator();
  final Random _rng = Random();

  late List<MathQuestion> _questions;
  int _currentIndex = 0;
  int _firstTryCorrect = 0;
  bool _answeredWrongOnCurrent = false;
  bool _solved = false;
  bool _showVisualHint = false;
  bool _celebrating = false;

  final Set<String> _wrongChoiceIds = {};
  final Map<int, int> _countedIndices = {}; // item index -> assigned badge number
  MascotMood _mood = MascotMood.idle;
  String _feedbackText = '';

  static const _praiseMessages = [
    'Giỏi lắm! Đúng rồi!',
    'Tuyệt vời! Bé siêu quá!',
    'Xuất sắc! Chuẩn luôn!',
    'Chính xác! Tặng bé 1 ngôi sao!',
    'Hoan hô! Phi hành gia tài ba!',
  ];

  static const _retryMessages = [
    'Chưa đúng rồi, bé thử lại nhé!',
    'Gần đúng rồi, nhìn kỹ thêm chút nào!',
    'Không sao đâu, Bi-Bo cổ vũ bé thử lại!',
  ];

  MathQuestion get _question => _questions[_currentIndex];
  TopicMeta get _meta => metaForTopic(widget.topic);

  @override
  void initState() {
    super.initState();
    _questions = _generator.generateSession(widget.topic);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeReadQuestion();
    });
  }

  void _maybeReadQuestion() {
    if (!mounted) return;
    if (widget.progress.autoRead && widget.progress.voiceEnabled) {
      SoundService.instance.speak(_question.spokenText);
    }
  }

  void _onTapCountItem(int itemIdx) {
    if (_countedIndices.containsKey(itemIdx)) return;
    final nextNum = _countedIndices.length + 1;
    setState(() => _countedIndices[itemIdx] = nextNum);
    SoundService.instance.playCount();
    SoundService.instance.speak('$nextNum');
  }

  void _onSelectChoice(ChoiceOption option) {
    if (_solved || _wrongChoiceIds.contains(option.id)) return;

    if (option.id == _question.correctChoiceId) {
      final praise = _praiseMessages[_rng.nextInt(_praiseMessages.length)];
      setState(() {
        _solved = true;
        _mood = MascotMood.happy;
        _feedbackText = praise;
        _celebrating = true;
        if (!_answeredWrongOnCurrent) {
          _firstTryCorrect++;
        }
      });
      SoundService.instance.playCorrect();
      SoundService.instance.speak(praise);
    } else {
      final retry = _retryMessages[_rng.nextInt(_retryMessages.length)];
      setState(() {
        _answeredWrongOnCurrent = true;
        _wrongChoiceIds.add(option.id);
        _mood = MascotMood.oops;
        _feedbackText = retry;
        if (_question.hasVisualHintToggle) {
          _showVisualHint = true;
        }
      });
      SoundService.instance.playWrong();
      SoundService.instance.speak(retry);
    }
  }

  Future<void> _nextQuestion() async {
    SoundService.instance.playTap();
    if (_currentIndex + 1 >= _questions.length) {
      final total = _questions.length;
      final ratio = _firstTryCorrect / total;
      final stars = ratio >= 0.85 ? 3 : (ratio >= 0.55 ? 2 : 1);
      final result = LessonResult(
        topic: widget.topic,
        totalQuestions: total,
        firstTryCorrect: _firstTryCorrect,
        starsEarned: stars,
      );
      await widget.progress.recordResult(result);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            result: result,
            progress: widget.progress,
          ),
        ),
      );
      return;
    }

    setState(() {
      _currentIndex++;
      _answeredWrongOnCurrent = false;
      _solved = false;
      _showVisualHint = false;
      _celebrating = false;
      _wrongChoiceIds.clear();
      _countedIndices.clear();
      _mood = MascotMood.idle;
      _feedbackText = '';
    });
    _maybeReadQuestion();
  }

  @override
  void dispose() {
    SoundService.instance.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _question;
    final total = _questions.length;
    final fraction = (_currentIndex + (_solved ? 1 : 0)) / total;
    final currentMeta = metaForTopic(q.topic);

    return Scaffold(
      body: SpaceBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  _QuizTopBar(
                    current: _currentIndex + 1,
                    total: total,
                    progress: fraction,
                    accentColor: _meta.color,
                    voiceEnabled: widget.progress.voiceEnabled,
                    onBack: () {
                      SoundService.instance.playTap();
                      SoundService.instance.stopSpeaking();
                      Navigator.of(context).pop();
                    },
                    onToggleVoice: () async {
                      final next = !widget.progress.voiceEnabled;
                      await widget.progress.setVoiceEnabled(next);
                      SoundService.instance.voiceEnabled = next;
                      if (next) {
                        SoundService.instance.speak(q.spokenText);
                      } else {
                        SoundService.instance.stopSpeaking();
                      }
                      if (mounted) setState(() {});
                    },
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      child: Column(
                        children: [
                          _MascotPromptRow(
                            mood: _mood,
                            topicLabel: currentMeta.title,
                            topicColor: currentMeta.color,
                            message: _feedbackText.isNotEmpty
                                ? _feedbackText
                                : (q.hintText ?? 'Bé chọn đáp án đúng nhé!'),
                            onSpeakTap: () {
                              SoundService.instance.playTap();
                              SoundService.instance.speak(q.spokenText, force: true);
                            },
                          ),
                          const SizedBox(height: 12),
                          _QuestionCard(
                            question: q,
                            accentColor: currentMeta.color,
                            countedIndices: _countedIndices,
                            showVisualHint: _showVisualHint || q.kind == QuestionKind.wordProblem,
                            onTapCountItem: _onTapCountItem,
                            onToggleHint: () {
                              SoundService.instance.playTap();
                              setState(() => _showVisualHint = !_showVisualHint);
                            },
                            onSpeakTap: () {
                              SoundService.instance.playTap();
                              SoundService.instance.speak(q.spokenText, force: true);
                            },
                          ),
                          const SizedBox(height: 18),
                          _ChoicesArea(
                            question: q,
                            solved: _solved,
                            wrongIds: _wrongChoiceIds,
                            onSelect: _onSelectChoice,
                          ),
                          if (_solved) ...[
                            const SizedBox(height: 16),
                            _SolvedBanner(
                              explanation: q.explanationText ?? '',
                              isLast: _currentIndex + 1 == total,
                              onNext: _nextQuestion,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: ConfettiOverlay(active: _celebrating),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizTopBar extends StatelessWidget {
  const _QuizTopBar({
    required this.current,
    required this.total,
    required this.progress,
    required this.accentColor,
    required this.voiceEnabled,
    required this.onBack,
    required this.onToggleVoice,
  });

  final int current;
  final int total;
  final double progress;
  final Color accentColor;
  final bool voiceEnabled;
  final VoidCallback onBack;
  final VoidCallback onToggleVoice;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Row(
        children: [
          CosmicButton(
            onTap: onBack,
            color: const Color(0xFF334155),
            shadowColor: const Color(0xFF0F172A),
            depth: 3,
            borderRadius: 14,
            padding: const EdgeInsets.all(9),
            child: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Câu $current / $total',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Icon(Icons.public_rounded, color: Color(0xFFFDE047), size: 17),
                  ],
                ),
                const SizedBox(height: 5),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final barW = constraints.maxWidth;
                    final fillW = (barW * progress.clamp(0.06, 1.0));
                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          height: 12,
                          width: fillW,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [accentColor, const Color(0xFFFDE047)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CosmicButton(
            onTap: onToggleVoice,
            color: voiceEnabled ? const Color(0xFF0284C7) : const Color(0xFF475569),
            shadowColor: const Color(0xFF0F172A),
            depth: 3,
            borderRadius: 14,
            padding: const EdgeInsets.all(9),
            child: Icon(
              voiceEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _MascotPromptRow extends StatelessWidget {
  const _MascotPromptRow({
    required this.mood,
    required this.topicLabel,
    required this.topicColor,
    required this.message,
    required this.onSpeakTap,
  });

  final MascotMood mood;
  final String topicLabel;
  final Color topicColor;
  final String message;
  final VoidCallback onSpeakTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        BiboMascot(mood: mood, size: 62),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: onSpeakTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: mood == MascotMood.happy
                      ? const Color(0xFF34D399)
                      : (mood == MascotMood.oops
                          ? const Color(0xFFFBBF24)
                          : topicColor.withValues(alpha: 0.5)),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topicLabel,
                          style: TextStyle(
                            color: topicColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          message,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.record_voice_over_rounded,
                    color: Color(0xFF7DD3FC),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.accentColor,
    required this.countedIndices,
    required this.showVisualHint,
    required this.onTapCountItem,
    required this.onToggleHint,
    required this.onSpeakTap,
  });

  final MathQuestion question;
  final Color accentColor;
  final Map<int, int> countedIndices;
  final bool showVisualHint;
  final ValueChanged<int> onTapCountItem;
  final VoidCallback onToggleHint;
  final VoidCallback onSpeakTap;

  @override
  Widget build(BuildContext context) {
    final isWordProblem = question.kind == QuestionKind.wordProblem;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.35),
            offset: const Offset(0, 7),
            blurRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            offset: const Offset(0, 12),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  question.promptText,
                  textAlign: isWordProblem ? TextAlign.left : TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF0F172A),
                    fontSize: isWordProblem ? 19.5 : 22,
                    fontWeight: FontWeight.w900,
                    height: 1.32,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onSpeakTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.volume_up_rounded,
                    color: Color(0xFF0284C7),
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildVisualBody(),
          if (question.hasVisualHintToggle) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onToggleHint,
              icon: Icon(
                showVisualHint ? Icons.visibility_off_rounded : Icons.lightbulb_rounded,
                size: 20,
              ),
              label: Text(
                showVisualHint ? 'Ẩn hình gợi ý' : 'Xem hình gợi ý',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF0284C7),
                backgroundColor: const Color(0xFFE0F2FE),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVisualBody() {
    switch (question.kind) {
      case QuestionKind.countObjects:
        final count = question.leftCount ?? 1;
        return Column(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: List.generate(count, (i) {
                return GestureDetector(
                  onTap: () => onTapCountItem(i),
                  child: SpaceItemWidget(
                    kind: question.itemKind,
                    size: count <= 6 ? 62 : 52,
                    countBadge: countedIndices[i],
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            Text(
              countedIndices.isEmpty
                  ? 'Mẹo: Chạm vào từng hình để đếm nhé!'
                  : 'Bé đã đếm được: ${countedIndices.length}',
              style: const TextStyle(
                color: Color(0xFF059669),
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        );

      case QuestionKind.compareGroups:
        return Row(
          children: [
            Expanded(
              child: _GroupBox(
                itemKind: question.itemKind,
                count: question.leftCount ?? 0,
                borderColor: const Color(0xFF38BDF8),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: _BlankBox(size: 52),
            ),
            Expanded(
              child: _GroupBox(
                itemKind: question.itemKind,
                count: question.rightCount ?? 0,
                borderColor: const Color(0xFFA78BFA),
              ),
            ),
          ],
        );

      case QuestionKind.compareNumbers:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _NumberTile(value: '${question.leftCount}', color: const Color(0xFF0EA5E9)),
            const SizedBox(width: 14),
            const _BlankBox(size: 64),
            const SizedBox(width: 14),
            _NumberTile(value: '${question.rightCount}', color: const Color(0xFF8B5CF6)),
          ],
        );

      case QuestionKind.sequenceMissing:
        final vals = question.sequenceValues ?? [];
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: vals.map((v) {
            if (v == null) return const _BlankBox(size: 62);
            return _NumberTile(value: '$v', color: const Color(0xFF0284C7), size: 62);
          }).toList(),
        );

      case QuestionKind.arithmetic:
        final a = question.leftCount ?? 0;
        final b = question.rightCount ?? 0;
        final op = question.operatorSymbol ?? '+';
        return Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _NumberTile(value: '$a', color: const Color(0xFF10B981), size: 60),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      op,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  _NumberTile(value: '$b', color: const Color(0xFF0EA5E9), size: 60),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '=',
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const _BlankBox(size: 60),
                ],
              ),
            ),
            if (showVisualHint) ...[
              const SizedBox(height: 16),
              _OperationVisual(question: question),
            ],
          ],
        );

      case QuestionKind.missingOperand:
        final total = (question.leftCount ?? 0) + (question.rightCount ?? 0);
        return Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _NumberTile(
                    value: '${question.leftCount}',
                    color: const Color(0xFF10B981),
                    size: 60,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '+',
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const _BlankBox(size: 60),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '=',
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900),
                    ),
                  ),
                  _NumberTile(value: '$total', color: const Color(0xFFF59E0B), size: 60),
                ],
              ),
            ),
            if (showVisualHint) ...[
              const SizedBox(height: 16),
              _OperationVisual(question: question, hideRightOutline: true),
            ],
          ],
        );

      case QuestionKind.identifyShape:
      case QuestionKind.shapeEdges:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: GeometricShapeWidget(
            kind: question.shapeKind ?? ShapeKind.circle,
            color: question.shapeColor ?? const Color(0xFFFBBF24),
            size: 138,
          ),
        );

      case QuestionKind.shapeRealObject:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFBBF24), width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Color(0xFFD97706), size: 32),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  question.realObjectName ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        );

      case QuestionKind.readClock:
        return Column(
          children: [
            SpaceClockWidget(hour: question.clockHour ?? 12, size: 196),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: Color(0xFFF43F5E), label: 'Kim ngắn: Giờ'),
                SizedBox(width: 16),
                _LegendDot(color: Color(0xFF0EA5E9), label: 'Kim dài: Phút (12)'),
              ],
            ),
          ],
        );

      case QuestionKind.pickClock:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFEDE9FE),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF8B5CF6), width: 2.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.schedule_rounded, color: Color(0xFF7C3AED), size: 36),
              const SizedBox(width: 10),
              Text(
                '${question.clockHour} giờ',
                style: const TextStyle(
                  color: Color(0xFF5B21B6),
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );

      case QuestionKind.wordProblem:
        return _OperationVisual(question: question);
    }
  }
}

class _OperationVisual extends StatelessWidget {
  const _OperationVisual({
    required this.question,
    this.hideRightOutline = false,
  });

  final MathQuestion question;
  final bool hideRightOutline;

  @override
  Widget build(BuildContext context) {
    final a = question.leftCount ?? 0;
    final b = question.rightCount ?? 0;
    final isMinus = question.operatorSymbol == '-';

    if (isMinus) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFDA4AF), width: 1.8),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: List.generate(a, (i) {
            final crossed = i >= (a - b);
            return SpaceItemWidget(
              kind: question.itemKind,
              size: a <= 7 ? 46 : 40,
              crossedOut: crossed,
            );
          }),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF86EFAC), width: 1.8),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: List.generate(
              a,
              (_) => SpaceItemWidget(kind: question.itemKind, size: 42),
            ),
          ),
          const Text(
            '+',
            style: TextStyle(
              color: Color(0xFF059669),
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (hideRightOutline)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF34D399), width: 2),
              ),
              child: const Text(
                '? hình',
                style: TextStyle(
                  color: Color(0xFF059669),
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: List.generate(
                b,
                (_) => SpaceItemWidget(kind: question.itemKind, size: 42),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupBox extends StatelessWidget {
  const _GroupBox({
    required this.itemKind,
    required this.count,
    required this.borderColor,
  });

  final SpaceItemKind itemKind;
  final int count;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 108),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: borderColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: List.generate(
              count,
              (_) => SpaceItemWidget(kind: itemKind, size: count <= 6 ? 34 : 28),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$count',
            style: TextStyle(
              color: Color.lerp(borderColor, Colors.black, 0.35),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.value,
    required this.color,
    this.size = 66,
  });

  final String value;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2.5),
      ),
      child: Text(
        value,
        style: TextStyle(
          color: Color.lerp(color, Colors.black, 0.32),
          fontSize: size * 0.48,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _BlankBox extends StatelessWidget {
  const _BlankBox({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF59E0B), width: 2.8),
      ),
      child: Text(
        '?',
        style: TextStyle(
          color: const Color(0xFFD97706),
          fontSize: size * 0.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF475569),
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ChoicesArea extends StatelessWidget {
  const _ChoicesArea({
    required this.question,
    required this.solved,
    required this.wrongIds,
    required this.onSelect,
  });

  final MathQuestion question;
  final bool solved;
  final Set<String> wrongIds;
  final ValueChanged<ChoiceOption> onSelect;

  @override
  Widget build(BuildContext context) {
    final choices = question.choices;

    if (question.kind == QuestionKind.pickClock) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: choices.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.08,
        ),
        itemBuilder: (context, index) {
          final c = choices[index];
          final state = _buttonStyle(c.id);
          return CosmicButton(
            onTap: () => onSelect(c),
            color: state.bg,
            shadowColor: state.shadow,
            borderColor: state.border,
            borderWidth: 2.5,
            borderRadius: 24,
            depth: 5,
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SpaceClockWidget(hour: c.clockHour ?? 12, size: 108),
              ],
            ),
          );
        },
      );
    }

    if (choices.length == 3) {
      return Row(
        children: choices.map((c) {
          final state = _buttonStyle(c.id);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: CosmicButton(
                onTap: () => onSelect(c),
                color: state.bg,
                shadowColor: state.shadow,
                borderColor: state.border,
                borderWidth: 2.5,
                borderRadius: 22,
                depth: 6,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      c.label,
                      style: TextStyle(
                        color: state.fg,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (c.subLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        c.subLabel!,
                        style: TextStyle(
                          color: state.fg.withValues(alpha: 0.8),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    }

    final isShapeText = question.kind == QuestionKind.identifyShape ||
        question.kind == QuestionKind.shapeRealObject;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: choices.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: isShapeText ? 2.15 : 1.95,
      ),
      itemBuilder: (context, index) {
        final c = choices[index];
        final state = _buttonStyle(c.id);
        return CosmicButton(
          onTap: () => onSelect(c),
          color: state.bg,
          shadowColor: state.shadow,
          borderColor: state.border,
          borderWidth: 2.5,
          borderRadius: 22,
          depth: 6,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                c.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: state.fg,
                  fontSize: isShapeText ? 21 : 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  ({Color bg, Color fg, Color shadow, Color border}) _buttonStyle(String id) {
    final isCorrect = id == question.correctChoiceId;
    final isWrong = wrongIds.contains(id);

    if (solved && isCorrect) {
      return (
        bg: const Color(0xFF10B981),
        fg: Colors.white,
        shadow: const Color(0xFF047857),
        border: const Color(0xFF6EE7B7),
      );
    }
    if (isWrong) {
      return (
        bg: const Color(0xFFFEE2E2),
        fg: const Color(0xFF991B1B),
        shadow: const Color(0xFFDC2626),
        border: const Color(0xFFFCA5A5),
      );
    }
    return (
      bg: Colors.white,
      fg: const Color(0xFF0F172A),
      shadow: const Color(0xFF94A3B8),
      border: const Color(0xFFCBD5E1),
    );
  }
}

class _SolvedBanner extends StatelessWidget {
  const _SolvedBanner({
    required this.explanation,
    required this.isLast,
    required this.onNext,
  });

  final String explanation;
  final bool isLast;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF34D399), width: 2),
      ),
      child: Column(
        children: [
          if (explanation.isNotEmpty) ...[
            Text(
              explanation,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFECFDF5),
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
          ],
          CosmicButton(
            onTap: onNext,
            color: const Color(0xFF34D399),
            shadowColor: const Color(0xFF059669),
            borderRadius: 20,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isLast ? 'Xem kết quả' : 'Câu tiếp theo',
                  style: const TextStyle(
                    color: Color(0xFF064E3B),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isLast ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded,
                  color: const Color(0xFF064E3B),
                  size: 26,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
