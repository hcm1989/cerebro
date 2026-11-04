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
  String get soup => 'Sopa';

  @override
  String get soupHint => 'Exemplo: puré de legumes, 150–180 ml.';

  @override
  String get fruit => 'Fruta';

  @override
  String get fruitApple => 'Maçã';

  @override
  String get fruitPear => 'Pêra';

  @override
  String get fruitBanana => 'Banana';

  @override
  String get fruitHint =>
      'Exemplo: fruta crua ralada, 1–2 peças, depois da sopa.';

  @override
  String fruitPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peças',
      one: '1 peça',
    );
    return '$_temp0';
  }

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
  String get tabMore => 'Mais';

  @override
  String get noteLabel => 'Nota';

  @override
  String get moreSectionBaby => 'Bebé';

  @override
  String get moreSectionMother => 'Mãe';

  @override
  String get moreSectionAccount => 'Conta';

  @override
  String sleepStatusLate(String time) {
    return 'Atrasado · prevista $time';
  }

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
  String get periodDay => 'Dia';

  @override
  String get periodWeek => 'Semana';

  @override
  String get periodMonth => 'Mês';

  @override
  String get tapBarHint => 'Toca numa barra';

  @override
  String get noData => 'Sem dados';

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
  String get sleepChartSubtitle => 'horas por dia';

  @override
  String get feedingChartSubtitle => 'por dia';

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
    return '$hours sem mama';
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
  String get settingsTitle => 'Definições';

  @override
  String get settingsNight => 'Noite';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get notifyAfter => 'Avisar após';

  @override
  String get feedingReminder => 'Lembrete de alimentação';

  @override
  String get feedingReminderHours => 'Lembrete de alimentação após (horas)';

  @override
  String get weighReminder => 'Lembrete de peso';

  @override
  String get weighReminderDays => 'Lembrete de peso após (dias)';

  @override
  String get enableNotifications => 'Notificações no telemóvel';

  @override
  String get monthiversary => 'Mêsversário';

  @override
  String get birthdayReminder => 'Aniversário';

  @override
  String birthdayTitle(String name) {
    return 'Aniversário do $name';
  }

  @override
  String birthdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faz $count anos hoje',
      one: 'Faz 1 ano hoje',
    );
    return '$_temp0';
  }

  @override
  String monthiversaryBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses hoje',
      one: '1 mês hoje',
    );
    return '$name faz $_temp0';
  }

  @override
  String homeBirthday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
    );
    return 'Aniversário — $_temp0';
  }

  @override
  String homeMonthiversary(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses hoje',
      one: '1 mês hoje',
    );
    return '$name faz $_temp0';
  }

  @override
  String nextMonthiversary(String date) {
    return 'Próximo mêsversário $date';
  }

  @override
  String get quietHours => 'Horas de silêncio';

  @override
  String get quietHoursAuto => 'Automático';

  @override
  String get quietHoursManual => 'Manual';

  @override
  String get suppressNightFeedingReminders =>
      'Não lembrar mamadas no sono da noite';

  @override
  String get hiddenFeedingNightWindow => 'Oculto: janela noturna';

  @override
  String get hiddenFeedingNightSleep => 'Oculto: sono da noite';

  @override
  String get hiddenFeedingSnoozed => 'Oculto: adiado';

  @override
  String get hiddenFeedingDismissed => 'Oculto: dispensado';

  @override
  String hiddenFeedingLastFeed(String hours) {
    return 'Oculto: última mama há $hours';
  }

  @override
  String currentSleepPattern(String start, String end) {
    return 'Padrão $start–$end';
  }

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

  @override
  String get overdueFeeding => 'Alimentação atrasada';

  @override
  String get overdueSleep => 'Sono atrasado';

  @override
  String inAbout(String duration) {
    return 'Daqui a $duration';
  }

  @override
  String overdueAbout(String duration) {
    return 'Atrasada cerca de $duration';
  }

  @override
  String expectedAtTime(String time) {
    return 'Prevista para as $time';
  }

  @override
  String nextCycleAround(String time) {
    return 'Seguinte ciclo por volta das $time';
  }

  @override
  String get emptyRecordsThisDay => 'Sem registos neste dia';

  @override
  String get selectDay => 'Escolher dia';

  @override
  String get babyProfile => 'Perfil do bebé';

  @override
  String get babyName => 'Nome';

  @override
  String get birthDate => 'Data de nascimento';

  @override
  String get sex => 'Sexo';

  @override
  String get sexUnspecified => 'Não especificado';

  @override
  String get sexMale => 'Rapaz';

  @override
  String get sexFemale => 'Rapariga';

  @override
  String get dueDateOptional => 'Data prevista do parto (opcional)';

  @override
  String get gestationalWeeksOptional =>
      'Semanas de gestação ao nascer (opcional)';

  @override
  String get gestationalWeeksLabel => 'Semanas de gestação';

  @override
  String get dueDateShort => 'Prevista';

  @override
  String get dueDateTapToSet => 'Prevista  ·  tocar para definir';

  @override
  String get setDueDate => 'Definir data prevista';

  @override
  String get clearDueDate => 'Limpar data prevista';

  @override
  String get addBabyProfile => 'Adicionar perfil do bebé';

  @override
  String get addBaby => 'Adicionar bebé';

  @override
  String get stockShared => 'Stock partilhado na família';

  @override
  String get editBabyProfile => 'Editar perfil do bebé';

  @override
  String get errorBirthDateRequired => 'Introduza a data de nascimento';

  @override
  String get errorBirthDateFuture =>
      'A data de nascimento não pode ser no futuro';

  @override
  String get errorGestationalWeeks =>
      'Introduza as semanas de gestação entre 22 e 44';

  @override
  String get ageLabel => 'Idade';

  @override
  String get correctedAgeLabel => 'Idade corrigida';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String weeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String ageJoined(String first, String second) {
    return '$first e $second';
  }

  @override
  String ageBeforeTerm(String age) {
    return 'Antes do termo ($age)';
  }

  @override
  String babyThisPattern(String duration) {
    return 'Padrão deste bebé: $duration';
  }

  @override
  String typicalForAge(String duration) {
    return 'Faixa típica para esta idade: $duration';
  }

  @override
  String typicalDailySleep(String duration) {
    return 'Sono diário típico nesta idade: $duration';
  }

  @override
  String get notMedicalAdvice =>
      'Valores aproximados, não são aconselhamento médico.';

  @override
  String get growthNeedsBirthDate =>
      'Adicione a data de nascimento do bebé para interpretar o crescimento por idade.';

  @override
  String get onboardingBabyHint =>
      'Adicione a data de nascimento do bebé para mostrar a idade e melhorar as estimativas de alimentação e sono.';

  @override
  String get profile => 'Perfil';

  @override
  String get growth => 'Crescimento';

  @override
  String get milestones => 'Marcos';

  @override
  String get vaccines => 'Vacinas';

  @override
  String get appointments => 'Consultas';

  @override
  String get vaccinesAndAppointments => 'Vacinas e consultas';

  @override
  String get height => 'Altura';

  @override
  String centimetres(String cm) {
    return '$cm cm';
  }

  @override
  String get addMilestone => 'Adicionar marco';

  @override
  String get addVaccine => 'Adicionar vacina';

  @override
  String get addAppointment => 'Adicionar consulta';

  @override
  String get markGiven => 'Marcar como dada';

  @override
  String givenOn(String date) {
    return 'Administrada em $date';
  }

  @override
  String get scheduled => 'Agendada';

  @override
  String get upcoming => 'Próximas';

  @override
  String get place => 'Local';

  @override
  String get reminderOn => 'Lembrete';

  @override
  String get reminderTime => 'Hora do lembrete';

  @override
  String get reminderDailyHint => 'Notificação todos os dias a esta hora';

  @override
  String get notificationPermissionDenied =>
      'As notificações estão desativadas. Ative-as nas definições do sistema para receber um lembrete diário.';

  @override
  String get photo => 'Foto';

  @override
  String get takePhoto => 'Câmara';

  @override
  String get pickPhoto => 'Galeria';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get categoryMotor => 'Motor';

  @override
  String get categorySocial => 'Social';

  @override
  String get categoryLanguage => 'Linguagem';

  @override
  String get breakfast => 'Pequeno-almoço';

  @override
  String get lunch => 'Almoço';

  @override
  String get dinner => 'Jantar';

  @override
  String get snack => 'Lanche';

  @override
  String get kcalOptional => 'kcal (opcional)';

  @override
  String dailyKcal(int kcal) {
    return '$kcal kcal hoje';
  }

  @override
  String get percentile => 'Percentil';

  @override
  String get defineBirthDate => 'Defina a data de nascimento';

  @override
  String get emptyMilestones => 'Ainda não há marcos.';

  @override
  String get emptyCare => 'Sem vacinas nem consultas.';

  @override
  String get emptyGrowth => 'Ainda não há medidas de crescimento.';

  @override
  String get emptyMother => 'Sem refeições, água, caminhadas nem sono hoje.';

  @override
  String get latestMilestone => 'Último marco';

  @override
  String get nextCare => 'Próxima vacina ou consulta';

  @override
  String get suggestedMilestoneSmile => 'Primeiro sorriso';

  @override
  String get suggestedMilestoneSit => 'Sentou-se';

  @override
  String get suggestedMilestoneCrawl => 'Gatinhou';

  @override
  String get suggestedMilestoneWalk => 'Andou';

  @override
  String get suggestedMilestoneWord => 'Primeira palavra';

  @override
  String get errorHeight => 'Introduza uma altura superior a 0';

  @override
  String get errorMeal => 'Introduza uma descrição';

  @override
  String get title => 'Título';

  @override
  String get errorTitle => 'Introduza um título';

  @override
  String get errorPhoto => 'Não foi possível guardar a foto';

  @override
  String get errorVaccineName => 'Introduza o nome da vacina';

  @override
  String get errorAppointmentTitle => 'Introduza o título da consulta';

  @override
  String get addMeal => 'Adicionar refeição';

  @override
  String get heightCm => 'Altura (cm)';

  @override
  String get description => 'Descrição';

  @override
  String statTotal(String value) {
    return 'Total: $value';
  }

  @override
  String sleepTimeRange(String start, String end) {
    return '$start–$end';
  }

  @override
  String get dayTotals => 'Totais';

  @override
  String get dayAverages => 'Médias';

  @override
  String get averageFeedingDuration => 'Duração média da alimentação';

  @override
  String get averageFeedingQuantity => 'Quantidade média da alimentação';

  @override
  String get walk => 'Caminhada';

  @override
  String get startWalk => 'Iniciar caminhada';

  @override
  String get continueWalk => 'Continuar caminhada';

  @override
  String get logWalk => 'Registar caminhada';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Retomar';

  @override
  String get finish => 'Terminar';

  @override
  String get discard => 'Descartar';

  @override
  String get distanceKm => 'Distância (km)';

  @override
  String get hintKm => 'km';

  @override
  String kilometers(String km) {
    return '$km km';
  }

  @override
  String get walkSourceGps => 'GPS';

  @override
  String get walkSourceManual => 'Manual';

  @override
  String get trackingActive => 'A gravar';

  @override
  String get trackingPaused => 'Em pausa';

  @override
  String get locationPermissionDenied =>
      'É preciso acesso à localização para medir a caminhada. Pode autorizar nas definições, ou registar a distância à mão.';

  @override
  String get locationDisabled =>
      'Ligue a localização para medir a caminhada, ou registe a distância à mão.';

  @override
  String get enterManually => 'Registar à mão';

  @override
  String get confirmSaveWalk => 'Guardar esta caminhada?';

  @override
  String get walkRecovered =>
      'Recuperámos a caminhada anterior. Retome ou termine-a.';

  @override
  String get walkDraftLost =>
      'Não foi possível recuperar a caminhada anterior.';

  @override
  String get errorDistanceKm => 'Introduza uma distância em km';

  @override
  String todayWalkKm(String km) {
    return '$km km caminhados hoje';
  }

  @override
  String get motherSleep => 'Sono da mãe';

  @override
  String get sleepingNow => 'A dormir';

  @override
  String get woke => 'Acordou';

  @override
  String get wakeUp => 'Acordar';

  @override
  String get logMotherSleep => 'Registar sono';

  @override
  String get qualityBad => 'Má';

  @override
  String get qualityOk => 'Razoável';

  @override
  String get qualityGood => 'Boa';

  @override
  String lastNightSleep(String duration) {
    return 'Noite passada · $duration';
  }

  @override
  String todayMotherSleep(String duration) {
    return 'Hoje · $duration';
  }

  @override
  String typicalBedtime(String time) {
    return 'A mãe costuma deitar-se por volta das $time';
  }

  @override
  String typicalBabyBedtime(String time) {
    return 'Hora típica de deitar ~$time';
  }

  @override
  String get averageMotherSleepDuration => 'Duração média do sono da mãe';

  @override
  String get motherSleepHoursChart => 'Horas de sono da mãe';

  @override
  String get signIn => 'Entrar';

  @override
  String get signUp => 'Criar conta';

  @override
  String get signOut => 'Sair';

  @override
  String get welcomeTitle => 'Bem-vindo ao Cerebro';

  @override
  String get welcomeSubtitle =>
      'Registe alimentação, sono e mais. Entre para partilhar com a família, ou continue só neste dispositivo.';

  @override
  String get continueLocal => 'Continuar sem conta';

  @override
  String get email => 'Email';

  @override
  String get password => 'Palavra-passe';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get alreadyHaveAccount => 'Já tem conta?';

  @override
  String get family => 'Família';

  @override
  String get createFamily => 'Criar família';

  @override
  String get joinFamily => 'Juntar-se à família';

  @override
  String get createFamilyShort => 'Criar';

  @override
  String get joinFamilyShort => 'Juntar-se';

  @override
  String get leaveFamily => 'Sair';

  @override
  String get useStock => 'Usar';

  @override
  String get inviteCode => 'Código de convite';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get members => 'Membros';

  @override
  String get owner => 'Dono';

  @override
  String get removeMember => 'Remover membro';

  @override
  String get youLabel => 'Tu';

  @override
  String get syncSynced => 'Sincronizado';

  @override
  String get syncSyncing => 'A sincronizar...';

  @override
  String get syncOffline => 'Sem rede (local)';

  @override
  String get account => 'Conta';

  @override
  String get displayName => 'Nome a mostrar';

  @override
  String get errorAuth =>
      'Não foi possível entrar. Verifique o email e a palavra-passe.';

  @override
  String get errorInvite => 'Código de convite inválido';

  @override
  String get familyHint =>
      'Crie uma família ou entre com um código de convite para sincronizar com outros cuidadores.';

  @override
  String get familyMember => 'Membro';

  @override
  String get errorNotConfigured =>
      'Supabase não está configurado. Continue só neste dispositivo.';

  @override
  String get errorFamilySignIn =>
      'Entre para criar ou juntar-se a uma família.';

  @override
  String get errorFamilyCreateSignIn => 'Inicie sessão para criar família';

  @override
  String get errorFamilyJoinSignIn =>
      'Inicie sessão para juntar-se a uma família';

  @override
  String get familyNameHint => 'Nome da família';

  @override
  String get confirm => 'Confirmar';

  @override
  String get errorFamilyPermission => 'Só o dono pode remover membros.';

  @override
  String get errorAlreadyInFamily => 'Já tem uma família.';

  @override
  String get errorFamilyUpdate => 'Não foi possível atualizar a família.';

  @override
  String get errorSignOut => 'Não foi possível sair.';

  @override
  String get codeCopied => 'Código copiado.';

  @override
  String get accountLocalHint =>
      'A usar só neste dispositivo. Entre para partilhar com a família.';

  @override
  String get familyAskOwner => 'Peça o código de convite ao dono da família.';

  @override
  String get stock => 'Stock';

  @override
  String get diapersStock => 'Fraldas';

  @override
  String get wipesStock => 'Toalhitas';

  @override
  String get stockLow => 'Stock baixo';

  @override
  String get stockEmpty => 'Ainda não definiu stock';

  @override
  String get setStock => 'Definir stock';

  @override
  String get addPack => '+Pacote';

  @override
  String get adjustStock => 'Ajustar';

  @override
  String get deductFromStock => 'Descontar do stock';

  @override
  String get usedWipes => 'Toalhitas';

  @override
  String get wipesStockAtZero => 'Stock de toalhitas a 0';

  @override
  String get milkStock => 'Leite';

  @override
  String get closedCans => 'Latas fechadas';

  @override
  String get openCan => 'Lata aberta';

  @override
  String get canWeight => 'Peso da lata';

  @override
  String get scoop => 'Colher';

  @override
  String get mlPerScoop => 'ml por colher';

  @override
  String approxPreparedMl(int ml) {
    return '≈ $ml ml';
  }

  @override
  String get formulaStockAtZero => 'Stock de leite a 0';

  @override
  String milkStockCans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count latas',
      one: '1 lata',
    );
    return '$_temp0';
  }

  @override
  String get wipesPerChange => 'Toalhitas por troca';

  @override
  String get packAmount => 'Quantidade da embalagem';

  @override
  String get initialStock => 'Quantidade';

  @override
  String get sleepCues => 'Sinais de sono';

  @override
  String get sleepCuesShort => 'Sinais';

  @override
  String get sleepCueHint => 'Toque num sinal e depois no que se seguiu.';

  @override
  String get cueYawn => 'Bocejo';

  @override
  String get cueEyeRub => 'Olhos';

  @override
  String get cueStare => 'Olhar parado';

  @override
  String get cueFuss => 'Agitação';

  @override
  String get cueArch => 'Arquear as costas';

  @override
  String get cueLateCry => 'Choro tarde';

  @override
  String get followedByLabel => 'Seguiu-se';

  @override
  String get followedBySleep => 'Sono';

  @override
  String get followedByFeeding => 'Alimentação';

  @override
  String get followedByNothing => 'Nada';

  @override
  String typicalCueVsSleep(String cue, String sleep) {
    return 'Sinais típicos: $cue · Início do sono: $sleep';
  }

  @override
  String get errorSleepCueRequired => 'Escolha pelo menos um sinal';

  @override
  String get apagar => 'Apagar';

  @override
  String get confirmApagarRecord => 'Apagar este registo?';

  @override
  String get recordDeleted => 'Registo apagado';

  @override
  String get undo => 'Desfazer';

  @override
  String appVersion(String version, String build) {
    return 'Versão $version ($build)';
  }

  @override
  String get report => 'Relatório';

  @override
  String reportTitle(String date) {
    return 'Relatório · $date';
  }

  @override
  String get todaySummary => 'Resumo de hoje';

  @override
  String get shareReport => 'Partilhar';

  @override
  String get reportEmptyDay => 'Sem registos neste dia.';

  @override
  String reportFeedCount(int count) {
    return '$count mamadas';
  }

  @override
  String reportLastFeed(String time) {
    return 'Última às $time';
  }

  @override
  String reportAvgGap(String duration) {
    return 'Intervalo médio $duration';
  }

  @override
  String reportBedtime(String time) {
    return 'Deitar $time';
  }

  @override
  String reportWake(String time) {
    return 'Acordar $time';
  }

  @override
  String reportWetCount(int count) {
    return '$count molhadas';
  }

  @override
  String reportDirtyCount(int count) {
    return '$count sujas';
  }

  @override
  String reportBothCount(int count) {
    return '$count ambos';
  }

  @override
  String reportWipesUsed(int count) {
    return '$count toalhitas';
  }

  @override
  String reportHealthCount(int count) {
    return '$count';
  }

  @override
  String reportCuesCount(int count) {
    return '$count';
  }

  @override
  String reportNotesCount(int count) {
    return '$count';
  }

  @override
  String reportLessSleep(String delta) {
    return 'Menos sono que ontem ($delta)';
  }

  @override
  String reportMoreSleep(String delta) {
    return 'Mais sono que ontem ($delta)';
  }

  @override
  String get reportMoreFeeds => 'Mais mamadas que ontem';

  @override
  String get reportFewerFeeds => 'Menos mamadas que ontem';

  @override
  String get reportSimilarDay => 'Dia semelhante ao de ontem';

  @override
  String get weeklyReport => 'Relatório semanal';

  @override
  String weeklyReportTitle(String range) {
    return 'Relatório semanal · $range';
  }

  @override
  String get weeklyReportEmpty => 'Ainda não há dados nesta semana';

  @override
  String get weeklyNoWeigh => 'Sem pesagem esta semana';

  @override
  String weeklyAvgPerDay(String value) {
    return 'Média $value por dia';
  }

  @override
  String weeklyWeightDelta(String delta) {
    return '$delta vs semana anterior';
  }

  @override
  String weeklyShortSleep(String when) {
    return 'Sono mais curto $when.';
  }

  @override
  String weeklyMostFeeds(int count, String when) {
    return '$count mamas $when.';
  }

  @override
  String weeklySummaryFallback(int feeds, String sleep) {
    return '$feeds mamadas. $sleep de sono.';
  }

  @override
  String get weeklyWhenMon => 'à segunda';

  @override
  String get weeklyWhenTue => 'à terça';

  @override
  String get weeklyWhenWed => 'à quarta';

  @override
  String get weeklyWhenThu => 'à quinta';

  @override
  String get weeklyWhenFri => 'à sexta';

  @override
  String get weeklyWhenSat => 'no sábado';

  @override
  String get weeklyWhenSun => 'no domingo';

  @override
  String get weeklyReportNotification => 'Relatório da semana';

  @override
  String get historyFilterAll => 'Tudo';

  @override
  String get historyFilterEmpty => 'Sem registos deste tipo neste dia';

  @override
  String sleepOverlapImpossible(String start, String end) {
    return 'Não é possível. Já existe um sono das $start às $end.';
  }

  @override
  String get sleepOverlapEditSleep => 'Editar o sono';

  @override
  String get insideSleep => 'Dentro do sono';

  @override
  String get solids => 'Sólidos';

  @override
  String get solidFood => 'Alimento';

  @override
  String get solidGroup => 'Grupo';

  @override
  String get solidTexture => 'Textura';

  @override
  String get solidReaction => 'Reação';

  @override
  String get solidGroupVegetables => 'Legumes';

  @override
  String get solidGroupFruit => 'Fruta';

  @override
  String get solidGroupCereal => 'Cereais';

  @override
  String get solidGroupProtein => 'Carne/Peixe/Ovo';

  @override
  String get solidGroupYogurt => 'Iogurte';

  @override
  String get solidGroupOther => 'Outro';

  @override
  String get solidTexturePuree => 'Puré';

  @override
  String get solidTextureThicker => 'Mais consistente';

  @override
  String get solidTexturePieces => 'Pedaços';

  @override
  String get solidAmount => 'Quantidade aproximada';

  @override
  String get solidUnitSpoons => 'Colheres';

  @override
  String get solidReactionAccepted => 'Aceitou';

  @override
  String get solidReactionRefused => 'Recusou';

  @override
  String get solidReactionReaction => 'Reação';

  @override
  String get solidTipsTitle => 'Sugestões';

  @override
  String get solidTipStartAge => 'Iniciar aos 6 meses, nunca antes dos 4';

  @override
  String get solidTipNewGroup => 'Intervalo de 2–3 dias entre grupos novos';

  @override
  String get solidTipHoney => 'Evitar mel antes dos 12 meses';

  @override
  String get solidTipAllergens =>
      'Não atrasar alergénicos (ovo, peixe, glúten) para depois dos 7 meses';

  @override
  String get solidDisclaimer =>
      'Valores aproximados, não são aconselhamento médico.';

  @override
  String get errorSolidFood => 'Indique o alimento';

  @override
  String get errorSolidAmount => 'Indique uma quantidade maior que 0';

  @override
  String get creche => 'Creche';

  @override
  String get crecheIntake => 'Nota de entrada';

  @override
  String get crecheLastFeed => 'Última alimentação';

  @override
  String get crecheNightSleepHint => 'Horas ou acordou às';

  @override
  String get crecheMedsAllergies => 'Medicamentos / alergias';

  @override
  String get crecheDayNotesHint => 'tem consulta às 15h';

  @override
  String get crecheLog => 'Registo da creche';

  @override
  String get crecheLeft => 'O que deixo';

  @override
  String get crecheDiapers => 'Fraldas na creche';

  @override
  String get crecheWipes => 'Toalhitas na creche';

  @override
  String get crecheMilk => 'Leite';

  @override
  String get crecheBroughtToday => 'Levei hoje';

  @override
  String get crecheStockEmpty => 'Stock na creche a 0 — levar mais';

  @override
  String get crecheDisclaimer =>
      'Registos partilhados, não substituem comunicação com a creche.';

  @override
  String get crecheMood => 'Humor';

  @override
  String get crecheMoodWell => 'Bem';

  @override
  String get crecheMoodIrritable => 'Irritado';

  @override
  String get crecheMoodSleepy => 'Sonolento';

  @override
  String get crecheActivity => 'Atividade';

  @override
  String get crecheHome => 'Casa';

  @override
  String get crecheSharedFamily => 'Partilhado com a família';

  @override
  String get crecheInviteCaregiver => 'Convide quem cuida na família';

  @override
  String get crecheCans => 'Latas';

  @override
  String get crecheGrams => 'Gramas';

  @override
  String crecheHomeLine(int diapers, int wipes) {
    return 'Creche: $diapers fraldas · $wipes toalhitas';
  }

  @override
  String crecheSummary(int home, int creche) {
    return 'Casa $home · Creche $creche';
  }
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
  String get soup => 'Sopa';

  @override
  String get soupHint => 'Exemplo: puré de legumes, 150–180 ml.';

  @override
  String get fruit => 'Fruta';

  @override
  String get fruitApple => 'Maçã';

  @override
  String get fruitPear => 'Pêra';

  @override
  String get fruitBanana => 'Banana';

  @override
  String get fruitHint =>
      'Exemplo: fruta crua ralada, 1–2 peças, depois da sopa.';

  @override
  String fruitPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peças',
      one: '1 peça',
    );
    return '$_temp0';
  }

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
  String get tabMore => 'Mais';

  @override
  String get noteLabel => 'Nota';

  @override
  String get moreSectionBaby => 'Bebé';

  @override
  String get moreSectionMother => 'Mãe';

  @override
  String get moreSectionAccount => 'Conta';

  @override
  String sleepStatusLate(String time) {
    return 'Atrasado · prevista $time';
  }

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
  String get periodDay => 'Dia';

  @override
  String get periodWeek => 'Semana';

  @override
  String get periodMonth => 'Mês';

  @override
  String get tapBarHint => 'Toca numa barra';

  @override
  String get noData => 'Sem dados';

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
  String get sleepChartSubtitle => 'horas por dia';

  @override
  String get feedingChartSubtitle => 'por dia';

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
    return '$hours sem mama';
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
  String get settingsTitle => 'Definições';

  @override
  String get settingsNight => 'Noite';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get notifyAfter => 'Avisar após';

  @override
  String get feedingReminder => 'Lembrete de alimentação';

  @override
  String get feedingReminderHours => 'Lembrete de alimentação após (horas)';

  @override
  String get weighReminder => 'Lembrete de peso';

  @override
  String get weighReminderDays => 'Lembrete de peso após (dias)';

  @override
  String get enableNotifications => 'Notificações no telemóvel';

  @override
  String get monthiversary => 'Mêsversário';

  @override
  String get birthdayReminder => 'Aniversário';

  @override
  String birthdayTitle(String name) {
    return 'Aniversário do $name';
  }

  @override
  String birthdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faz $count anos hoje',
      one: 'Faz 1 ano hoje',
    );
    return '$_temp0';
  }

  @override
  String monthiversaryBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses hoje',
      one: '1 mês hoje',
    );
    return '$name faz $_temp0';
  }

  @override
  String homeBirthday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
    );
    return 'Aniversário — $_temp0';
  }

  @override
  String homeMonthiversary(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses hoje',
      one: '1 mês hoje',
    );
    return '$name faz $_temp0';
  }

  @override
  String nextMonthiversary(String date) {
    return 'Próximo mêsversário $date';
  }

  @override
  String get quietHours => 'Horas de silêncio';

  @override
  String get quietHoursAuto => 'Automático';

  @override
  String get quietHoursManual => 'Manual';

  @override
  String get suppressNightFeedingReminders =>
      'Não lembrar mamadas no sono da noite';

  @override
  String get hiddenFeedingNightWindow => 'Oculto: janela noturna';

  @override
  String get hiddenFeedingNightSleep => 'Oculto: sono da noite';

  @override
  String get hiddenFeedingSnoozed => 'Oculto: adiado';

  @override
  String get hiddenFeedingDismissed => 'Oculto: dispensado';

  @override
  String hiddenFeedingLastFeed(String hours) {
    return 'Oculto: última mama há $hours';
  }

  @override
  String currentSleepPattern(String start, String end) {
    return 'Padrão $start–$end';
  }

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

  @override
  String get overdueFeeding => 'Alimentação atrasada';

  @override
  String get overdueSleep => 'Sono atrasado';

  @override
  String inAbout(String duration) {
    return 'Daqui a $duration';
  }

  @override
  String overdueAbout(String duration) {
    return 'Atrasada cerca de $duration';
  }

  @override
  String expectedAtTime(String time) {
    return 'Prevista para as $time';
  }

  @override
  String nextCycleAround(String time) {
    return 'Seguinte ciclo por volta das $time';
  }

  @override
  String get emptyRecordsThisDay => 'Sem registos neste dia';

  @override
  String get selectDay => 'Escolher dia';

  @override
  String get babyProfile => 'Perfil do bebé';

  @override
  String get babyName => 'Nome';

  @override
  String get birthDate => 'Data de nascimento';

  @override
  String get sex => 'Sexo';

  @override
  String get sexUnspecified => 'Não especificado';

  @override
  String get sexMale => 'Rapaz';

  @override
  String get sexFemale => 'Rapariga';

  @override
  String get dueDateOptional => 'Data prevista do parto (opcional)';

  @override
  String get gestationalWeeksOptional =>
      'Semanas de gestação ao nascer (opcional)';

  @override
  String get gestationalWeeksLabel => 'Semanas de gestação';

  @override
  String get dueDateShort => 'Prevista';

  @override
  String get dueDateTapToSet => 'Prevista  ·  tocar para definir';

  @override
  String get setDueDate => 'Definir data prevista';

  @override
  String get clearDueDate => 'Limpar data prevista';

  @override
  String get addBabyProfile => 'Adicionar perfil do bebé';

  @override
  String get addBaby => 'Adicionar bebé';

  @override
  String get stockShared => 'Stock partilhado na família';

  @override
  String get editBabyProfile => 'Editar perfil do bebé';

  @override
  String get errorBirthDateRequired => 'Introduza a data de nascimento';

  @override
  String get errorBirthDateFuture =>
      'A data de nascimento não pode ser no futuro';

  @override
  String get errorGestationalWeeks =>
      'Introduza as semanas de gestação entre 22 e 44';

  @override
  String get ageLabel => 'Idade';

  @override
  String get correctedAgeLabel => 'Idade corrigida';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String weeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String ageJoined(String first, String second) {
    return '$first e $second';
  }

  @override
  String ageBeforeTerm(String age) {
    return 'Antes do termo ($age)';
  }

  @override
  String babyThisPattern(String duration) {
    return 'Padrão deste bebé: $duration';
  }

  @override
  String typicalForAge(String duration) {
    return 'Faixa típica para esta idade: $duration';
  }

  @override
  String typicalDailySleep(String duration) {
    return 'Sono diário típico nesta idade: $duration';
  }

  @override
  String get notMedicalAdvice =>
      'Valores aproximados, não são aconselhamento médico.';

  @override
  String get growthNeedsBirthDate =>
      'Adicione a data de nascimento do bebé para interpretar o crescimento por idade.';

  @override
  String get onboardingBabyHint =>
      'Adicione a data de nascimento do bebé para mostrar a idade e melhorar as estimativas de alimentação e sono.';

  @override
  String get profile => 'Perfil';

  @override
  String get growth => 'Crescimento';

  @override
  String get milestones => 'Marcos';

  @override
  String get vaccines => 'Vacinas';

  @override
  String get appointments => 'Consultas';

  @override
  String get vaccinesAndAppointments => 'Vacinas e consultas';

  @override
  String get height => 'Altura';

  @override
  String centimetres(String cm) {
    return '$cm cm';
  }

  @override
  String get addMilestone => 'Adicionar marco';

  @override
  String get addVaccine => 'Adicionar vacina';

  @override
  String get addAppointment => 'Adicionar consulta';

  @override
  String get markGiven => 'Marcar como dada';

  @override
  String givenOn(String date) {
    return 'Administrada em $date';
  }

  @override
  String get scheduled => 'Agendada';

  @override
  String get upcoming => 'Próximas';

  @override
  String get place => 'Local';

  @override
  String get reminderOn => 'Lembrete';

  @override
  String get reminderTime => 'Hora do lembrete';

  @override
  String get reminderDailyHint => 'Notificação todos os dias a esta hora';

  @override
  String get notificationPermissionDenied =>
      'As notificações estão desativadas. Ative-as nas definições do sistema para receber um lembrete diário.';

  @override
  String get photo => 'Foto';

  @override
  String get takePhoto => 'Câmara';

  @override
  String get pickPhoto => 'Galeria';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get categoryMotor => 'Motor';

  @override
  String get categorySocial => 'Social';

  @override
  String get categoryLanguage => 'Linguagem';

  @override
  String get breakfast => 'Pequeno-almoço';

  @override
  String get lunch => 'Almoço';

  @override
  String get dinner => 'Jantar';

  @override
  String get snack => 'Lanche';

  @override
  String get kcalOptional => 'kcal (opcional)';

  @override
  String dailyKcal(int kcal) {
    return '$kcal kcal hoje';
  }

  @override
  String get percentile => 'Percentil';

  @override
  String get defineBirthDate => 'Defina a data de nascimento';

  @override
  String get emptyMilestones => 'Ainda não há marcos.';

  @override
  String get emptyCare => 'Sem vacinas nem consultas.';

  @override
  String get emptyGrowth => 'Ainda não há medidas de crescimento.';

  @override
  String get emptyMother => 'Sem refeições, água, caminhadas nem sono hoje.';

  @override
  String get latestMilestone => 'Último marco';

  @override
  String get nextCare => 'Próxima vacina ou consulta';

  @override
  String get suggestedMilestoneSmile => 'Primeiro sorriso';

  @override
  String get suggestedMilestoneSit => 'Sentou-se';

  @override
  String get suggestedMilestoneCrawl => 'Gatinhou';

  @override
  String get suggestedMilestoneWalk => 'Andou';

  @override
  String get suggestedMilestoneWord => 'Primeira palavra';

  @override
  String get errorHeight => 'Introduza uma altura superior a 0';

  @override
  String get errorMeal => 'Introduza uma descrição';

  @override
  String get title => 'Título';

  @override
  String get errorTitle => 'Introduza um título';

  @override
  String get errorPhoto => 'Não foi possível guardar a foto';

  @override
  String get errorVaccineName => 'Introduza o nome da vacina';

  @override
  String get errorAppointmentTitle => 'Introduza o título da consulta';

  @override
  String get addMeal => 'Adicionar refeição';

  @override
  String get heightCm => 'Altura (cm)';

  @override
  String get description => 'Descrição';

  @override
  String statTotal(String value) {
    return 'Total: $value';
  }

  @override
  String sleepTimeRange(String start, String end) {
    return '$start–$end';
  }

  @override
  String get dayTotals => 'Totais';

  @override
  String get dayAverages => 'Médias';

  @override
  String get averageFeedingDuration => 'Duração média da alimentação';

  @override
  String get averageFeedingQuantity => 'Quantidade média da alimentação';

  @override
  String get walk => 'Caminhada';

  @override
  String get startWalk => 'Iniciar caminhada';

  @override
  String get continueWalk => 'Continuar caminhada';

  @override
  String get logWalk => 'Registar caminhada';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Retomar';

  @override
  String get finish => 'Terminar';

  @override
  String get discard => 'Descartar';

  @override
  String get distanceKm => 'Distância (km)';

  @override
  String get hintKm => 'km';

  @override
  String kilometers(String km) {
    return '$km km';
  }

  @override
  String get walkSourceGps => 'GPS';

  @override
  String get walkSourceManual => 'Manual';

  @override
  String get trackingActive => 'A gravar';

  @override
  String get trackingPaused => 'Em pausa';

  @override
  String get locationPermissionDenied =>
      'É preciso acesso à localização para medir a caminhada. Pode autorizar nas definições, ou registar a distância à mão.';

  @override
  String get locationDisabled =>
      'Ligue a localização para medir a caminhada, ou registe a distância à mão.';

  @override
  String get enterManually => 'Registar à mão';

  @override
  String get confirmSaveWalk => 'Guardar esta caminhada?';

  @override
  String get walkRecovered =>
      'Recuperámos a caminhada anterior. Retome ou termine-a.';

  @override
  String get walkDraftLost =>
      'Não foi possível recuperar a caminhada anterior.';

  @override
  String get errorDistanceKm => 'Introduza uma distância em km';

  @override
  String todayWalkKm(String km) {
    return '$km km caminhados hoje';
  }

  @override
  String get motherSleep => 'Sono da mãe';

  @override
  String get sleepingNow => 'A dormir';

  @override
  String get woke => 'Acordou';

  @override
  String get wakeUp => 'Acordar';

  @override
  String get logMotherSleep => 'Registar sono';

  @override
  String get qualityBad => 'Má';

  @override
  String get qualityOk => 'Razoável';

  @override
  String get qualityGood => 'Boa';

  @override
  String lastNightSleep(String duration) {
    return 'Noite passada · $duration';
  }

  @override
  String todayMotherSleep(String duration) {
    return 'Hoje · $duration';
  }

  @override
  String typicalBedtime(String time) {
    return 'A mãe costuma deitar-se por volta das $time';
  }

  @override
  String typicalBabyBedtime(String time) {
    return 'Hora típica de deitar ~$time';
  }

  @override
  String get averageMotherSleepDuration => 'Duração média do sono da mãe';

  @override
  String get motherSleepHoursChart => 'Horas de sono da mãe';

  @override
  String get signIn => 'Entrar';

  @override
  String get signUp => 'Criar conta';

  @override
  String get signOut => 'Sair';

  @override
  String get welcomeTitle => 'Bem-vindo ao Cerebro';

  @override
  String get welcomeSubtitle =>
      'Registe alimentação, sono e mais. Entre para partilhar com a família, ou continue só neste dispositivo.';

  @override
  String get continueLocal => 'Continuar sem conta';

  @override
  String get email => 'Email';

  @override
  String get password => 'Palavra-passe';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get alreadyHaveAccount => 'Já tem conta?';

  @override
  String get family => 'Família';

  @override
  String get createFamily => 'Criar família';

  @override
  String get joinFamily => 'Juntar-se à família';

  @override
  String get createFamilyShort => 'Criar';

  @override
  String get joinFamilyShort => 'Juntar-se';

  @override
  String get leaveFamily => 'Sair';

  @override
  String get useStock => 'Usar';

  @override
  String get inviteCode => 'Código de convite';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get members => 'Membros';

  @override
  String get owner => 'Dono';

  @override
  String get removeMember => 'Remover membro';

  @override
  String get youLabel => 'Tu';

  @override
  String get syncSynced => 'Sincronizado';

  @override
  String get syncSyncing => 'A sincronizar...';

  @override
  String get syncOffline => 'Sem rede (local)';

  @override
  String get account => 'Conta';

  @override
  String get displayName => 'Nome a mostrar';

  @override
  String get errorAuth =>
      'Não foi possível entrar. Verifique o email e a palavra-passe.';

  @override
  String get errorInvite => 'Código de convite inválido';

  @override
  String get familyHint =>
      'Crie uma família ou entre com um código de convite para sincronizar com outros cuidadores.';

  @override
  String get familyMember => 'Membro';

  @override
  String get errorNotConfigured =>
      'Supabase não está configurado. Continue só neste dispositivo.';

  @override
  String get errorFamilySignIn =>
      'Entre para criar ou juntar-se a uma família.';

  @override
  String get errorFamilyCreateSignIn => 'Inicie sessão para criar família';

  @override
  String get errorFamilyJoinSignIn =>
      'Inicie sessão para juntar-se a uma família';

  @override
  String get familyNameHint => 'Nome da família';

  @override
  String get confirm => 'Confirmar';

  @override
  String get errorFamilyPermission => 'Só o dono pode remover membros.';

  @override
  String get errorAlreadyInFamily => 'Já tem uma família.';

  @override
  String get errorFamilyUpdate => 'Não foi possível atualizar a família.';

  @override
  String get errorSignOut => 'Não foi possível sair.';

  @override
  String get codeCopied => 'Código copiado.';

  @override
  String get accountLocalHint =>
      'A usar só neste dispositivo. Entre para partilhar com a família.';

  @override
  String get familyAskOwner => 'Peça o código de convite ao dono da família.';

  @override
  String get stock => 'Stock';

  @override
  String get diapersStock => 'Fraldas';

  @override
  String get wipesStock => 'Toalhitas';

  @override
  String get stockLow => 'Stock baixo';

  @override
  String get stockEmpty => 'Ainda não definiu stock';

  @override
  String get setStock => 'Definir stock';

  @override
  String get addPack => '+Pacote';

  @override
  String get adjustStock => 'Ajustar';

  @override
  String get deductFromStock => 'Descontar do stock';

  @override
  String get usedWipes => 'Toalhitas';

  @override
  String get wipesStockAtZero => 'Stock de toalhitas a 0';

  @override
  String get milkStock => 'Leite';

  @override
  String get closedCans => 'Latas fechadas';

  @override
  String get openCan => 'Lata aberta';

  @override
  String get canWeight => 'Peso da lata';

  @override
  String get scoop => 'Colher';

  @override
  String get mlPerScoop => 'ml por colher';

  @override
  String approxPreparedMl(int ml) {
    return '≈ $ml ml';
  }

  @override
  String get formulaStockAtZero => 'Stock de leite a 0';

  @override
  String milkStockCans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count latas',
      one: '1 lata',
    );
    return '$_temp0';
  }

  @override
  String get wipesPerChange => 'Toalhitas por troca';

  @override
  String get packAmount => 'Quantidade da embalagem';

  @override
  String get initialStock => 'Quantidade';

  @override
  String get sleepCues => 'Sinais de sono';

  @override
  String get sleepCuesShort => 'Sinais';

  @override
  String get sleepCueHint => 'Toque num sinal e depois no que se seguiu.';

  @override
  String get cueYawn => 'Bocejo';

  @override
  String get cueEyeRub => 'Olhos';

  @override
  String get cueStare => 'Olhar parado';

  @override
  String get cueFuss => 'Agitação';

  @override
  String get cueArch => 'Arquear as costas';

  @override
  String get cueLateCry => 'Choro tarde';

  @override
  String get followedByLabel => 'Seguiu-se';

  @override
  String get followedBySleep => 'Sono';

  @override
  String get followedByFeeding => 'Alimentação';

  @override
  String get followedByNothing => 'Nada';

  @override
  String typicalCueVsSleep(String cue, String sleep) {
    return 'Sinais típicos: $cue · Início do sono: $sleep';
  }

  @override
  String get errorSleepCueRequired => 'Escolha pelo menos um sinal';

  @override
  String get apagar => 'Apagar';

  @override
  String get confirmApagarRecord => 'Apagar este registo?';

  @override
  String get recordDeleted => 'Registo apagado';

  @override
  String get undo => 'Desfazer';

  @override
  String appVersion(String version, String build) {
    return 'Versão $version ($build)';
  }

  @override
  String get report => 'Relatório';

  @override
  String reportTitle(String date) {
    return 'Relatório · $date';
  }

  @override
  String get todaySummary => 'Resumo de hoje';

  @override
  String get shareReport => 'Partilhar';

  @override
  String get reportEmptyDay => 'Sem registos neste dia.';

  @override
  String reportFeedCount(int count) {
    return '$count mamadas';
  }

  @override
  String reportLastFeed(String time) {
    return 'Última às $time';
  }

  @override
  String reportAvgGap(String duration) {
    return 'Intervalo médio $duration';
  }

  @override
  String reportBedtime(String time) {
    return 'Deitar $time';
  }

  @override
  String reportWake(String time) {
    return 'Acordar $time';
  }

  @override
  String reportWetCount(int count) {
    return '$count molhadas';
  }

  @override
  String reportDirtyCount(int count) {
    return '$count sujas';
  }

  @override
  String reportBothCount(int count) {
    return '$count ambos';
  }

  @override
  String reportWipesUsed(int count) {
    return '$count toalhitas';
  }

  @override
  String reportHealthCount(int count) {
    return '$count';
  }

  @override
  String reportCuesCount(int count) {
    return '$count';
  }

  @override
  String reportNotesCount(int count) {
    return '$count';
  }

  @override
  String reportLessSleep(String delta) {
    return 'Menos sono que ontem ($delta)';
  }

  @override
  String reportMoreSleep(String delta) {
    return 'Mais sono que ontem ($delta)';
  }

  @override
  String get reportMoreFeeds => 'Mais mamadas que ontem';

  @override
  String get reportFewerFeeds => 'Menos mamadas que ontem';

  @override
  String get reportSimilarDay => 'Dia semelhante ao de ontem';

  @override
  String get weeklyReport => 'Relatório semanal';

  @override
  String weeklyReportTitle(String range) {
    return 'Relatório semanal · $range';
  }

  @override
  String get weeklyReportEmpty => 'Ainda não há dados nesta semana';

  @override
  String get weeklyNoWeigh => 'Sem pesagem esta semana';

  @override
  String weeklyAvgPerDay(String value) {
    return 'Média $value por dia';
  }

  @override
  String weeklyWeightDelta(String delta) {
    return '$delta vs semana anterior';
  }

  @override
  String weeklyShortSleep(String when) {
    return 'Sono mais curto $when.';
  }

  @override
  String weeklyMostFeeds(int count, String when) {
    return '$count mamas $when.';
  }

  @override
  String weeklySummaryFallback(int feeds, String sleep) {
    return '$feeds mamadas. $sleep de sono.';
  }

  @override
  String get weeklyWhenMon => 'à segunda';

  @override
  String get weeklyWhenTue => 'à terça';

  @override
  String get weeklyWhenWed => 'à quarta';

  @override
  String get weeklyWhenThu => 'à quinta';

  @override
  String get weeklyWhenFri => 'à sexta';

  @override
  String get weeklyWhenSat => 'no sábado';

  @override
  String get weeklyWhenSun => 'no domingo';

  @override
  String get weeklyReportNotification => 'Relatório da semana';

  @override
  String get historyFilterAll => 'Tudo';

  @override
  String get historyFilterEmpty => 'Sem registos deste tipo neste dia';

  @override
  String sleepOverlapImpossible(String start, String end) {
    return 'Não é possível. Já existe um sono das $start às $end.';
  }

  @override
  String get sleepOverlapEditSleep => 'Editar o sono';

  @override
  String get insideSleep => 'Dentro do sono';

  @override
  String get solids => 'Sólidos';

  @override
  String get solidFood => 'Alimento';

  @override
  String get solidGroup => 'Grupo';

  @override
  String get solidTexture => 'Textura';

  @override
  String get solidReaction => 'Reação';

  @override
  String get solidGroupVegetables => 'Legumes';

  @override
  String get solidGroupFruit => 'Fruta';

  @override
  String get solidGroupCereal => 'Cereais';

  @override
  String get solidGroupProtein => 'Carne/Peixe/Ovo';

  @override
  String get solidGroupYogurt => 'Iogurte';

  @override
  String get solidGroupOther => 'Outro';

  @override
  String get solidTexturePuree => 'Puré';

  @override
  String get solidTextureThicker => 'Mais consistente';

  @override
  String get solidTexturePieces => 'Pedaços';

  @override
  String get solidAmount => 'Quantidade aproximada';

  @override
  String get solidUnitSpoons => 'Colheres';

  @override
  String get solidReactionAccepted => 'Aceitou';

  @override
  String get solidReactionRefused => 'Recusou';

  @override
  String get solidReactionReaction => 'Reação';

  @override
  String get solidTipsTitle => 'Sugestões';

  @override
  String get solidTipStartAge => 'Iniciar aos 6 meses, nunca antes dos 4';

  @override
  String get solidTipNewGroup => 'Intervalo de 2–3 dias entre grupos novos';

  @override
  String get solidTipHoney => 'Evitar mel antes dos 12 meses';

  @override
  String get solidTipAllergens =>
      'Não atrasar alergénicos (ovo, peixe, glúten) para depois dos 7 meses';

  @override
  String get solidDisclaimer =>
      'Valores aproximados, não são aconselhamento médico.';

  @override
  String get errorSolidFood => 'Indique o alimento';

  @override
  String get errorSolidAmount => 'Indique uma quantidade maior que 0';

  @override
  String get creche => 'Creche';

  @override
  String get crecheIntake => 'Nota de entrada';

  @override
  String get crecheLastFeed => 'Última alimentação';

  @override
  String get crecheNightSleepHint => 'Horas ou acordou às';

  @override
  String get crecheMedsAllergies => 'Medicamentos / alergias';

  @override
  String get crecheDayNotesHint => 'tem consulta às 15h';

  @override
  String get crecheLog => 'Registo da creche';

  @override
  String get crecheLeft => 'O que deixo';

  @override
  String get crecheDiapers => 'Fraldas na creche';

  @override
  String get crecheWipes => 'Toalhitas na creche';

  @override
  String get crecheMilk => 'Leite';

  @override
  String get crecheBroughtToday => 'Levei hoje';

  @override
  String get crecheStockEmpty => 'Stock na creche a 0 — levar mais';

  @override
  String get crecheDisclaimer =>
      'Registos partilhados, não substituem comunicação com a creche.';

  @override
  String get crecheMood => 'Humor';

  @override
  String get crecheMoodWell => 'Bem';

  @override
  String get crecheMoodIrritable => 'Irritado';

  @override
  String get crecheMoodSleepy => 'Sonolento';

  @override
  String get crecheActivity => 'Atividade';

  @override
  String get crecheHome => 'Casa';

  @override
  String get crecheSharedFamily => 'Partilhado com a família';

  @override
  String get crecheInviteCaregiver => 'Convide quem cuida na família';

  @override
  String get crecheCans => 'Latas';

  @override
  String get crecheGrams => 'Gramas';

  @override
  String crecheHomeLine(int diapers, int wipes) {
    return 'Creche: $diapers fraldas · $wipes toalhitas';
  }

  @override
  String crecheSummary(int home, int creche) {
    return 'Casa $home · Creche $creche';
  }
}
