class ChartDayValue {
  const ChartDayValue({required this.day, required this.value});

  final DateTime day;
  final double value;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ChartDayValue && day == other.day && value == other.value;
  }

  @override
  int get hashCode => Object.hash(day, value);
}
