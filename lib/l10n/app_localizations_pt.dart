// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Cerebro';

  @override
  String themeTooltip(String mode) {
    return 'Tema: $mode';
  }

  @override
  String get themeModeSystem => 'sistema';

  @override
  String get themeModeLight => 'claro';

  @override
  String get themeModeDark => 'escuro';

  @override
  String get nightModeTooltip => 'Modo noturno';

  @override
  String get languageTooltip => 'Idioma';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguesePortugal => 'Português (Portugal)';

  @override
  String get feeding => 'Alimentação';

  @override
  String get sleep => 'Sono';

  @override
  String get diaper => 'Fralda';

  @override
  String get weight => 'Peso';

  @override
  String get water => 'Água';

  @override
  String get todaysHistory => 'Histórico de hoje';

  @override
  String get statistics => 'Estatísticas';

  @override
  String get today => 'Hoje';

  @override
  String get nothingLoggedYet => 'Ainda não há registos hoje';

  @override
  String get feedings => 'Alimentações';

  @override
  String get diapers => 'Fraldas';

  @override
  String get baby => 'Bebé';

  @override
  String milliliters(int ml) {
    return '$ml ml';
  }

  @override
  String kilograms(String kg) {
    return '$kg kg';
  }

  @override
  String get kind => 'Tipo';

  @override
  String get breast => 'Peito';

  @override
  String get bottle => 'Biberão';

  @override
  String get side => 'Lado';

  @override
  String get left => 'Esquerdo';

  @override
  String get right => 'Direito';

  @override
  String get both => 'Ambos';

  @override
  String get duration => 'Duração';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get minusFiveMin => '−5 min';

  @override
  String get plusFiveMin => '+5 min';

  @override
  String get amountMl => 'Quantidade (ml)';

  @override
  String get amountMlOptional => 'Quantidade (ml, opcional)';

  @override
  String get hintMl => 'ml';

  @override
  String get notes => 'Notas';

  @override
  String get optional => 'Opcional';

  @override
  String get save => 'Guardar';

  @override
  String get errorAmountMl => 'Introduza uma quantidade superior a 0 ml';

  @override
  String inProgressSince(String time) {
    return 'Em curso desde $time';
  }

  @override
  String get endNow => 'Terminar agora';

  @override
  String get startNow => 'Começar agora';

  @override
  String get logCompletedSleep => 'Registar um sono concluído';

  @override
  String get start => 'Início';

  @override
  String get end => 'Fim';

  @override
  String get now => 'Agora';

  @override
  String get minusFifteenMin => '−15 min';

  @override
  String get minusThirtyMin => '−30 min';

  @override
  String get minusOneHour => '−1 h';

  @override
  String get qualityOptional => 'Qualidade (opcional)';

  @override
  String get errorEndAfterStart => 'O fim tem de ser depois do início';

  @override
  String get tapToSaveNow => 'Toque para guardar agora';

  @override
  String get wet => 'Molhada';

  @override
  String get dirty => 'Suja';

  @override
  String get wetAndDirty => 'Molhada e suja';

  @override
  String get subject => 'Pessoa';

  @override
  String get mother => 'Mãe';

  @override
  String get weightKg => 'Peso (kg)';

  @override
  String get hintKg => 'kg';

  @override
  String get date => 'Data';

  @override
  String get yesterday => 'Ontem';

  @override
  String get errorWeightKg => 'Introduza um peso em kg';

  @override
  String get quickAdd => 'Adicionar rápido';

  @override
  String get customAmountMl => 'Quantidade personalizada (ml)';

  @override
  String get history => 'Histórico';

  @override
  String get noEntriesToday => 'Ainda não há registos hoje.';

  @override
  String inProgressDuration(String duration) {
    return 'Em curso · $duration';
  }

  @override
  String weightSubjectValue(String subject, String kg) {
    return '$subject $kg kg';
  }

  @override
  String get stats => 'Estatísticas';

  @override
  String get dailyTotals => 'Totais do dia';

  @override
  String get averagesSevenDays => 'Médias (7 dias)';

  @override
  String get averageSleepDuration => 'Duração média do sono';

  @override
  String get averageFeedingInterval => 'Intervalo médio entre alimentações';

  @override
  String get needTwoBabyWeights =>
      'São necessários pelo menos dois registos de peso do bebé.';

  @override
  String get overallGain => 'Ganho total';

  @override
  String get weeklyGain => 'Ganho semanal';

  @override
  String get lastIntervalGain => 'Ganho no último intervalo';

  @override
  String gramsPerDay(String grams) {
    return '$grams g/dia';
  }

  @override
  String get noBabyWeightChart => 'Sem dados de peso do bebé para o gráfico.';

  @override
  String get emDash => '—';

  @override
  String get tabHome => 'Início';

  @override
  String get tabHistory => 'Histórico';

  @override
  String get tabStats => 'Estatísticas';

  @override
  String get tabNotes => 'Notas';

  @override
  String get addNote => 'Adicionar nota';

  @override
  String get noNotesToday => 'Sem notas hoje';

  @override
  String get noteHint => 'Escreva uma nota';

  @override
  String get linkTo => 'Associar a';

  @override
  String get lastFeeding => 'Última alimentação';

  @override
  String get lastSleep => 'Último sono';

  @override
  String get noneLink => 'Nenhum';

  @override
  String get saveNote => 'Guardar nota';

  @override
  String get daily => 'Diário';

  @override
  String get weekly => 'Semanal';

  @override
  String get monthly => 'Mensal';

  @override
  String get periodTotals => 'Totais do período';

  @override
  String get periodAverages => 'Médias do período';

  @override
  String get medianFeedingInterval => 'Intervalo mediano entre alimentações';

  @override
  String gramsPerWeek(String grams) {
    return '$grams g/semana';
  }

  @override
  String get trendLabel => 'Tendência';

  @override
  String get trendRising => 'A subir';

  @override
  String get trendFalling => 'A descer';

  @override
  String get trendStable => 'Estável';

  @override
  String get trendUnknown => 'Desconhecida';

  @override
  String get motherWeight => 'Peso da mãe';

  @override
  String motherDelta(String kg) {
    return '$kg kg';
  }

  @override
  String get sleepHoursChart => 'Horas de sono';

  @override
  String get feedingCountChart => 'Número de alimentações';

  @override
  String get babyWeightChart => 'Peso do bebé';

  @override
  String get motherWeightChart => 'Peso da mãe';

  @override
  String get nextFeeding => 'Próxima alimentação';

  @override
  String get nextSleep => 'Próximo sono';

  @override
  String usuallyIn(String duration) {
    return 'Normalmente daqui a ~$duration';
  }

  @override
  String roughlyIn(String duration) {
    return 'Aproximadamente daqui a ~$duration';
  }

  @override
  String get notEnoughData => 'Dados insuficientes';

  @override
  String get emptyHistoryHint =>
      'Nada registado hoje. Use os botões de Início para adicionar um registo.';

  @override
  String get emptyStatsHint => 'Dados insuficientes para este período.';

  @override
  String get emptyNotesHint => 'Sem notas neste dia.';

  @override
  String get emptyChartHint => 'Sem dados para o gráfico.';

  @override
  String get notesTitle => 'Notas';

  @override
  String get noteDate => 'Data';

  @override
  String get overdueNow => 'Em atraso agora';

  @override
  String get errorNoteEmpty => 'Introduza uma nota';

  @override
  String get edit => 'Editar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get time => 'Hora';

  @override
  String get editEntry => 'Editar registo';

  @override
  String get dateAndTime => 'Data e hora';

  @override
  String get health => 'Saúde';

  @override
  String get symptom => 'Sintoma';

  @override
  String get medication => 'Medicamento';

  @override
  String get symptoms => 'Sintomas';

  @override
  String get medications => 'Medicamentos';

  @override
  String get fever => 'Febre';

  @override
  String get colic => 'Cólica';

  @override
  String get otherSymptom => 'Outro';

  @override
  String get temperatureC => 'Temperatura (°C)';

  @override
  String get dose => 'Dose';

  @override
  String get unitMl => 'ml';

  @override
  String get unitMg => 'mg';

  @override
  String get unitDrops => 'gotas';

  @override
  String get reason => 'Motivo';

  @override
  String get nextDoseOptional => 'Próxima dose (opcional)';

  @override
  String get addSymptom => 'Adicionar sintoma';

  @override
  String get addMedication => 'Adicionar medicamento';

  @override
  String hoursSinceLastFeeding(String hours) {
    return 'Passaram $hours desde a última alimentação';
  }

  @override
  String get timeToWeighBaby => 'Hora de pesar o bebé';

  @override
  String get medicationDue => 'Medicamento devido';

  @override
  String get dismiss => 'Dispensar';

  @override
  String get snooze => 'Adiar';

  @override
  String get snoozeThirtyMin => 'Adiar 30 min';

  @override
  String get reminders => 'Lembretes';

  @override
  String get reminderSettings => 'Definições de lembretes';

  @override
  String get feedingReminder => 'Lembrete de alimentação';

  @override
  String get feedingReminderHours => 'Lembrete de alimentação após (horas)';

  @override
  String get weighReminder => 'Lembrete de peso';

  @override
  String get weighReminderDays => 'Lembrete de peso após (dias)';

  @override
  String get enableNotifications => 'Notificações locais';

  @override
  String get quietHours => 'Horas de silêncio (22:00–07:00)';

  @override
  String aroundTime(String time) {
    return 'Por volta das $time';
  }

  @override
  String get emptyHealthHint => 'Sem sintomas nem medicamentos neste dia.';

  @override
  String get delete => 'Eliminar';

  @override
  String get confirmDelete => 'Eliminar este registo?';

  @override
  String get errorMedicationName => 'Introduza o nome do medicamento';

  @override
  String get errorDose => 'Introduza uma dose superior a 0';

  @override
  String get errorTemperature => 'Introduza uma temperatura';

  @override
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String daysValue(String days) {
    return '$days dias';
  }

  @override
  String get medicationName => 'Nome';

  @override
  String get unit => 'Unidade';

  @override
  String get setNextDose => 'Definir próxima dose';

  @override
  String get clearNextDose => 'Limpar próxima dose';
}

