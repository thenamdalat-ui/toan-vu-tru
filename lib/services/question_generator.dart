import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/math_models.dart';

class QuestionGenerator {
  QuestionGenerator({Random? random}) : _rng = random ?? Random();

  final Random _rng;

  static const List<SpaceItemKind> _allItems = SpaceItemKind.values;
  static const List<ShapeKind> _allShapes = ShapeKind.values;
  static const List<Color> _shapeColors = [
    Color(0xFF38BDF8),
    Color(0xFF34D399),
    Color(0xFFFBBF24),
    Color(0xFFFB7185),
    Color(0xFFA78BFA),
    Color(0xFFFB923C),
  ];

  List<MathQuestion> generateSession(TopicType topic, {int? count}) {
    final targetCount = count ?? metaForTopic(topic).questionCount;
    final questions = <MathQuestion>[];
    final seenPrompts = <String>{};

    for (var i = 0; i < targetCount; i++) {
      MathQuestion? candidate;
      for (var attempt = 0; attempt < 15; attempt++) {
        final effectiveTopic = topic == TopicType.mixed
            ? kCoreTopics[i % kCoreTopics.length].type
            : topic;
        candidate = _generateOne(effectiveTopic, index: i, total: targetCount);
        final key = '${candidate.kind.name}:${candidate.promptText}:${candidate.leftCount}:${candidate.rightCount}:${candidate.clockHour}:${candidate.shapeKind?.name}';
        if (!seenPrompts.contains(key)) {
          seenPrompts.add(key);
          break;
        }
      }
      questions.add(candidate!);
    }

    if (topic == TopicType.mixed) {
      questions.shuffle(_rng);
    }
    return questions;
  }

  MathQuestion _generateOne(TopicType topic, {required int index, required int total}) {
    switch (topic) {
      case TopicType.counting:
        final roll = index % 4;
        if (roll == 0) return _countObjectsQuestion();
        if (roll == 1) return _compareGroupsQuestion();
        if (roll == 2) return _compareNumbersQuestion();
        return _sequenceMissingQuestion();

      case TopicType.arithmetic:
        final roll = index % 4;
        if (roll == 0 || roll == 2) return _additionQuestion();
        if (roll == 1) return _subtractionQuestion();
        return _rng.nextBool() ? _subtractionQuestion() : _missingOperandQuestion();

      case TopicType.geometry:
        final roll = index % 3;
        if (roll == 0) return _identifyShapeQuestion();
        if (roll == 1) return _shapeRealObjectQuestion();
        return _shapeEdgesQuestion();

      case TopicType.clock:
        return index.isEven ? _readClockQuestion() : _pickClockQuestion();

      case TopicType.wordProblem:
        return _wordProblemQuestion();

      case TopicType.mixed:
        return _additionQuestion();
    }
  }

  SpaceItemKind _randomItem([SpaceItemKind? exclude]) {
    final pool = exclude == null
        ? _allItems
        : _allItems.where((e) => e != exclude).toList();
    return pool[_rng.nextInt(pool.length)];
  }

  List<ChoiceOption> _numericChoices(
    int correct, {
    int minValue = 0,
    int maxValue = 10,
    int optionCount = 4,
    String suffix = '',
  }) {
    final values = <int>{correct};
    final offsets = [-3, -2, -1, 1, 2, 3]..shuffle(_rng);
    for (final d in offsets) {
      if (values.length >= optionCount) break;
      final candidate = correct + d;
      if (candidate >= minValue && candidate <= maxValue) {
        values.add(candidate);
      }
    }
    var fill = minValue;
    while (values.length < optionCount && fill <= maxValue) {
      values.add(fill);
      fill++;
    }
    final list = values.toList()..shuffle(_rng);
    return list
        .map((v) => ChoiceOption(id: '$v', label: '$v$suffix'))
        .toList();
  }

  MathQuestion _countObjectsQuestion() {
    final item = _randomItem();
    final count = 1 + _rng.nextInt(10); // 1..10
    final itemName = spaceItemPluralVi(item);
    return MathQuestion(
      topic: TopicType.counting,
      kind: QuestionKind.countObjects,
      promptText: 'Có bao nhiêu $itemName?',
      spokenText: 'Bé hãy đếm xem có bao nhiêu $itemName. Có thể chạm vào từng hình để đếm nhé!',
      itemKind: item,
      leftCount: count,
      choices: _numericChoices(count, minValue: 1, maxValue: 10),
      correctChoiceId: '$count',
      hintText: 'Chạm vào từng hình để đếm từ 1 đến $count nhé!',
      explanationText: 'Có tất cả $count $itemName.',
    );
  }

