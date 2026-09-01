import 'package:cerebro/utils/weekday_letter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Portuguese weekday letters are S T Q Q S S D', () {
    final monday = DateTime(2026, 8, 24);
    expect(monday.weekday, DateTime.monday);
    expect(weekdayLetter(monday, languageCode: 'pt'), 'S');
    expect(weekdayLetter(DateTime(2026, 8, 25), languageCode: 'pt'), 'T');
    expect(weekdayLetter(DateTime(2026, 8, 26), languageCode: 'pt'), 'Q');
    expect(weekdayLetter(DateTime(2026, 8, 27), languageCode: 'pt'), 'Q');
    expect(weekdayLetter(DateTime(2026, 8, 28), languageCode: 'pt'), 'S');
    expect(weekdayLetter(DateTime(2026, 8, 29), languageCode: 'pt'), 'S');
    expect(weekdayLetter(DateTime(2026, 8, 30), languageCode: 'pt'), 'D');
  });
}