/// The translations for Portuguese, as used in Portugal (`pt_PT`).
class AppLocalizationsPtPt extends AppLocalizationsPt {
  AppLocalizationsPtPt() : super('pt_PT');

  @override
  String get appTitle => 'Cerebro';

  @override
  String themeTooltip(String mode) {
    return 'Tema: $mode';
  }

  @override
  String get themeModeSystem => 'sistema';

  @override
  String get themeModeLight => 'claro';

  @override
  String get themeModeDark => 'escuro';

  @override
  String get nightModeTooltip => 'Modo noturno';

  @override
  String get languageTooltip => 'Idioma';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguesePortugal => 'Português (Portugal)';

  @override
  String get feeding => 'Alimentação';

  @override
  String get sleep => 'Sono';

  @override
  String get diaper => 'Fralda';

  @override
  String get weight => 'Peso';

  @override
  String get water => 'Água';

  @override
  String get todaysHistory => 'Histórico de hoje';

  @override
  String get statistics => 'Estatísticas';

  @override
  String get today => 'Hoje';

  @override
  String get nothingLoggedYet => 'Ainda não há registos hoje';

  @override
  String get feedings => 'Alimentações';

  @override
  String get diapers => 'Fraldas';

  @override
  String get baby => 'Bebé';

  @override
  String milliliters(int ml) {
    return '$ml ml';
  }