  MathQuestion _compareGroupsQuestion() {
    final item = _randomItem();
    final diffRoll = _rng.nextInt(5); // 20% equal, 40% >, 40% <
    int left = 1 + _rng.nextInt(9);
    int right;
    if (diffRoll == 0) {
      right = left;
    } else if (diffRoll <= 2) {
      right = max(1, left - (1 + _rng.nextInt(3)));
      if (right == left) left = min(10, left + 1);
    } else {
      right = min(10, left + (1 + _rng.nextInt(3)));
      if (right == left) right = min(10, right + 1);
      if (right == left) left = max(1, left - 1);
    }
    final symbol = left > right ? '>' : (left < right ? '<' : '=');
    final word = left > right ? 'lớn hơn' : (left < right ? 'bé hơn' : 'bằng');
    return MathQuestion(
      topic: TopicType.counting,
      kind: QuestionKind.compareGroups,
      promptText: 'Chọn dấu thích hợp vào ô trống',
      spokenText: 'Bên trái có $left ${spaceItemPluralVi(item)}, bên phải có $right ${spaceItemPluralVi(item)}. Bé chọn dấu lớn hơn, bé hơn hay bằng?',
      itemKind: item,
      leftCount: left,
      rightCount: right,
      choices: const [
        ChoiceOption(id: '>', label: '>', subLabel: 'Lớn hơn'),
        ChoiceOption(id: '=', label: '=', subLabel: 'Bằng'),
        ChoiceOption(id: '<', label: '<', subLabel: 'Bé hơn'),
      ],
      correctChoiceId: symbol,
      explanationText: '$left $word $right nên chọn dấu $symbol.',
    );
  }

  MathQuestion _compareNumbersQuestion() {
    final roll = _rng.nextInt(5);
    int left = _rng.nextInt(11);
    int right;
    if (roll == 0) {
      right = left;
    } else if (roll <= 2) {
      right = _rng.nextInt(11);
      if (left == right) left = (left + 2) % 11;
    } else {
      right = _rng.nextInt(11);
      if (left == right) right = (right + 3) % 11;
    }
    final symbol = left > right ? '>' : (left < right ? '<' : '=');
    final word = left > right ? 'lớn hơn' : (left < right ? 'bé hơn' : 'bằng');
    return MathQuestion(
      topic: TopicType.counting,
      kind: QuestionKind.compareNumbers,
      promptText: 'So sánh hai số sau',
      spokenText: 'Số $left lớn hơn, bé hơn hay bằng số $right?',
      leftCount: left,
      rightCount: right,
      choices: const [
        ChoiceOption(id: '>', label: '>', subLabel: 'Lớn hơn'),
        ChoiceOption(id: '=', label: '=', subLabel: 'Bằng'),
        ChoiceOption(id: '<', label: '<', subLabel: 'Bé hơn'),
      ],
      correctChoiceId: symbol,
      explanationText: 'Số $left $word số $right ($left $symbol $right).',
    );
  }

  MathQuestion _sequenceMissingQuestion() {
    final ascending = _rng.nextBool();
    final start = ascending ? _rng.nextInt(7) : (4 + _rng.nextInt(7)); // 0..6 or 4..10
    final seq = List<int>.generate(4, (i) => ascending ? start + i : start - i);
    final missingIdx = 1 + _rng.nextInt(2); // middle spot for clarity
    final answer = seq[missingIdx];
    final nullable = seq.map<int?>((v) => v == answer ? null : v).toList();
    return MathQuestion(
      topic: TopicType.counting,
      kind: QuestionKind.sequenceMissing,
      promptText: ascending
          ? 'Số nào còn thiếu trong dãy tăng dần?'
          : 'Số nào còn thiếu trong dãy đếm ngược?',
      spokenText: 'Số nào còn thiếu trong dãy số này?',
      sequenceValues: nullable,
      choices: _numericChoices(answer, minValue: 0, maxValue: 10),
      correctChoiceId: '$answer',
      explanationText: 'Dãy số đúng là: ${seq.join(", ")}.',
    );
  }

