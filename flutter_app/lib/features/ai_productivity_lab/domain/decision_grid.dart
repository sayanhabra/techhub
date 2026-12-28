import 'productivity.dart';

const perOption = {
  'advantages',
  'risks',
  'pros',
  'cons',
  'short_term',
  'long_term',
};
const quadrants = {'strengths', 'weaknesses', 'opportunities', 'threats'};

class DecisionGrid {
  DecisionGrid();
  final names = <String>['', ''];
  final criteria = <String>[''];
  final weights = <int>[1];
  final scores = <List<int?>>[
    [null],
    [null],
  ];

  DecisionGrid.fromJson(Json data) {
    names.replaceRange(
      0,
      names.length,
      List<String>.from(data['alternatives'] as List),
    );
    criteria.replaceRange(
      0,
      criteria.length,
      List<String>.from(data['criteria'] as List),
    );
    weights.replaceRange(
      0,
      weights.length,
      List<int>.from(data['weights'] as List),
    );
    scores.replaceRange(
      0,
      scores.length,
      (data['scores'] as List).map((r) => List<int?>.from(r as List)),
    );
    if (!valid(names, 2, 6) ||
        !valid(criteria, 1, 8) ||
        weights.length != criteria.length ||
        weights.any((w) => w < 1 || w > 100) ||
        scores.length != names.length ||
        scores.any(
          (row) =>
              row.length != criteria.length ||
              row.any((s) => s != null && (s < 0 || s > 10)),
        )) {
      throw const FormatException();
    }
  }
  static bool valid(List<String> labels, int min, int max) =>
      labels.length >= min &&
      labels.length <= max &&
      labels.every((s) => s.trim().isNotEmpty && s.runes.length <= 80) &&
      labels.map((s) => s.trim().toLowerCase()).toSet().length == labels.length;

  double? mean(int row) {
    if (scores[row].contains(null)) return null;
    var sum = 0, total = 0;
    for (final (i, w) in weights.indexed) {
      sum += w * scores[row][i]!;
      total += w;
    }
    return sum / total;
  }

  String display(int row) => mean(row)?.toStringAsFixed(2) ?? '—';

  void resize(bool options, bool add) {
    if (options) {
      if (add) {
        names.add('');
        scores.add(List<int?>.filled(criteria.length, null, growable: true));
      } else {
        names.removeLast();
        scores.removeLast();
      }
    } else if (add) {
      criteria.add('');
      weights.add(1);
      for (final row in scores) {
        row.add(null);
      }
    } else {
      criteria.removeLast();
      weights.removeLast();
      for (final row in scores) {
        row.removeLast();
      }
    }
  }

  Json inputs(bool matrix) => {
    'alternatives': names.map((s) => s.trim()).toList(),
    if (matrix) ...{
      'criteria': criteria.map((s) => s.trim()).toList(),
      'weights': [...weights],
      'scores': [
        for (final row in scores) [...row],
      ],
    },
  };
  Json snapshot() => {
    ...inputs(true),
    'totals': [for (var i = 0; i < names.length; i++) mean(i)],
  };
}

void checkDecision(ProductivityTool tool, Json data, List<String> keys) {
  final options =
      tool == ProductivityTool.decisionMatrix ||
      tool == ProductivityTool.prosConsAnalyzer;
  final names = options
      ? List<String>.from(data['alternatives'] as List)
      : <String>[];
  if (options && !DecisionGrid.valid(names, 2, 6)) {
    throw const FormatException();
  }
  if (tool == ProductivityTool.decisionMatrix) DecisionGrid.fromJson(data);
  if (tool == ProductivityTool.rootCauseAnalyzer && data['facts'] is! String) {
    throw const FormatException();
  }
  for (final key in keys) {
    final value = data[key];
    final items = value is List ? List<String>.from(value) : [value as String];
    if (items.any((v) => v.trim().isEmpty) ||
        items.length > 12 ||
        (items.isEmpty && !quadrants.contains(key)) ||
        (key == 'whys' && items.length != 5) ||
        (perOption.contains(key) && items.length != names.length) ||
        (quadrants.contains(key) &&
            (data['supplied'] as Json)[key] is! String)) {
      throw const FormatException();
    }
  }
}