  @override
  String kilograms(String kg) {
    return '$kg kg';
  }

  @override
  String get kind => 'Tipo';

  @override
  String get breast => 'Peito';

  @override
  String get bottle => 'Biberão';

  @override
  String get side => 'Lado';

  @override
  String get left => 'Esquerdo';

  @override
  String get right => 'Direito';

  @override
  String get both => 'Ambos';

  @override
  String get duration => 'Duração';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get minusFiveMin => '−5 min';

  @override
  String get plusFiveMin => '+5 min';

  @override
  String get amountMl => 'Quantidade (ml)';

  @override
  String get amountMlOptional => 'Quantidade (ml, opcional)';

  @override
  String get hintMl => 'ml';

  @override
  String get notes => 'Notas';

  @override
  String get optional => 'Opcional';

  @override
  String get save => 'Guardar';

  @override
  String get errorAmountMl => 'Introduza uma quantidade superior a 0 ml';

  @override
  String inProgressSince(String time) {
    return 'Em curso desde $time';
  }

  @override
  String get endNow => 'Terminar agora';

  @override
  String get startNow => 'Começar agora';

  @override
  String get logCompletedSleep => 'Registar um sono concluído';

  @override
  String get start => 'Início';

  @override
  String get end => 'Fim';

  @override
  String get now => 'Agora';