  MathQuestion _additionQuestion() {
    // Non-carry addition strictly within 10
    final a = 1 + _rng.nextInt(9); // 1..9
    final maxB = 10 - a;
    final b = _rng.nextInt(maxB + 1); // 0..maxB (mostly >=1)
    final safeB = (b == 0 && _rng.nextInt(4) != 0 && maxB >= 1) ? 1 + _rng.nextInt(maxB) : b;
    final sum = a + safeB;
    final item = _randomItem();
    return MathQuestion(
      topic: TopicType.arithmetic,
      kind: QuestionKind.arithmetic,
      promptText: 'Tính kết quả phép cộng',
      spokenText: '$a cộng $safeB bằng mấy?',
      itemKind: item,
      leftCount: a,
      rightCount: safeB,
      operatorSymbol: '+',
      choices: _numericChoices(sum, minValue: 0, maxValue: 10),
      correctChoiceId: '$sum',
      hasVisualHintToggle: true,
      hintText: 'Gộp $a ${spaceItemPluralVi(item)} và $safeB ${spaceItemPluralVi(item)} rồi đếm tất cả!',
      explanationText: '$a + $safeB = $sum',
    );
  }

  MathQuestion _subtractionQuestion() {
    // Subtraction strictly within 10, result >= 0
    final a = 2 + _rng.nextInt(9); // 2..10
    final b = 1 + _rng.nextInt(a); // 1..a
    final diff = a - b;
    final item = _randomItem();
    return MathQuestion(
      topic: TopicType.arithmetic,
      kind: QuestionKind.arithmetic,
      promptText: 'Tính kết quả phép trừ',
      spokenText: '$a trừ $b bằng mấy?',
      itemKind: item,
      leftCount: a,
      rightCount: b,
      operatorSymbol: '-',
      showMinusCrossed: true,
      choices: _numericChoices(diff, minValue: 0, maxValue: 10),
      correctChoiceId: '$diff',
      hasVisualHintToggle: true,
      hintText: 'Có $a ${spaceItemPluralVi(item)}, gạch bỏ $b hình rồi đếm số còn lại!',
      explanationText: '$a - $b = $diff',
    );
  }

  MathQuestion _missingOperandQuestion() {
    final total = 3 + _rng.nextInt(8); // 3..10
    final left = 1 + _rng.nextInt(total - 1);
    final missing = total - left;
    return MathQuestion(
      topic: TopicType.arithmetic,
      kind: QuestionKind.missingOperand,
      promptText: 'Tìm số còn thiếu nhé!',
      spokenText: '$left cộng mấy bằng $total?',
      equationPreview: '$left + ? = $total',
      itemKind: _randomItem(),
      leftCount: left,
      rightCount: missing,
      operatorSymbol: '+',
      choices: _numericChoices(missing, minValue: 1, maxValue: 9),
      correctChoiceId: '$missing',
      hasVisualHintToggle: true,
      hintText: 'Đếm thêm từ $left đến $total xem cần thêm mấy bước!',
      explanationText: 'Vì $left + $missing = $total nên số cần tìm là $missing.',
    );
  }

  MathQuestion _identifyShapeQuestion() {
    final shape = _allShapes[_rng.nextInt(_allShapes.length)];
    final color = _shapeColors[_rng.nextInt(_shapeColors.length)];
    final choices = _allShapes
        .map((s) => ChoiceOption(id: s.name, label: shapeNameVi(s)))
        .toList()
      ..shuffle(_rng);
    return MathQuestion(
      topic: TopicType.geometry,
      kind: QuestionKind.identifyShape,
      promptText: 'Đây là hình gì?',
      spokenText: 'Bé hãy cho biết đây là hình gì?',
      shapeKind: shape,
      shapeColor: color,
      choices: choices,
      correctChoiceId: shape.name,
      explanationText: 'Đây là ${shapeNameVi(shape)}.',
    );
  }

