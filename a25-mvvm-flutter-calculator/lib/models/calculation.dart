class Calculation {
  final String expression;
  final double result;
  final DateTime timestamp;

  Calculation({
    required this.expression,
    required this.result,
    required this.timestamp,
  });

  @override
  String toString() {
    return '$expression = $result';
  }
}