  @override
  String get minusFifteenMin => '−15 min';

  @override
  String get minusThirtyMin => '−30 min';

  @override
  String get minusOneHour => '−1 h';

  @override
  String get qualityOptional => 'Qualidade (opcional)';

  @override
  String get errorEndAfterStart => 'O fim tem de ser depois do início';

  @override
  String get tapToSaveNow => 'Toque para guardar agora';

  @override
  String get wet => 'Molhada';

  @override
  String get dirty => 'Suja';

  @override
  String get wetAndDirty => 'Molhada e suja';

  @override
  String get subject => 'Pessoa';

  @override
  String get mother => 'Mãe';

  @override
  String get weightKg => 'Peso (kg)';

  @override
  String get hintKg => 'kg';

  @override
  String get date => 'Data';

  @override
  String get yesterday => 'Ontem';

  @override
  String get errorWeightKg => 'Introduza um peso em kg';

  @override
  String get quickAdd => 'Adicionar rápido';

  @override
  String get customAmountMl => 'Quantidade personalizada (ml)';

  @override
  String get history => 'Histórico';

  @override
  String get noEntriesToday => 'Ainda não há registos hoje.';

  @override
  String inProgressDuration(String duration) {
    return 'Em curso · $duration';
  }

  @override
  String weightSubjectValue(String subject, String kg) {
    return '$subject $kg kg';
  }

  @override
  String get stats => 'Estatísticas';

  @override
  String get dailyTotals => 'Totais do dia';

  @override
  String get averagesSevenDays => 'Médias (7 dias)';

  @override
  String get averageSleepDuration => 'Duração média do sono';

  @override
  String get averageFeedingInterval => 'Intervalo médio entre alimentações';

  @override
  String get needTwoBabyWeights =>
      'São necessários pelo menos dois registos de peso do bebé.';

  @override
  String get overallGain => 'Ganho total';

  @override
  String get weeklyGain => 'Ganho semanal';

  @override
  String get lastIntervalGain => 'Ganho no último intervalo';

  @override
  String gramsPerDay(String grams) {
    return '$grams g/dia';
  }

  @override
  String get noBabyWeightChart => 'Sem dados de peso do bebé para o gráfico.';

  @override
  String get emDash => '—';

  @override
  String get tabHome => 'Início';

  @override
  String get tabHistory => 'Histórico';

  @override
  String get tabStats => 'Estatísticas';

  @override
  String get tabNotes => 'Notas';

  @override
  String get addNote => 'Adicionar nota';

  @override
  String get noNotesToday => 'Sem notas hoje';

  @override
  String get noteHint => 'Escreva uma nota';

  @override
  String get linkTo => 'Associar a';

  @override
  String get lastFeeding => 'Última alimentação';

  @override
  String get lastSleep => 'Último sono';

  @override
  String get noneLink => 'Nenhum';

  @override
  String get saveNote => 'Guardar nota';

  @override
  String get daily => 'Diário';

  @override
  String get weekly => 'Semanal';

  @override
  String get monthly => 'Mensal';

  @override
  String get periodTotals => 'Totais do período';

  @override
  String get periodAverages => 'Médias do período';

  @override
  String get medianFeedingInterval => 'Intervalo mediano entre alimentações';

  @override
  String gramsPerWeek(String grams) {
    return '$grams g/semana';
  }

  @override
  String get trendLabel => 'Tendência';

  @override
  String get trendRising => 'A subir';

  @override
  String get trendFalling => 'A descer';

  @override
  String get trendStable => 'Estável';

  @override
  String get trendUnknown => 'Desconhecida';

  @override
  String get motherWeight => 'Peso da mãe';