  MathQuestion _shapeRealObjectQuestion() {
    const items = [
      (name: 'Mặt trời & bánh xe', shape: ShapeKind.circle),
      (name: 'Đồng hồ treo tường tròn', shape: ShapeKind.circle),
      (name: 'Khăn tay & viên gạch vuông', shape: ShapeKind.square),
      (name: 'Cửa sổ hình vuông trên tàu', shape: ShapeKind.square),
      (name: 'Cánh mũi tên lửa', shape: ShapeKind.triangle),
      (name: 'Miếng bánh pizza & lá cờ tam giác', shape: ShapeKind.triangle),
      (name: 'Quyển vở & cánh cửa', shape: ShapeKind.rectangle),
      (name: 'Bảng lớp học & chiếc điện thoại', shape: ShapeKind.rectangle),
    ];
    final pick = items[_rng.nextInt(items.length)];
    final choices = _allShapes
        .map((s) => ChoiceOption(id: s.name, label: shapeNameVi(s)))
        .toList()
      ..shuffle(_rng);
    return MathQuestion(
      topic: TopicType.geometry,
      kind: QuestionKind.shapeRealObject,
      promptText: '"${pick.name}" có dạng hình gì?',
      spokenText: '${pick.name} có dạng hình gì?',
      shapeKind: pick.shape,
      realObjectName: pick.name,
      shapeColor: _shapeColors[_rng.nextInt(_shapeColors.length)],
      choices: choices,
      correctChoiceId: pick.shape.name,
      explanationText: '${pick.name} có dạng ${shapeNameVi(pick.shape).toLowerCase()}.',
    );
  }

  MathQuestion _shapeEdgesQuestion() {
    const facts = [
      (shape: ShapeKind.circle, edges: 0, note: 'Hình tròn lăn được, không có cạnh thẳng.'),
      (shape: ShapeKind.triangle, edges: 3, note: 'Hình tam giác có 3 cạnh và 3 góc.'),
      (shape: ShapeKind.square, edges: 4, note: 'Hình vuông có 4 cạnh bằng nhau.'),
      (shape: ShapeKind.rectangle, edges: 4, note: 'Hình chữ nhật có 4 cạnh thẳng.'),
    ];
    final pick = facts[_rng.nextInt(facts.length)];
    return MathQuestion(
      topic: TopicType.geometry,
      kind: QuestionKind.shapeEdges,
      promptText: '${shapeNameVi(pick.shape)} có mấy cạnh thẳng?',
      spokenText: '${shapeNameVi(pick.shape)} có mấy cạnh thẳng?',
      shapeKind: pick.shape,
      shapeColor: _shapeColors[_rng.nextInt(_shapeColors.length)],
      choices: const [
        ChoiceOption(id: '0', label: '0 cạnh'),
        ChoiceOption(id: '3', label: '3 cạnh'),
        ChoiceOption(id: '4', label: '4 cạnh'),
        ChoiceOption(id: '5', label: '5 cạnh'),
      ],
      correctChoiceId: '${pick.edges}',
      explanationText: pick.note,
    );
  }

  MathQuestion _readClockQuestion() {
    final hour = 1 + _rng.nextInt(12); // 1..12
    return MathQuestion(
      topic: TopicType.clock,
      kind: QuestionKind.readClock,
      promptText: 'Đồng hồ đang chỉ mấy giờ?',
      spokenText: 'Bé xem kim ngắn và kim dài. Đồng hồ đang chỉ mấy giờ?',
      clockHour: hour,
      choices: _numericChoices(hour, minValue: 1, maxValue: 12, suffix: ' giờ'),
      correctChoiceId: '$hour',
      hintText: 'Kim dài chỉ số 12 là giờ đúng. Xem kim ngắn chỉ số mấy nhé!',
      explanationText: 'Kim ngắn chỉ số $hour, kim dài chỉ số 12 nên là $hour giờ.',
    );
  }

  MathQuestion _pickClockQuestion() {
    final hour = 1 + _rng.nextInt(12);
    final values = <int>{hour};
    final offsets = [-4, -3, -2, -1, 1, 2, 3, 4]..shuffle(_rng);
    for (final d in offsets) {
      if (values.length >= 4) break;
      final wrapped = ((hour - 1 + d) % 12 + 12) % 12 + 1;
      values.add(wrapped);
    }
    final list = values.toList()..shuffle(_rng);
    return MathQuestion(
      topic: TopicType.clock,
      kind: QuestionKind.pickClock,
      promptText: 'Chọn đồng hồ chỉ $hour giờ',
      spokenText: 'Bé hãy chọn chiếc đồng hồ chỉ $hour giờ đúng.',
      clockHour: hour,
      choices: list
          .map((h) => ChoiceOption(id: '$h', label: '$h giờ', clockHour: h))
          .toList(),
      correctChoiceId: '$hour',
      hintText: 'Tìm đồng hồ có kim ngắn chỉ đúng số $hour nhé!',
      explanationText: 'Đồng hồ có kim ngắn chỉ số $hour là $hour giờ.',
    );
  }

