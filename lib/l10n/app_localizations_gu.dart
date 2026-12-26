// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appName => 'Rosava';

  @override
  String get navHome => 'હોમ';

  @override
  String get navCalendar => 'કૅલેન્ડર';

  @override
  String get navCharts => 'ચાર્ટ';

  @override
  String get navTests => 'ટેસ્ટ';

  @override
  String get navSettings => 'સેટિંગ્સ';

  @override
  String get goodMorning => 'સુપ્રભાત';

  @override
  String get goodAfternoon => 'શુભ બપોર';

  @override
  String get goodEvening => 'શુભ સાંજ';

  @override
  String greetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get nightModeToggleTooltip => 'નાઈટ મોડ બદલો';

  @override
  String get switchMode => 'બદલો';

  @override
  String get chooseFocusTitle => 'તમારો હેતુ પસંદ કરો';

  @override
  String get chooseFocusSubtitle =>
      'તમારું ડેશબોર્ડ, ચાર્ટ અને સૂચનો તરત બદલાઈ જાય છે.';

  @override
  String get modeTrackTitle => 'ચક્ર ટ્રૅક કરો';

  @override
  String get modeTrackDesc => 'પિરિયડ કાઉન્ટડાઉન, વલણો અને દૈનિક લૉગ';

  @override
  String get modeTtcTitle => 'ગર્ભધારણનો પ્રયાસ (TTC)';

  @override
  String get modeTtcDesc => 'LH સ્ટ્રિપ સ્કેનર, BBT ફેરફાર અને પીક ફર્ટિલિટી';

  @override
  String get modePregnancyTitle => 'ગર્ભાવસ્થા';

  @override
  String get modePregnancyDesc =>
      'અઠવાડિક વિકાસ, ત્રિમાસિક અને ડ્યુ-ડેટ ટ્રૅકર';

  @override
  String get curveTitle => 'ચક્ર અને હોર્મોન કર્વ';

  @override
  String get curveTitleTtc => 'LH અને હોર્મોન કર્વ';

  @override
  String curveSubtitle(String phase, int days) {
    return '$phase · $days દિવસનું ચક્ર';
  }

  @override
  String get legendPeriod => 'પિરિયડ';

  @override
  String get legendEstrogen => 'એસ્ટ્રોજન';

  @override
  String get legendFertile => 'ફર્ટાઈલ વિન્ડો';

  @override
  String get legendOvulation => 'ઓવ્યુલેશન';

  @override
  String get legendLhPeak => 'LH પીક';

  @override
  String get legendProgesterone => 'પ્રોજેસ્ટેરોન';

  @override
  String get legendPredicted => 'અંદાજિત';

  @override
  String dayPill(int day) {
    return 'દિવસ $day';
  }

  @override
  String get phasePeriod => 'પિરિયડ';

  @override
  String get phaseFollicular => 'ફોલિક્યુલર';

  @override
  String get phaseFertile => 'ફર્ટાઈલ વિન્ડો';

  @override
  String get phaseOvulation => 'ઓવ્યુલેશન દિવસ';

  @override
  String get phaseLuteal => 'લ્યુટિયલ તબક્કો';

  @override
  String get axisFoll => 'ફોલ.';

  @override
  String get axisLuteal => 'લ્યુટ.';

  @override
  String insightPeriodDay(int day) {
    return 'પિરિયડ દિવસ $day';
  }

  @override
  String insightPeriodSub(String date) {
    return 'આરામ કરો, પાણી પીઓ અને ફ્લો નોંધો. આગામી ઓવ્યુલેશન અંદાજે $date.';
  }

  @override
  String get insightOvulation => 'ઓવ્યુલેશન દિવસ';

  @override
  String get insightOvulationTtc => 'સૌથી વધુ ફર્ટિલિટી · ઓવ્યુલેશન';

  @override
  String insightOvulationSub(String date) {
    return 'સૌથી ફળદ્રુપ દિવસ. આગામી અંદાજિત પિરિયડ: $date.';
  }

  @override
  String insightDaysToOvulation(int days) {
    return 'ઓવ્યુલેશનમાં $days દિવસ';
  }

  @override
  String get insightFertileActive => 'ફર્ટાઈલ વિન્ડો સક્રિય';

  @override
  String insightFertileSub(String start, String end) {
    return 'તમે તમારી ફર્ટાઈલ વિન્ડો ($start–$end) માં છો.';
  }

  @override
  String get insightFertileTtcSub =>
      'LH પીક પકડવા સવારે અને બપોરે સ્ટ્રિપ સ્કેન કરો.';

  @override
  String insightFollicularSub(String date) {
    return 'અંદાજિત ફર્ટાઈલ વિન્ડો $date થી શરૂ થશે.';
  }

  @override
  String insightPeriodInDays(int days) {
    return 'પિરિયડમાં $days દિવસ';
  }

  @override
  String get insightPeriodExpectedSoon => 'પિરિયડ ટૂંક સમયમાં સંભવિત';

  @override
  String insightLutealSub(int cycle, int period) {
    return 'સરેરાશ ચક્ર: $cycle દિવસ · પિરિયડ: $period દિવસ.';
  }

  @override
  String get irregularBadge => 'અનિયમિત';

  @override
  String irregularBufferNote(String note) {
    return '$note · ફર્ટાઈલ બફર વધાર્યો (±1 દિવસ)';
  }

  @override
  String get ovSourceConfirmed => 'LH પીક અને BBT ફેરફારથી ઓવ્યુલેશનની પુષ્ટિ';

  @override
  String get ovSourceLh => 'LH પીક સ્ટ્રિપ મુજબ ગોઠવાયું';

  @override
  String get ovSourceBbt => 'BBT 3-ઓવર-6 ફેરફાર મુજબ ગોઠવાયું';

  @override
  String ovSourcePredicted(int cycle, int period) {
    return 'સરેરાશ: $cycle દિવસ ચક્ર · $period દિવસ પિરિયડ';
  }

  @override
  String get nowWhatHeader => 'હવે શું કરવું?';

  @override
  String get whatDoesThisMean => 'આનો અર્થ શું છે? →';

  @override
  String get learnMoreHormones => 'તમારા હોર્મોન્સ શું કરી રહ્યા છે';

  @override
  String get learnMoreSymptoms => 'સામાન્ય લક્ષણો કેમ થાય છે';

  @override
  String get learnMoreNormal => 'શું સામાન્ય ગણાય છે';

  @override
  String get gotItButton => 'સમજાયું';

  @override
  String get phasePeriodSummary =>
      'ગર્ભાશયનું અસ્તર બહાર નીકળે છે અને હોર્મોન સ્તર સૌથી શાંત રહે છે.';

  @override
  String get phasePeriodTip1 =>
      'ગરમ પીણાં, આયર્નયુક્ત ખોરાક અને હળવી ચાલને પ્રાથમિકતા આપો.';

  @override
  String get phasePeriodTip2 =>
      'દરરોજ ફ્લો નોંધો જેથી સરેરાશ દિવસો વધુ સચોટ બને.';

  @override
  String get phasePeriodHormones =>
      'ચક્રના પહેલા દિવસે એસ્ટ્રોજન અને પ્રોજેસ્ટેરોન ઓછા થાય છે, જેથી બ્લીડિંગ શરૂ થાય છે. દિવસ 3–5 સુધીમાં FSH નવા ફોલિકલ તૈયાર કરે છે.';

  @override
  String get phasePeriodSymptoms =>
      'શરૂઆતના 1–2 દિવસમાં પ્રોસ્ટાગ્લાન્ડિનને કારણે પેટમાં દુખાવો, કમરનો દુખાવો કે થાક લાગી શકે છે.';

  @override
  String get phasePeriodNormal =>
      'પિરિયડ સામાન્ય રીતે 2–7 દિવસ ચાલે છે. વધુ પડતા દુખાવા કે અસામાન્ય ફ્લો માટે ડૉક્ટરની સલાહ લો.';

  @override
  String get phaseFollicularSummary =>
      'વધતું એસ્ટ્રોજન તમારી ઊર્જા, ધ્યાન અને મૂડને તાજગી આપે છે.';

  @override
  String get phaseFollicularTip1 =>
      'વધુ કસરત, પ્લાનિંગ અને નવા કામો માટે ઉત્તમ સમય.';

  @override
  String get phaseFollicularTip2 =>
      'સર્વાઈકલ મ્યુકસ સૂકામાંથી ક્રીમી કે પાણી જેવું થાય તે નોંધો.';

  @override
  String get phaseFollicularHormones =>
      'એસ્ટ્રોજન ધીમે ધીમે વધે છે અને અસ્તર તૈયાર થાય છે, જ્યારે FSH એક મુખ્ય અંડાણુ પરિપક્વ કરે છે.';

  @override
  String get phaseFollicularSymptoms =>
      'સોજો ઓછો થાય છે અને ત્વચા તથા મૂડ ઘણીવાર હળવા અને તાજા લાગે છે.';

  @override
  String get phaseFollicularNormal =>
      'આ તબક્કો વ્યક્તિ દીઠ બદલાય છે (સામાન્ય રીતે 10–20 દિવસ).';

  @override
  String get phaseOvulationSummary =>
      'એસ્ટ્રોજન શિખર પર છે અને LH ઉછાળો અંડાણુ મુક્ત થવાનો સંકેત આપે છે.';

  @override
  String get phaseOvulationTip1 =>
      'TTC મોડમાં પીક પકડવા દિવસમાં 1–2 વાર LH સ્ટ્રિપ સ્કેન કરો.';

  @override
  String get phaseOvulationTip2 =>
      'સચોટ સમય માટે પાણી જેવું કે એગ-વ્હાઈટ મ્યુકસ નોંધો.';

  @override
  String get phaseOvulationHormones =>
      'એસ્ટ્રોજન શિખર પછી LH ઝડપથી વધે છે અને લગભગ 24–36 કલાકમાં અંડાણુ છૂટે છે.';

  @override
  String get phaseOvulationSymptoms =>
      'વધેલી ઊર્જા, ખેંચાતું મ્યુકસ કે એક બાજુ હળવો દુખાવો સામાન્ય છે.';

  @override
  String get phaseOvulationNormal =>
      'અંડાણુ 12–24 કલાક અને શુક્રાણુ 5 દિવસ સુધી જીવંત રહે છે, જેથી 6 દિવસની ફર્ટાઈલ વિન્ડો બને છે.';

  @override
  String get phaseLutealSummary =>
      'પ્રોજેસ્ટેરોન વધીને શાંત આરામ અને સ્થિર તાપમાનમાં મદદ કરે છે.';

  @override
  String get phaseLutealTip1 =>
      'સંતુલિત આહાર, મેગ્નેશિયમયુક્ત નાસ્તો અને નિયમિત ઊંઘ લો.';

  @override
  String get phaseLutealTip2 =>
      'પિરિયડ પહેલાંના પેટર્ન ઓળખવા દુખાવો અને મૂડ નોંધો.';

  @override
  String get phaseLutealHormones =>
      'ઓવ્યુલેશન પછી પ્રોજેસ્ટેરોન વધે છે, જેનાથી સવારનું તાપમાન (BBT) સહેજ ઊંચું રહે છે.';

  @override
  String get phaseLutealSymptoms =>
      'સોજો, ક્રેવિંગ, સ્તનમાં કોમળતા કે મૂડ બદલાવ હોર્મોન ફેરફારને કારણે થાય છે.';

  @override
  String get phaseLutealNormal =>
      'સ્વસ્થ લ્યુટિયલ તબક્કો સામાન્ય રીતે 10–16 દિવસનો અને લગભગ સ્થિર હોય છે.';

  @override
  String get quickActions => 'ઝડપી ક્રિયાઓ';

  @override
  String get logPeriod => 'પિરિયડ નોંધો';

  @override
  String startPeriodSubtitle(int days) {
    return 'શરૂ કરો · સામાન્ય $days દિવસ ચિહ્નિત થશે';
  }

  @override
  String activePeriodTitle(int day, int total) {
    return 'પિરિયડ · દિવસ $day / $total';
  }

  @override
  String get activePeriodTapHint => 'આજનો ફ્લો અને લક્ષણો નોંધવા ટૅપ કરો';

  @override
  String get noBleedingEnded => 'બ્લીડિંગ બંધ / પૂરું';

  @override
  String get stillBleedingTitle => 'હજી બ્લીડિંગ છે? +1 દિવસ';

  @override
  String stillBleedingSubtitle(String date, int day) {
    return 'ફક્ત $date ઉમેરે છે (દિવસ $day)';
  }

  @override
  String get scanLhShort => 'LH સ્કેન';

  @override
  String get logBbtShort => 'BBT નોંધો';

  @override
  String get dailyLogsShort => 'દૈનિક લૉગ';

  @override
  String get autoTcRatio => 'ઓટો T/C';

  @override
  String lastTc(String ratio) {
    return 'છેલ્લો $ratio';
  }

  @override
  String get morningTemp => 'સવારનું તાપ';

  @override
  String get editEntries => 'ફેરફાર કરો';

  @override
  String get flowCmMood => 'ફ્લો, મૂડ';

  @override
  String get intimacyNotes => 'ઇન્ટિમેસી અને નોંધ';

  @override
  String loggedIntimacy(String label) {
    return 'નોંધેલું: $label';
  }

  @override
  String tapToLogIntimacy(String date) {
    return '$date માટે ઇન્ટિમેસી નોંધો';
  }

  @override
  String latestLhStrip(String tag) {
    return 'તાજેતરની LH સ્ટ્રિપ · $tag';
  }

  @override
  String latestLhStripSub(String ratio, String date) {
    return '$date ના રોજ T/C $ratio';
  }

  @override
  String get compare => 'સરખાવો';

  @override
  String get timerChipLabel => 'ટાઈમર';

  @override
  String timerActiveLabel(String remaining) {
    return 'ટાઈમર · $remaining';
  }

  @override
  String get timerSheetTitle => 'પૅડ / ટેમ્પોન / કપ ટાઈમર';

  @override
  String get timerSheetSubtitle => 'સમયસર બદલવા માટે ખાનગી લોકલ રિમાઇન્ડર.';

  @override
  String timerHoursOption(int hours) {
    return '$hours કલાક';
  }

  @override
  String get timerCancel => 'ચાલુ ટાઈમર રદ કરો';

  @override
  String timerStartedSnack(int hours) {
    return '$hours કલાક પછીનો રિમાઇન્ડર સેટ થયો.';
  }

  @override
  String get timerCanceledSnack => 'ટાઈમર રદ કરવામાં આવ્યો.';

  @override
  String get timerNotifTitle => 'Rosava · બદલવાનો સમય';

  @override
  String timerNotifBody(int hours) {
    return 'હળવું રિમાઇન્ડર: $hours કલાક થઈ ગયા છે—કૃપા કરીને પૅડ, ટેમ્પોન કે કપ તપાસો.';
  }

  @override
  String get restockNotifTitle => 'Rosava · બેગ તૈયાર રાખો';

  @override
  String get restockNotifBody =>
      'અંદાજે 2 દિવસમાં પિરિયડ સંભવિત — જરૂરી સામાન સાથે રાખો.';

  @override
  String get periodNotifTitle => 'Rosava · પિરિયડ રિમાઇન્ડર';

  @override
  String periodNotifBody(int days) {
    return 'તમારો પિરિયડ અંદાજે $days દિવસમાં શરૂ થઈ શકે છે.';
  }

  @override
  String get fertileNotifTitle => 'Rosava · ફર્ટાઈલ વિન્ડો';

  @override
  String get fertileNotifBody =>
      'તમારી અંદાજિત ફર્ટાઈલ વિન્ડો આજથી શરૂ થાય છે.';

  @override
  String get bbtNotifTitle => 'Rosava · સવારનું BBT';

  @override
  String get bbtNotifBody => 'પથારી છોડતા પહેલા તમારું તાપમાન નોંધો.';

  @override
  String get chartsTitle => 'ચાર્ટ અને વલણો';

  @override
  String get chartsSubtitle => 'BBT ફેરફાર, LH ઉછાળો અને ઇતિહાસ';

  @override
  String get bbtLhOverlay => 'BBT + LH ઓવરલે';

  @override
  String coverlineDetected(String temp) {
    return 'કવરલાઇન $temp · ફેરફાર મળ્યો';
  }

  @override
  String get coverlineHint => '3-ઓવર-6 નિયમ તાપમાન ફેરફાર ઓળખે છે';

  @override
  String get keyCoverlineShift => 'કવરલાઇન / શિફ્ટ';

  @override
  String get keyLhPeak => 'LH પીક (≥1.0)';

  @override
  String get keyLhHigh => 'LH હાઈ (0.5–0.99)';

  @override
  String get avgCycle => 'સરેરાશ ચક્ર';

  @override
  String get avgPeriod => 'સરેરાશ પિરિયડ';

  @override
  String get irregularLabel => 'અનિયમિત';

  @override
  String get flaggedLabel => 'ચિહ્નિત';

  @override
  String get regularLabel => 'નિયમિત';

  @override
  String lutealApprox(int days) {
    return 'લ્યુટિયલ ~$days દિવસ';
  }

  @override
  String get cycleHistoryTitle => 'ચક્ર લંબાઈ અને પિરિયડ ઇતિહાસ';

  @override
  String get cycleHistorySubtitle =>
      'રંગીન પટ્ટી 21–35 દિવસ બતાવે છે. \"!\" અનિયમિત ચક્ર દર્શાવે છે.';

  @override
  String get recentCyclesTitle => 'તાજેતરનાં ચક્રો';

  @override
  String cycleFlowSummary(int cycle, int period) {
    return '$cycle દિવસ · $period દિવસ ફ્લો';
  }

  @override
  String get cyclePatternsTitle => 'ચક્ર પેટર્ન';

  @override
  String get cyclePatternsEmpty =>
      'થોડાં ચક્રો સુધી રોજનાં લક્ષણો નોંધતા રહો, Rosava અહીં સરળ પેટર્ન બતાવશે.';

  @override
  String patternPrePeriod(String symptoms, int count, int total) {
    return '$symptoms ઘણીવાર પિરિયડના 1–2 દિવસ પહેલાં દેખાય છે ($total માંથી $count ચક્ર).';
  }

  @override
  String patternPeriodLength(int days) {
    return 'તાજેતરનાં ચક્રોમાં તમારો પિરિયડ સરેરાશ $days દિવસ ચાલ્યો છે.';
  }

  @override
  String patternOvulationTiming(int day) {
    return 'તમારા ફર્ટાઈલ ચિહ્નો ચક્રના દિવસ $day ની આસપાસ જોવા મળે છે.';
  }

  @override
  String patternSteady(int days) {
    return 'તમારાં તાજેતરનાં ચક્રો લગભગ $days દિવસ સાથે સ્થિર રહ્યાં છે.';
  }

  @override
  String get reflectionTitle => 'આ ચક્ર કેમ અલગ છે?';

  @override
  String reflectionPrompt(int actual, int usual) {
    return 'આ ચક્ર ($actual દિવસ) તમારા સામાન્ય $usual દિવસથી અલગ લાગે છે — શું તણાવ, મુસાફરી, ઊંઘમાં ફેરફાર કે બીમારી કારણ હોઈ શકે?';
  }

  @override
  String reflectionPeriodPrompt(int actual, int usual) {
    return 'આ પિરિયડ ($actual દિવસ) તમારા સામાન્ય $usual દિવસથી અલગ લાગે છે — શું તણાવ, મુસાફરી, ઊંઘમાં ફેરફાર કે બીમારી કારણ હોઈ શકે?';
  }

  @override
  String get reflectionTagStress => 'તણાવ';

  @override
  String get reflectionTagTravel => 'મુસાફરી';

  @override
  String get reflectionTagSleep => 'ઊંઘમાં ફેરફાર';

  @override
  String get reflectionTagIllness => 'બીમારી';

  @override
  String get reflectionTagRoutine => 'દિનચર્યા';

  @override
  String get reflectionSaved => 'આ ચક્રની નોંધમાં સાચવ્યું';

  @override
  String get calendarTitle => 'કૅલેન્ડર';

  @override
  String get calendarEditHint => 'પિરિયડ તારીખ ઉમેરવા/હટાવવા ટૅપ કરો';

  @override
  String get calendarViewHint => 'લૉગ જોવા કે બદલવા કોઈ પણ દિવસ ટૅપ કરો';

  @override
  String get editPeriod => 'ફેરફાર';

  @override
  String get done => 'પૂર્ણ';

  @override
  String get testsTitle => 'LH સ્ટ્રિપ સ્કેનર';

  @override
  String get testsSubtitle => '100% ઑન-ડિવાઈસ T/C વિશ્લેષણ · લો / હાઈ / પીક';

  @override
  String get alignStripHint => 'સ્ટ્રિપને ફ્રેમમાં સીધી ગોઠવો';

  @override
  String get camera => 'કેમેરા';

  @override
  String get gallery => 'ગેલેરી';

  @override
  String get manualTcEntry => 'મેન્યુઅલ T/C રીડિંગ દાખલ કરો';

  @override
  String get stripGalleryTitle => 'સ્ટ્રિપ સરખામણી ગેલેરી';

  @override
  String savedCount(int count) {
    return '$count સાચવેલા';
  }

  @override
  String get noLhTests => 'હજી કોઈ LH ટેસ્ટ નથી';

  @override
  String get noLhTestsSub =>
      'લો (<0.50) · હાઈ (0.50–0.99) · પીક (≥1.00)\nપીક ટેસ્ટથી ઓવ્યુલેશન દિવસ આપમેળે બદલાય છે.';

  @override
  String get settingsTitle => 'સેટિંગ્સ';

  @override
  String get settingsSubtitle => 'ભાષા, થીમ, ગોપનીયતા અને રિમાઇન્ડર';

  @override
  String get profileAndMode => 'પ્રોફાઇલ અને મોડ';

  @override
  String get displayName => 'નામ';

  @override
  String get displayNameUnset => 'સેટ નથી (સામાન્ય અભિવાદન)';

  @override
  String get estimatedDueDate => 'અંદાજિત ડ્યુ ડેટ';

  @override
  String get languageTitle => 'ભાષા';

  @override
  String get languageSubtitle => 'તરત ભાષા બદલો · સ્થાનિક રીતે સાચવેલ';

  @override
  String get appearanceTitle => 'દેખાવ અને થીમ';

  @override
  String get appearanceSubtitle => 'લાઇવ થીમ બદલો, ફોનમાં સુરક્ષિત';

  @override
  String get useFahrenheit => 'ફેરનહિટ (°F) વાપરો';

  @override
  String get showingF => 'હાલ °F બતાવે છે';

  @override
  String get showingC => 'હાલ °C બતાવે છે';

  @override
  String get cycleDefaultsTitle => 'ચક્ર ડિફોલ્ટ';

  @override
  String get cycleLengthLabel => 'ચક્ર લંબાઈ';

  @override
  String get periodLengthLabel => 'પિરિયડ લંબાઈ';

  @override
  String get lutealPhaseLabel => 'લ્યુટિયલ તબક્કો';

  @override
  String daysUnit(int days) {
    return '$days દિવસ';
  }

  @override
  String get privacyTitle => 'ગોપનીયતા અને લોક';

  @override
  String get pinEnabled => 'PIN લોક ચાલુ છે';

  @override
  String get setPin => '4-અંકનો PIN સેટ કરો';

  @override
  String get pinEnabledSub => 'બદલવા કે હટાવવા ટૅપ કરો';

  @override
  String get pinDisabledSub => 'એપ ખોલતા સુરક્ષા';

  @override
  String get biometricUnlock => 'બાયોમેટ્રિક અનલોક';

  @override
  String get biometricSub => 'ફિંગરપ્રિન્ટ / ફેસ અનલોક';

  @override
  String get remindersTitle => 'સ્માર્ટ લોકલ રિમાઇન્ડર';

  @override
  String get remindersSubtitle => 'ફક્ત તમારા ફોનમાં ખાનગી રીતે ગોઠવેલ';

  @override
  String get reminderRestockTitle => 'બેગ તૈયાર રાખો';

  @override
  String get reminderRestockSub => 'પિરિયડના 2 દિવસ પહેલાં હળવી સૂચના';

  @override
  String get reminderPeriodTitle => 'આગામી પિરિયડ';

  @override
  String reminderPeriodSub(int days) {
    return 'શરૂઆતથી $days દિવસ પહેલાં';
  }

  @override
  String get reminderFertileTitle => 'ફર્ટાઈલ વિન્ડો શરૂઆત';

  @override
  String get reminderFertileSub => 'ફર્ટાઈલ વિન્ડો શરૂ થાય ત્યારે સૂચના';

  @override
  String get reminderBbtTitle => 'દૈનિક BBT લૉગિંગ';

  @override
  String reminderBbtSub(String time) {
    return 'દરરોજ સવારે $time વાગ્યે';
  }

  @override
  String changeTime(String time) {
    return 'સમય બદલો ($time)';
  }

  @override
  String get offlineBadge =>
      'Rosava v2.0.1 · સંપૂર્ણ ઑફલાઇન.\nકોઈ INTERNET પરવાનગી નથી, કોઈ ક્લાઉડ, જાહેરાત કે ટ્રેકિંગ નથી.';

  @override
  String get themePinkCoral => 'પિંક કોરલ';

  @override
  String get themePinkCoralSub => 'ગરમ બ્લશ અને કોરલ રોઝ';

  @override
  String get themeLavender => 'લૅવેન્ડર અને વ્હાઈટ';

  @override
  String get themeLavenderSub => 'સ્વચ્છ સફેદ અને હળવા લિલેક રંગ';

  @override
  String get themeSoftSage => 'સોફ્ટ સેજ';

  @override
  String get themeSoftSageSub => 'તાજો મિન્ટ-યુકેલિપ્ટસ અને સફેદ';

  @override
  String get themeWarmPeach => 'વોર્મ પીચ';

  @override
  String get themeWarmPeachSub => 'હળવું સનસેટ અને ટેરાકોટા';

  @override
  String get themeMidnightPlum => 'મિડનાઇટ પ્લમ';

  @override
  String get themeMidnightPlumSub => 'OLED ડાર્ક અને સ્પષ્ટ ચાર્ટ રંગો';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get save => 'સાચવો';

  @override
  String get saveLog => 'લૉગ સાચવો';

  @override
  String get dailyLogTitle => 'દૈનિક લૉગ';

  @override
  String get menstrualFlow => 'માસિક ફ્લો';

  @override
  String get cervicalMucus => 'સર્વાઈકલ મ્યુકસ';

  @override
  String get bbtLabel => 'બેસલ બોડી ટેમ્પરેચર (BBT)';

  @override
  String get physicalSymptoms => 'શારીરિક લક્ષણો';

  @override
  String get pregnancySymptoms => 'ગર્ભાવસ્થાનાં લક્ષણો';

  @override
  String get moods => 'મૂડ';

  @override
  String get intimacy => 'ઇન્ટિમેસી';

  @override
  String get notes => 'નોંધ';

  @override
  String get notesHint => 'ખાનગી નોંધ ઉમેરો (ફક્ત આ ફોનમાં સાચવેલ)...';

  @override
  String pregTrimester(int num) {
    return 'ત્રિમાસિક $num';
  }

  @override
  String pregDaysLeft(int days) {
    return '$days દિવસ બાકી';
  }

  @override
  String pregDueDateLine(String date) {
    return 'અંદાજિત ડ્યુ ડેટ: $date';
  }

  @override
  String pregCalendarSub(String date) {
    return 'ડ્યુ ડેટ $date';
  }

  @override
  String get pregDueDateAction => 'ડ્યુ ડેટ';

  @override
  String get pregUpdateInSettings => 'સેટિંગ્સમાં બદલો';

  @override
  String get logToday => 'આજે નોંધો';

  @override
  String get backupTitle => 'બેકઅપ અને રીસ્ટોર';

  @override
  String get backupSubtitle =>
      'તમારો ડેટા સ્થાનિક JSON ફાઇલ તરીકે સાચવો અથવા રીસ્ટોર કરો';

  @override
  String lastBackedUp(String date) {
    return 'છેલ્લું બેકઅપ: $date';
  }

  @override
  String get lastBackedUpNever => 'છેલ્લું બેકઅપ: ક્યારેય નહીં';

  @override
  String get backupOverdueBadge =>
      '30+ દિવસથી કોઈ બેકઅપ લેવામાં આવ્યું નથી. ડેટા સુરક્ષિત રાખવા કૉપિ સાચવો.';

  @override
  String get dismiss => 'કાઢો';

  @override
  String get exportBackup => 'બેકઅપ એક્સપોર્ટ';

  @override
  String get restoreBackup => 'બેકઅપ રીસ્ટોર';

  @override
  String get backupExportedSnack => 'બેકઅપ ફાઇલ સ્થાનિક રીતે સાચવવા તૈયાર છે.';

  @override
  String get backupExportFailedSnack =>
      'બેકઅપ એક્સપોર્ટ થઈ શક્યું નહીં. ફરી પ્રયાસ કરો.';

  @override
  String backupInvalidSnack(String reason) {
    return 'અમાન્ય બેકઅપ ફાઇલ: $reason';
  }

  @override
  String get restoreConfirmTitle => 'બેકઅપ રીસ્ટોર કરશો?';

  @override
  String restoreConfirmBody(int cycles, int logs) {
    String _temp0 = intl.Intl.pluralLogic(
      cycles,
      locale: localeName,
      other: 'સાયકલ',
      one: 'સાયકલ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      logs,
      locale: localeName,
      other: 'લૉગ',
      one: 'લૉગ',
    );
    return 'આનાથી $cycles $_temp0 અને $logs $_temp1 રીસ્ટોર થશે અને આ ફોનનો હાલનો ડેટા બદલાશે.';
  }

  @override
  String get restoreAction => 'રીસ્ટોર કરો';

  @override
  String get restoreSuccessSnack => 'બેકઅપ સફળતાપૂર્વક રીસ્ટોર થઈ ગયું.';

  @override
  String get restoreFailedSnack =>
      'બેકઅપ રીસ્ટોર થઈ શક્યું નહીં. તમારો હાલનો ડેટા સુરક્ષિત છે.';

  @override
  String get storageSaveFailedSnack =>
      'ફેરફાર સાચવી શકાયા નહીં. અગાઉની સ્થિતિ પાછી લાવવામાં આવી.';

  @override
  String get emptyHomeBody =>
      'સાયકલની આગાહી અને ફર્ટાઇલ વિન્ડો જોવા તમારો પહેલો પીરિયડ લૉગ કરો.';

  @override
  String get emptyCalendarBody =>
      'કૅલેન્ડર પર આગાહી અને ફર્ટાઇલ દિવસો જોવા પહેલો પીરિયડ લૉગ કરો.';

  @override
  String get emptyBbtLhBody =>
      'અહીં ગ્રાફ જોવા સવારનું BBT લૉગ કરો અથવા LH સ્ટ્રિપ સ્કેન કરો.';

  @override
  String get emptyHistoryBody =>
      'સાયકલ લંબાઈ અને અવધિના વલણો જોવા ઓછામાં ઓછા બે પીરિયડ લૉગ કરો.';

  @override
  String get emptyPatternsAction => 'દૈનિક લૉગ ખોલો';

  @override
  String get emptyTestsBody =>
      'તમારો LH સર્જ ટ્રેક કરવા અને ઓવ્યુલેશન ચોક્કસ કરવા પહેલી સ્ટ્રિપ સ્કેન કરો.';

  @override
  String get scanFirstLhStrip => 'પહેલી સ્ટ્રિપ સ્કેન કરો';

  @override
  String get todayLabel => 'આજે';
}
