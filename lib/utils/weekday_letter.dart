/// Single weekday letter. Portuguese: S T Q Q S S D (Mon–Sun).
String weekdayLetter(DateTime day, {String languageCode = 'en'}) {
  final index = day.toLocal().weekday - 1;
  if (languageCode == 'pt') {
    const letters = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
    return letters[index];
  }
  const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return letters[index];
}
