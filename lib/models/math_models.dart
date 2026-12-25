import 'package:material_ui/material_ui.dart';

enum TopicType {
  counting,
  arithmetic,
  geometry,
  clock,
  wordProblem,
  mixed,
}

enum SpaceItemKind {
  star,
  rocket,
  planet,
  crystal,
  robot,
  ufo,
  moon,
  flower,
}

enum ShapeKind {
  circle,
  square,
  triangle,
  rectangle,
}

enum QuestionKind {
  countObjects,
  compareNumbers,
  compareGroups,
  sequenceMissing,
  arithmetic,
  missingOperand,
  identifyShape,
  shapeEdges,
  shapeRealObject,
  readClock,
  pickClock,
  wordProblem,
}

enum MascotMood {
  idle,
  happy,
  oops,
  celebrate,
}

class TopicMeta {
  const TopicMeta({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.planetName,
    required this.color,
    required this.secondaryColor,
    required this.icon,
    required this.questionCount,
  });

  final TopicType type;
  final String title;
  final String subtitle;
  final String planetName;
  final Color color;
  final Color secondaryColor;
  final IconData icon;
  final int questionCount;
}

const List<TopicMeta> kCoreTopics = [
  TopicMeta(
    type: TopicType.counting,
    title: 'Đếm & So sánh',
    subtitle: 'Đếm hình, dấu >, <, =',
    planetName: 'Sao Đếm Số',
    color: Color(0xFF38BDF8),
    secondaryColor: Color(0xFF0284C7),
    icon: Icons.auto_awesome_rounded,
    questionCount: 8,
  ),
  TopicMeta(
    type: TopicType.arithmetic,
    title: 'Cộng & Trừ ≤ 10',
    subtitle: 'Tính nhẩm kèm hình gợi ý',
    planetName: 'Hành Tinh Cộng Trừ',
    color: Color(0xFF34D399),
    secondaryColor: Color(0xFF059669),
    icon: Icons.calculate_rounded,
    questionCount: 8,
  ),
  TopicMeta(
    type: TopicType.geometry,
    title: 'Hình học vui',
    subtitle: 'Tròn, vuông, tam giác, chữ nhật',
    planetName: 'Trạm Hình Học',
    color: Color(0xFFFBBF24),
    secondaryColor: Color(0xFFD97706),
    icon: Icons.category_rounded,
    questionCount: 8,
  ),
  TopicMeta(
    type: TopicType.clock,
    title: 'Xem đồng hồ',
    subtitle: 'Nhận biết giờ đúng thật dễ',
    planetName: 'Tháp Thời Gian',
    color: Color(0xFFA78BFA),
    secondaryColor: Color(0xFF7C3AED),
    icon: Icons.schedule_rounded,
    questionCount: 8,
  ),
  TopicMeta(
    type: TopicType.wordProblem,
    title: 'Toán đố vũ trụ',
    subtitle: 'Truyện ngắn có hình minh họa',
    planetName: 'Phi Thuyền Đố Vui',
    color: Color(0xFFFB7185),
    secondaryColor: Color(0xFFE11D48),
    icon: Icons.menu_book_rounded,
    questionCount: 8,
  ),
];

const TopicMeta kMixedTopic = TopicMeta(
  type: TopicType.mixed,
  title: 'Phiêu lưu hỗn hợp',
  subtitle: '10 câu tổng hợp cả 5 hành tinh',
  planetName: 'Dải Ngân Hà',
  color: Color(0xFFF472B6),
  secondaryColor: Color(0xFF6366F1),
  icon: Icons.rocket_launch_rounded,
  questionCount: 10,
);

TopicMeta metaForTopic(TopicType type) {
  if (type == TopicType.mixed) return kMixedTopic;
  return kCoreTopics.firstWhere((t) => t.type == type);
}

class ChoiceOption {
  const ChoiceOption({
    required this.id,
    required this.label,
    this.subLabel,
    this.clockHour,
    this.shapeKind,
  });

  final String id;
  final String label;
  final String? subLabel;
  final int? clockHour;
  final ShapeKind? shapeKind;
}

class MathQuestion {
  const MathQuestion({
    required this.topic,
    required this.kind,
    required this.promptText,
    required this.spokenText,
    required this.choices,
    required this.correctChoiceId,
    this.itemKind = SpaceItemKind.star,
    this.secondaryItemKind,
    this.leftCount,
    this.rightCount,
    this.operatorSymbol,
    this.showMinusCrossed = false,
    this.sequenceValues,
    this.shapeKind,
    this.shapeColor,
    this.clockHour,
    this.realObjectName,
    this.hintText,
    this.explanationText,
    this.equationPreview,
    this.hasVisualHintToggle = false,
  });

  final TopicType topic;
  final QuestionKind kind;
  final String promptText;
  final String spokenText;
  final List<ChoiceOption> choices;
  final String correctChoiceId;

  final SpaceItemKind itemKind;
  final SpaceItemKind? secondaryItemKind;
  final int? leftCount;
  final int? rightCount;
  final String? operatorSymbol;
  final bool showMinusCrossed;
  final List<int?>? sequenceValues;
  final ShapeKind? shapeKind;
  final Color? shapeColor;
  final int? clockHour;
  final String? realObjectName;
  final String? hintText;
  final String? explanationText;
  final String? equationPreview;
  final bool hasVisualHintToggle;
}

String shapeNameVi(ShapeKind kind) {
  switch (kind) {
    case ShapeKind.circle:
      return 'Hình tròn';
    case ShapeKind.square:
      return 'Hình vuông';
    case ShapeKind.triangle:
      return 'Hình tam giác';
    case ShapeKind.rectangle:
      return 'Hình chữ nhật';
  }
}

String spaceItemPluralVi(SpaceItemKind kind) {
  switch (kind) {
    case SpaceItemKind.star:
      return 'ngôi sao';
    case SpaceItemKind.rocket:
      return 'tên lửa';
    case SpaceItemKind.planet:
      return 'hành tinh';
    case SpaceItemKind.crystal:
      return 'viên pha lê';
    case SpaceItemKind.robot:
      return 'chú robot';
    case SpaceItemKind.ufo:
      return 'đĩa bay';
    case SpaceItemKind.moon:
      return 'mặt trăng';
    case SpaceItemKind.flower:
      return 'bông hoa';
  }
}

class LessonResult {
  const LessonResult({
    required this.topic,
    required this.totalQuestions,
    required this.firstTryCorrect,
    required this.starsEarned,
  });

  final TopicType topic;
  final int totalQuestions;
  final int firstTryCorrect;
  final int starsEarned;
}