  MathQuestion _wordProblemQuestion() {
    final isAdd = _rng.nextBool();
    if (isAdd) {
      final a = 2 + _rng.nextInt(6); // 2..7
      final b = 1 + _rng.nextInt(10 - a); // 1..(10-a)
      final total = a + b;
      final templates = [
        (
          item: SpaceItemKind.star,
          text: 'Bi-Bo nhặt được $a ngôi sao. Bạn tặng thêm $b ngôi sao nữa. Hỏi Bi-Bo có tất cả mấy ngôi sao?',
          unit: 'ngôi sao',
        ),
        (
          item: SpaceItemKind.rocket,
          text: 'Ở trạm có $a tên lửa đang đỗ, thêm $b tên lửa vừa hạ cánh. Hỏi có tất cả mấy tên lửa?',
          unit: 'tên lửa',
        ),
        (
          item: SpaceItemKind.crystal,
          text: 'Trong giỏ có $a viên pha lê. Robot bỏ thêm $b viên nữa. Hỏi trong giỏ có mấy viên pha lê?',
          unit: 'viên pha lê',
        ),
        (
          item: SpaceItemKind.flower,
          text: 'Khu vườn mặt trăng có $a bông hoa, nở thêm $b bông hoa mới. Hỏi có tất cả mấy bông hoa?',
          unit: 'bông hoa',
        ),
        (
          item: SpaceItemKind.planet,
          text: 'Bên trái có $a hành tinh, bên phải có $b hành tinh. Hỏi tất cả có mấy hành tinh?',
          unit: 'hành tinh',
        ),
      ];
      final t = templates[_rng.nextInt(templates.length)];
      return MathQuestion(
        topic: TopicType.wordProblem,
        kind: QuestionKind.wordProblem,
        promptText: t.text,
        spokenText: t.text,
        itemKind: t.item,
        leftCount: a,
        rightCount: b,
        operatorSymbol: '+',
        choices: _numericChoices(total, minValue: 1, maxValue: 10),
        correctChoiceId: '$total',
        hintText: 'Thêm vào là làm phép cộng: $a + $b = ?',
        explanationText: '$a + $b = $total ${t.unit}.',
      );
    } else {
      final a = 4 + _rng.nextInt(7); // 4..10
      final b = 1 + _rng.nextInt(a - 1); // 1..a-1
      final left = a - b;
      final templates = [
        (
          item: SpaceItemKind.robot,
          text: 'Có $a chú robot đang chơi, $b chú bay về trạm nghỉ. Hỏi còn lại mấy chú robot?',
          unit: 'chú robot',
        ),
        (
          item: SpaceItemKind.ufo,
          text: 'Trên trời có $a đĩa bay, $b chiếc bay đi mất. Hỏi còn lại mấy đĩa bay?',
          unit: 'đĩa bay',
        ),
        (
          item: SpaceItemKind.crystal,
          text: 'Phi thuyền có $a viên pha lê. Bi-Bo đã dùng $b viên làm năng lượng. Hỏi còn lại mấy viên?',
          unit: 'viên pha lê',
        ),
        (
          item: SpaceItemKind.star,
          text: 'Bé vẽ được $a ngôi sao, tặng cho bạn $b ngôi sao. Hỏi bé còn lại mấy ngôi sao?',
          unit: 'ngôi sao',
        ),
        (
          item: SpaceItemKind.moon,
          text: 'Trên bảng có $a hình mặt trăng, xoá bớt $b hình. Hỏi còn lại mấy hình mặt trăng?',
          unit: 'hình mặt trăng',
        ),
      ];
      final t = templates[_rng.nextInt(templates.length)];
      return MathQuestion(
        topic: TopicType.wordProblem,
        kind: QuestionKind.wordProblem,
        promptText: t.text,
        spokenText: t.text,
        itemKind: t.item,
        leftCount: a,
        rightCount: b,
        operatorSymbol: '-',
        showMinusCrossed: true,
        choices: _numericChoices(left, minValue: 0, maxValue: 10),
        correctChoiceId: '$left',
        hintText: 'Bay đi / dùng mất là làm phép trừ: $a - $b = ?',
        explanationText: '$a - $b = $left ${t.unit}.',
      );
    }
  }
}