  @override
  String motherDelta(String kg) {
    return '$kg kg';
  }

  @override
  String get sleepHoursChart => 'Horas de sono';

  @override
  String get feedingCountChart => 'Número de alimentações';

  @override
  String get babyWeightChart => 'Peso do bebé';

  @override
  String get motherWeightChart => 'Peso da mãe';

  @override
  String get nextFeeding => 'Próxima alimentação';

  @override
  String get nextSleep => 'Próximo sono';

  @override
  String usuallyIn(String duration) {
    return 'Normalmente daqui a ~$duration';
  }

  @override
  String roughlyIn(String duration) {
    return 'Aproximadamente daqui a ~$duration';
  }

  @override
  String get notEnoughData => 'Dados insuficientes';

  @override
  String get emptyHistoryHint =>
      'Nada registado hoje. Use os botões de Início para adicionar um registo.';

  @override
  String get emptyStatsHint => 'Dados insuficientes para este período.';

  @override
  String get emptyNotesHint => 'Sem notas neste dia.';

  @override
  String get emptyChartHint => 'Sem dados para o gráfico.';

  @override
  String get notesTitle => 'Notas';

  @override
  String get noteDate => 'Data';

  @override
  String get overdueNow => 'Em atraso agora';

  @override
  String get errorNoteEmpty => 'Introduza uma nota';

  @override
  String get edit => 'Editar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get time => 'Hora';

  @override
  String get editEntry => 'Editar registo';

  @override
  String get dateAndTime => 'Data e hora';

  @override
  String get health => 'Saúde';

  @override
  String get symptom => 'Sintoma';

  @override
  String get medication => 'Medicamento';

  @override
  String get symptoms => 'Sintomas';

  @override
  String get medications => 'Medicamentos';

  @override
  String get fever => 'Febre';

  @override
  String get colic => 'Cólica';

  @override
  String get otherSymptom => 'Outro';

  @override
  String get temperatureC => 'Temperatura (°C)';

  @override
  String get dose => 'Dose';

  @override
  String get unitMl => 'ml';

  @override
  String get unitMg => 'mg';

  @override
  String get unitDrops => 'gotas';

  @override
  String get reason => 'Motivo';

  @override
  String get nextDoseOptional => 'Próxima dose (opcional)';

  @override
  String get addSymptom => 'Adicionar sintoma';

  @override
  String get addMedication => 'Adicionar medicamento';

  @override
  String hoursSinceLastFeeding(String hours) {
    return 'Passaram $hours desde a última alimentação';
  }

  @override
  String get timeToWeighBaby => 'Hora de pesar o bebé';

  @override
  String get medicationDue => 'Medicamento devido';

  @override
  String get dismiss => 'Dispensar';

  @override
  String get snooze => 'Adiar';

  @override
  String get snoozeThirtyMin => 'Adiar 30 min';

  @override
  String get reminders => 'Lembretes';

  @override
  String get reminderSettings => 'Definições de lembretes';

  @override
  String get feedingReminder => 'Lembrete de alimentação';

  @override
  String get feedingReminderHours => 'Lembrete de alimentação após (horas)';

  @override
  String get weighReminder => 'Lembrete de peso';

  @override
  String get weighReminderDays => 'Lembrete de peso após (dias)';

  @override
  String get enableNotifications => 'Notificações locais';

  @override
  String get quietHours => 'Horas de silêncio (22:00–07:00)';

  @override
  String aroundTime(String time) {
    return 'Por volta das $time';
  }

  @override
  String get emptyHealthHint => 'Sem sintomas nem medicamentos neste dia.';

  @override
  String get delete => 'Eliminar';

  @override
  String get confirmDelete => 'Eliminar este registo?';

  @override
  String get errorMedicationName => 'Introduza o nome do medicamento';

  @override
  String get errorDose => 'Introduza uma dose superior a 0';

  @override
  String get errorTemperature => 'Introduza uma temperatura';

  @override
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String daysValue(String days) {
    return '$days dias';
  }

  @override
  String get medicationName => 'Nome';

  @override
  String get unit => 'Unidade';

  @override
  String get setNextDose => 'Definir próxima dose';

  @override
  String get clearNextDose => 'Limpar próxima dose';
}
