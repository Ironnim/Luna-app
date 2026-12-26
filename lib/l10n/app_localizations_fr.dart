// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Rosava';

  @override
  String get navHome => 'Accueil';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navCharts => 'Graphiques';

  @override
  String get navTests => 'Tests';

  @override
  String get navSettings => 'Réglages';

  @override
  String get goodMorning => 'Bonjour';

  @override
  String get goodAfternoon => 'Bon après-midi';

  @override
  String get goodEvening => 'Bonsoir';

  @override
  String greetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get nightModeToggleTooltip => 'Activer le mode nuit';

  @override
  String get switchMode => 'Changer';

  @override
  String get chooseFocusTitle => 'Choisissez votre objectif';

  @override
  String get chooseFocusSubtitle =>
      'Votre tableau de bord, vos graphiques et conseils s\'adaptent aussitôt.';

  @override
  String get modeTrackTitle => 'Suivre le cycle';

  @override
  String get modeTrackDesc => 'Compte à rebours, tendances et suivi quotidien';

  @override
  String get modeTtcTitle => 'Concevoir (TTC)';

  @override
  String get modeTtcDesc => 'Scanner LH, courbe BBT et pic de fertilité';

  @override
  String get modePregnancyTitle => 'Grossesse';

  @override
  String get modePregnancyDesc =>
      'Croissance hebdomadaire, trimestres et date prévue';

  @override
  String get curveTitle => 'Courbe du cycle et hormones';

  @override
  String get curveTitleTtc => 'Courbe LH et hormones';

  @override
  String curveSubtitle(String phase, int days) {
    return '$phase · cycle de $days j';
  }

  @override
  String get legendPeriod => 'Règles';

  @override
  String get legendEstrogen => 'Œstrogène';

  @override
  String get legendFertile => 'Fenêtre fertile';

  @override
  String get legendOvulation => 'Ovulation';

  @override
  String get legendLhPeak => 'Pic LH';

  @override
  String get legendProgesterone => 'Progestérone';

  @override
  String get legendPredicted => 'Prévu';

  @override
  String dayPill(int day) {
    return 'Jour $day';
  }

  @override
  String get phasePeriod => 'Règles';

  @override
  String get phaseFollicular => 'Folliculaire';

  @override
  String get phaseFertile => 'Fenêtre fertile';

  @override
  String get phaseOvulation => 'Jour d\'ovulation';

  @override
  String get phaseLuteal => 'Phase lutéale';

  @override
  String get axisFoll => 'Foll.';

  @override
  String get axisLuteal => 'Lutéale';

  @override
  String insightPeriodDay(int day) {
    return 'Jour de règles $day';
  }

  @override
  String insightPeriodSub(String date) {
    return 'Reposez-vous, hydratez-vous et notez le flux. Ovulation estimée le $date.';
  }

  @override
  String get insightOvulation => 'Jour d\'ovulation';

  @override
  String get insightOvulationTtc => 'Fertilité maximale · Ovulation';

  @override
  String insightOvulationSub(String date) {
    return 'Jour le plus fertile. Prochaines règles prévues le $date.';
  }

  @override
  String insightDaysToOvulation(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return 'Ovulation dans $days $_temp0';
  }

  @override
  String get insightFertileActive => 'Fenêtre fertile active';

  @override
  String insightFertileSub(String start, String end) {
    return 'Vous êtes dans votre fenêtre fertile ($start–$end).';
  }

  @override
  String get insightFertileTtcSub =>
      'Scannez vos tests LH matin et après-midi pour repérer le pic.';

  @override
  String insightFollicularSub(String date) {
    return 'Début estimé de la fenêtre fertile : $date.';
  }

  @override
  String insightPeriodInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return 'Règles dans $days $_temp0';
  }

  @override
  String get insightPeriodExpectedSoon => 'Règles prévues bientôt';

  @override
  String insightLutealSub(int cycle, int period) {
    return 'Moyenne du cycle : $cycle j · Règles : $period j.';
  }

  @override
  String get irregularBadge => 'Irrégulier';

  @override
  String irregularBufferNote(String note) {
    return '$note · Marge fertile élargie (±1 j)';
  }

  @override
  String get ovSourceConfirmed => 'Ovulation confirmée par pic LH + hausse BBT';

  @override
  String get ovSourceLh => 'Ajusté selon le pic LH';

  @override
  String get ovSourceBbt => 'Ajusté selon le décalage thermique BBT (3 sur 6)';

  @override
  String ovSourcePredicted(int cycle, int period) {
    return 'Moy. glissante : cycle $cycle j · règles $period j';
  }

  @override
  String get nowWhatHeader => 'Et maintenant ?';

  @override
  String get whatDoesThisMean => 'Qu\'est-ce que cela signifie ? →';

  @override
  String get learnMoreHormones => 'Que font vos hormones ?';

  @override
  String get learnMoreSymptoms => 'Pourquoi ces symptômes apparaissent';

  @override
  String get learnMoreNormal => 'Ce qui est habituel et normal';

  @override
  String get gotItButton => 'Compris';

  @override
  String get phasePeriodSummary =>
      'La muqueuse utérine se renouvelle et vos hormones sont au plus calme.';

  @override
  String get phasePeriodTip1 =>
      'Privilégiez boissons chaudes, aliments riches en fer et mouvements doux.';

  @override
  String get phasePeriodTip2 =>
      'Notez le flux chaque jour pour affiner votre durée habituelle.';

  @override
  String get phasePeriodHormones =>
      'Œstrogène et progestérone chutent au Jour 1, déclenchant les règles. Vers les jours 3 à 5, la FSH prépare doucement de nouveaux follicules.';

  @override
  String get phasePeriodSymptoms =>
      'Les prostaglandines provoquent de légères contractions (crampes), douleurs lombaires ou fatigue les 1–2 premiers jours.';

  @override
  String get phasePeriodNormal =>
      'Les règles durent généralement 2 à 7 jours. Des douleurs qui perturbent le quotidien méritent l\'avis d\'un professionnel.';

  @override
  String get phaseFollicularSummary =>
      'La hausse d\'œstrogène aide votre énergie, concentration et humeur à revenir.';

  @override
  String get phaseFollicularTip1 =>
      'Période idéale pour bouger davantage, planifier et créer.';

  @override
  String get phaseFollicularTip2 =>
      'Observez la glaire cervicale devenir crémeuse puis fluide.';

  @override
  String get phaseFollicularHormones =>
      'L\'œstrogène monte progressivement pour épaissir l\'endomètre tandis que la FSH fait mûrir un follicule dominant.';

  @override
  String get phaseFollicularSymptoms =>
      'Les ballonnements diminuent et la peau paraît souvent plus lumineuse.';

  @override
  String get phaseFollicularNormal =>
      'La phase folliculaire varie le plus (souvent 10 à 20 jours), ce qui explique les cycles un peu plus courts ou longs.';

  @override
  String get phaseOvulationSummary =>
      'L\'œstrogène atteint son sommet et le pic de LH déclenche l\'ovulation.';

  @override
  String get phaseOvulationTip1 =>
      'En mode TTC, testez la LH 1 à 2 fois par jour pour capter le pic.';

  @override
  String get phaseOvulationTip2 =>
      'Notez la glaire transparente ou filante pour confirmer la fertilité.';

  @override
  String get phaseOvulationHormones =>
      'Le pic d\'œstrogène déclenche une montée rapide de LH, libérant un ovule environ 24 à 36 heures plus tard.';

  @override
  String get phaseOvulationSymptoms =>
      'Libido accrue, glaire filante, seins sensibles ou léger tiraillement d\'un côté sont courants.';

  @override
  String get phaseOvulationNormal =>
      'L\'ovule vit environ 12–24 h et les spermatozoïdes jusqu\'à 5 jours : d\'où une fenêtre fertile de 6 jours.';

  @override
  String get phaseLutealSummary =>
      'La progestérone monte pour favoriser un rythme posé et une température stable.';

  @override
  String get phaseLutealTip1 =>
      'Misez sur des repas réguliers, du magnésium et un coucher constant.';

  @override
  String get phaseLutealTip2 =>
      'Notez crampes, maux de tête ou humeurs pour repérer vos schémas.';

  @override
  String get phaseLutealHormones =>
      'Après l\'ovulation, le corps jaune libère de la progestérone, ce qui élève légèrement la température basale (BBT).';

  @override
  String get phaseLutealSymptoms =>
      'Ballonnements, fringales, sensibilité mammaire et émotivité surviennent lorsque la progestérone varie.';

  @override
  String get phaseLutealNormal =>
      'Une phase lutéale dure souvent 10 à 16 jours et reste assez stable chez une même personne.';

  @override
  String get quickActions => 'Actions rapides';

  @override
  String get logPeriod => 'Noter règles';

  @override
  String startPeriodSubtitle(int days) {
    return 'Démarrer · marque $days j habituels';
  }

  @override
  String activePeriodTitle(int day, int total) {
    return 'Règles · Jour $day sur $total';
  }

  @override
  String get activePeriodTapHint =>
      'Touchez pour noter le flux et les symptômes';

  @override
  String get noBleedingEnded => 'Plus de saignement';

  @override
  String get stillBleedingTitle => 'Encore des règles ? +1 j';

  @override
  String stillBleedingSubtitle(String date, int day) {
    return 'Ajoute uniquement le $date (Jour $day)';
  }

  @override
  String get scanLhShort => 'Scan LH';

  @override
  String get logBbtShort => 'Noter BBT';

  @override
  String get dailyLogsShort => 'Journal';

  @override
  String get autoTcRatio => 'Ratio T/C';

  @override
  String lastTc(String ratio) {
    return 'Dernier $ratio';
  }

  @override
  String get morningTemp => 'Temp. matin';

  @override
  String get editEntries => 'Modifier';

  @override
  String get flowCmMood => 'Flux, humeur';

  @override
  String get intimacyNotes => 'Intimité et notes';

  @override
  String loggedIntimacy(String label) {
    return 'Noté : $label';
  }

  @override
  String tapToLogIntimacy(String date) {
    return 'Touchez pour noter l\'intimité ($date)';
  }

  @override
  String latestLhStrip(String tag) {
    return 'Dernière bandelette LH · $tag';
  }

  @override
  String latestLhStripSub(String ratio, String date) {
    return 'T/C $ratio le $date';
  }

  @override
  String get compare => 'Comparer';

  @override
  String get timerChipLabel => 'Minuteur';

  @override
  String timerActiveLabel(String remaining) {
    return 'Minuteur · $remaining';
  }

  @override
  String get timerSheetTitle => 'Minuteur de protection';

  @override
  String get timerSheetSubtitle =>
      'Rappel local privé pour changer serviette, tampon ou cup.';

  @override
  String timerHoursOption(int hours) {
    return '$hours heures';
  }

  @override
  String get timerCancel => 'Annuler le minuteur actif';

  @override
  String timerStartedSnack(int hours) {
    return 'Rappel programmé dans $hours h.';
  }

  @override
  String get timerCanceledSnack => 'Minuteur annulé.';

  @override
  String get timerNotifTitle => 'Rosava · Pensez à changer';

  @override
  String timerNotifBody(int hours) {
    return 'Petit rappel : $hours heures se sont écoulées, vérifiez votre protection.';
  }

  @override
  String get restockNotifTitle => 'Rosava · Préparez votre trousse';

  @override
  String get restockNotifBody =>
      'Règles probables dans 2 jours — gardez vos protections à portée.';

  @override
  String get periodNotifTitle => 'Rosava · Rappel de règles';

  @override
  String periodNotifBody(int days) {
    return 'Vos règles devraient commencer dans $days jours.';
  }

  @override
  String get fertileNotifTitle => 'Rosava · Fenêtre fertile';

  @override
  String get fertileNotifBody =>
      'Votre fenêtre fertile estimée commence aujourd\'hui.';

  @override
  String get bbtNotifTitle => 'Rosava · Température basale';

  @override
  String get bbtNotifBody => 'Notez votre BBT avant de sortir du lit.';

  @override
  String get chartsTitle => 'Graphiques et tendances';

  @override
  String get chartsSubtitle => 'Décalage BBT, pic LH et historique';

  @override
  String get bbtLhOverlay => 'Superposition BBT + LH';

  @override
  String coverlineDetected(String temp) {
    return 'Ligne de base $temp · Décalage détecté';
  }

  @override
  String get coverlineHint =>
      'La règle des 3 sur 6 détecte le décalage thermique';

  @override
  String get keyCoverlineShift => 'Ligne de base';

  @override
  String get keyLhPeak => 'Pic LH (≥1,0)';

  @override
  String get keyLhHigh => 'LH élevée (0,5–0,99)';

  @override
  String get avgCycle => 'Cycle moy.';

  @override
  String get avgPeriod => 'Règles moy.';

  @override
  String get irregularLabel => 'Irrégulier';

  @override
  String get flaggedLabel => 'Signalé';

  @override
  String get regularLabel => 'Régulier';

  @override
  String lutealApprox(int days) {
    return 'Lutéale ~$days j';
  }

  @override
  String get cycleHistoryTitle => 'Durée des cycles et règles';

  @override
  String get cycleHistorySubtitle =>
      'La zone colorée montre 21–35 j. « ! » signale un cycle irrégulier.';

  @override
  String get recentCyclesTitle => 'Cycles récents';

  @override
  String cycleFlowSummary(int cycle, int period) {
    return '$cycle j · $period j flux';
  }

  @override
  String get cyclePatternsTitle => 'Tendances du cycle';

  @override
  String get cyclePatternsEmpty =>
      'Continuez à noter vos symptômes pendant quelques cycles pour découvrir vos tendances personnelles.';

  @override
  String patternPrePeriod(String symptoms, int count, int total) {
    return '$symptoms reviennent souvent 1–2 jours avant vos règles ($count cycles sur $total).';
  }

  @override
  String patternPeriodLength(int days) {
    return 'Vos règles durent en moyenne $days jours sur vos cycles récents.';
  }

  @override
  String patternOvulationTiming(int day) {
    return 'Vos signes fertiles se regroupent autour du Jour $day.';
  }

  @override
  String patternSteady(int days) {
    return 'Vos cycles récents restent réguliers autour de $days jours.';
  }

  @override
  String get reflectionTitle => 'Pourquoi est-ce différent ?';

  @override
  String reflectionPrompt(int actual, int usual) {
    return 'Ce cycle ($actual j) diffère de votre moyenne habituelle ($usual j) — stress, voyage, sommeil ou maladie pourraient-ils jouer ?';
  }

  @override
  String reflectionPeriodPrompt(int actual, int usual) {
    return 'Ces règles ($actual j) diffèrent de votre moyenne habituelle ($usual j) — stress, voyage, sommeil ou maladie pourraient-ils jouer ?';
  }

  @override
  String get reflectionTagStress => 'Stress';

  @override
  String get reflectionTagTravel => 'Voyage';

  @override
  String get reflectionTagSleep => 'Sommeil';

  @override
  String get reflectionTagIllness => 'Maladie';

  @override
  String get reflectionTagRoutine => 'Changement';

  @override
  String get reflectionSaved => 'Enregistré dans la note de ce cycle';

  @override
  String get calendarTitle => 'Calendrier';

  @override
  String get calendarEditHint => 'Touchez les jours pour modifier les règles';

  @override
  String get calendarViewHint => 'Touchez un jour pour voir ou modifier';

  @override
  String get editPeriod => 'Modifier';

  @override
  String get done => 'Terminé';

  @override
  String get testsTitle => 'Scanner LH';

  @override
  String get testsSubtitle =>
      'Analyse T/C locale 100 % sur l\'appareil · Bas / Élevé / Pic';

  @override
  String get alignStripHint => 'Alignez la bandelette dans le cadre';

  @override
  String get camera => 'Caméra';

  @override
  String get gallery => 'Galerie';

  @override
  String get manualTcEntry => 'Saisir un ratio T/C manuel';

  @override
  String get stripGalleryTitle => 'Galerie comparative';

  @override
  String savedCount(int count) {
    return '$count enregistrés';
  }

  @override
  String get noLhTests => 'Aucun test LH pour l\'instant';

  @override
  String get noLhTestsSub =>
      'Bas (<0,50) · Élevé (0,50–0,99) · Pic (≥1,00)\nUn pic met automatiquement à jour l\'ovulation.';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSubtitle => 'Langue, thèmes, confidentialité et rappels';

  @override
  String get profileAndMode => 'Profil et mode';

  @override
  String get displayName => 'Prénom';

  @override
  String get displayNameUnset => 'Non défini (salutation simple)';

  @override
  String get estimatedDueDate => 'Date d\'accouchement estimée';

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageSubtitle =>
      'Changement instantané · enregistré localement';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get appearanceSubtitle =>
      'Changement de thème en direct, stocké localement';

  @override
  String get useFahrenheit => 'Utiliser Fahrenheit (°F)';

  @override
  String get showingF => 'Affichage actuel : °F';

  @override
  String get showingC => 'Affichage actuel : °C';

  @override
  String get cycleDefaultsTitle => 'Valeurs par défaut';

  @override
  String get cycleLengthLabel => 'Durée du cycle';

  @override
  String get periodLengthLabel => 'Durée des règles';

  @override
  String get lutealPhaseLabel => 'Phase lutéale';

  @override
  String daysUnit(int days) {
    return '$days jours';
  }

  @override
  String get privacyTitle => 'Confidentialité et verrou';

  @override
  String get pinEnabled => 'Code PIN activé';

  @override
  String get setPin => 'Définir un code PIN (4 chiffres)';

  @override
  String get pinEnabledSub => 'Touchez pour modifier ou retirer';

  @override
  String get pinDisabledSub => 'Protéger Rosava à l\'ouverture';

  @override
  String get biometricUnlock => 'Déverrouillage biométrique';

  @override
  String get biometricSub => 'Empreinte ou visage au lancement';

  @override
  String get remindersTitle => 'Rappels locaux intelligents';

  @override
  String get remindersSubtitle => 'Programmés en privé sur l\'appareil';

  @override
  String get reminderRestockTitle => 'Préparer votre trousse';

  @override
  String get reminderRestockSub => 'Rappel doux 2 jours avant vos règles';

  @override
  String get reminderPeriodTitle => 'Règles à venir';

  @override
  String reminderPeriodSub(int days) {
    return '$days jours avant le début estimé';
  }

  @override
  String get reminderFertileTitle => 'Début fenêtre fertile';

  @override
  String get reminderFertileSub => 'Alerte au début de la fertilité';

  @override
  String get reminderBbtTitle => 'Mesure BBT quotidienne';

  @override
  String reminderBbtSub(String time) {
    return 'Chaque matin à $time';
  }

  @override
  String changeTime(String time) {
    return 'Changer l\'heure ($time)';
  }

  @override
  String get offlineBadge =>
      'Rosava v2.0.1 · Strictement hors ligne.\nSans permission INTERNET, sans cloud, sans pub ni suivi.';

  @override
  String get themePinkCoral => 'Corail rosé';

  @override
  String get themePinkCoralSub => 'Blush chaleureux et rose corail';

  @override
  String get themeLavender => 'Lavande & Blanc';

  @override
  String get themeLavenderSub => 'Blanc lumineux et accents lilas doux';

  @override
  String get themeSoftSage => 'Sauge fraîche';

  @override
  String get themeSoftSageSub => 'Menthe-eucalyptus et blanc chaud';

  @override
  String get themeWarmPeach => 'Pêche douce';

  @override
  String get themeWarmPeachSub => 'Coucher de soleil et terre cuite';

  @override
  String get themeMidnightPlum => 'Prune nocturne';

  @override
  String get themeMidnightPlumSub => 'Noir OLED et courbes éclatantes';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get saveLog => 'Enregistrer';

  @override
  String get dailyLogTitle => 'Suivi quotidien';

  @override
  String get menstrualFlow => 'Flux menstruel';

  @override
  String get cervicalMucus => 'Glaire cervicale';

  @override
  String get bbtLabel => 'Température basale (BBT)';

  @override
  String get physicalSymptoms => 'Symptômes physiques';

  @override
  String get pregnancySymptoms => 'Symptômes de grossesse';

  @override
  String get moods => 'Humeurs';

  @override
  String get intimacy => 'Intimité';

  @override
  String get notes => 'Notes';

  @override
  String get notesHint =>
      'Ajoutez une note privée (sur cet appareil uniquement)...';

  @override
  String pregTrimester(int num) {
    return 'Trimestre $num';
  }

  @override
  String pregDaysLeft(int days) {
    return '$days j restants';
  }

  @override
  String pregDueDateLine(String date) {
    return 'Date prévue : $date';
  }

  @override
  String pregCalendarSub(String date) {
    return 'Terme : $date';
  }

  @override
  String get pregDueDateAction => 'Date prévue';

  @override
  String get pregUpdateInSettings => 'Modifier dans Réglages';

  @override
  String get logToday => 'Noter';

  @override
  String get backupTitle => 'Sauvegarde et restauration';

  @override
  String get backupSubtitle => 'Enregistrez ou restaurez une copie JSON locale';

  @override
  String lastBackedUp(String date) {
    return 'Dernière sauvegarde : $date';
  }

  @override
  String get lastBackedUpNever => 'Dernière sauvegarde : Jamais';

  @override
  String get backupOverdueBadge =>
      'Aucune sauvegarde depuis plus de 30 jours. Exportez une copie locale.';

  @override
  String get dismiss => 'Ignorer';

  @override
  String get exportBackup => 'Exporter';

  @override
  String get restoreBackup => 'Restaurer';

  @override
  String get backupExportedSnack =>
      'Fichier de sauvegarde prêt à être enregistré.';

  @override
  String get backupExportFailedSnack =>
      'Impossible d\'exporter la sauvegarde. Réessayez.';

  @override
  String backupInvalidSnack(String reason) {
    return 'Sauvegarde invalide : $reason';
  }

  @override
  String get restoreConfirmTitle => 'Restaurer la sauvegarde ?';

  @override
  String restoreConfirmBody(int cycles, int logs) {
    String _temp0 = intl.Intl.pluralLogic(
      cycles,
      locale: localeName,
      other: 'cycles',
      one: 'cycle',
    );
    String _temp1 = intl.Intl.pluralLogic(
      logs,
      locale: localeName,
      other: 'entrées',
      one: 'entrée',
    );
    return 'Cela restaurera $cycles $_temp0 et $logs $_temp1, en remplaçant les données actuelles.';
  }

  @override
  String get restoreAction => 'Restaurer';

  @override
  String get restoreSuccessSnack => 'Sauvegarde restaurée avec succès.';

  @override
  String get restoreFailedSnack =>
      'Échec de la restauration. Vos données existantes sont intactes.';

  @override
  String get storageSaveFailedSnack =>
      'Échec de l\'enregistrement. État précédent rétabli.';

  @override
  String get emptyHomeBody =>
      'Enregistrez vos premières règles pour débloquer les prévisions et la fenêtre fertile.';

  @override
  String get emptyCalendarBody =>
      'Enregistrez vos premières règles pour afficher les prévisions et jours fertiles.';

  @override
  String get emptyBbtLhBody =>
      'Notez votre BBT ou scannez une bandelette LH pour tracer la courbe ici.';

  @override
  String get emptyHistoryBody =>
      'Enregistrez au moins deux cycles pour voir les tendances de durée.';

  @override
  String get emptyPatternsAction => 'Ouvrir le suivi';

  @override
  String get emptyTestsBody =>
      'Scannez votre première bandelette LH pour suivre votre pic ovulatoire.';

  @override
  String get scanFirstLhStrip => 'Scanner une bandelette';

  @override
  String get todayLabel => 'Aujourd\'hui';
}
