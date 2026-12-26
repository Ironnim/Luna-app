// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Rosava';

  @override
  String get navHome => 'होम';

  @override
  String get navCalendar => 'कैलेंडर';

  @override
  String get navCharts => 'चार्ट';

  @override
  String get navTests => 'टेस्ट';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get goodMorning => 'सुप्रभात';

  @override
  String get goodAfternoon => 'शुभ दोपहर';

  @override
  String get goodEvening => 'शुभ संध्या';

  @override
  String greetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get nightModeToggleTooltip => 'नाइट मोड बदलें';

  @override
  String get switchMode => 'बदलें';

  @override
  String get chooseFocusTitle => 'अपना लक्ष्य चुनें';

  @override
  String get chooseFocusSubtitle =>
      'आपका डैशबोर्ड, चार्ट और सुझाव तुरंत बदल जाते हैं।';

  @override
  String get modeTrackTitle => 'चक्र ट्रैक करें';

  @override
  String get modeTrackDesc => 'पीरियड काउंटडाउन, रुझान और दैनिक लॉग';

  @override
  String get modeTtcTitle => 'गर्भधारण की कोशिश (TTC)';

  @override
  String get modeTtcDesc => 'LH स्ट्रिप स्कैनर, BBT बदलाव और पीक फर्टिलिटी';

  @override
  String get modePregnancyTitle => 'गर्भावस्था';

  @override
  String get modePregnancyDesc => 'साप्ताहिक विकास, तिमाही और ड्यू-डेट ट्रैकर';

  @override
  String get curveTitle => 'चक्र और हार्मोन कर्व';

  @override
  String get curveTitleTtc => 'LH और हार्मोन कर्व';

  @override
  String curveSubtitle(String phase, int days) {
    return '$phase · $days दिनों का चक्र';
  }

  @override
  String get legendPeriod => 'पीरियड';

  @override
  String get legendEstrogen => 'एस्ट्रोजन';

  @override
  String get legendFertile => 'फर्टाइल विंडो';

  @override
  String get legendOvulation => 'ओव्यूलेशन';

  @override
  String get legendLhPeak => 'LH पीक';

  @override
  String get legendProgesterone => 'प्रोजेस्टेरोन';

  @override
  String get legendPredicted => 'अनुमानित';

  @override
  String dayPill(int day) {
    return 'दिन $day';
  }

  @override
  String get phasePeriod => 'पीरियड';

  @override
  String get phaseFollicular => 'फॉलिक्युलर';

  @override
  String get phaseFertile => 'फर्टाइल विंडो';

  @override
  String get phaseOvulation => 'ओव्यूलेशन दिन';

  @override
  String get phaseLuteal => 'ल्यूटियल चरण';

  @override
  String get axisFoll => 'फॉल.';

  @override
  String get axisLuteal => 'ल्यूट.';

  @override
  String insightPeriodDay(int day) {
    return 'पीरियड का दिन $day';
  }

  @override
  String insightPeriodSub(String date) {
    return 'आराम करें, पानी पिएं और फ्लो दर्ज करें। अगला ओव्यूलेशन लगभग $date।';
  }

  @override
  String get insightOvulation => 'ओव्यूलेशन दिन';

  @override
  String get insightOvulationTtc => 'उच्चतम फर्टिलिटी · ओव्यूलेशन';

  @override
  String insightOvulationSub(String date) {
    return 'सबसे अधिक उपजाऊ दिन। अगला अनुमानित पीरियड: $date।';
  }

  @override
  String insightDaysToOvulation(int days) {
    return 'ओव्यूलेशन में $days दिन';
  }

  @override
  String get insightFertileActive => 'फर्टाइल विंडो सक्रिय';

  @override
  String insightFertileSub(String start, String end) {
    return 'आप अपनी फर्टाइल विंडो ($start–$end) में हैं।';
  }

  @override
  String get insightFertileTtcSub =>
      'LH पीक पकड़ने के लिए सुबह और दोपहर स्ट्रिप स्कैन करें।';

  @override
  String insightFollicularSub(String date) {
    return 'अनुमानित फर्टाइल विंडो $date से शुरू होगी।';
  }

  @override
  String insightPeriodInDays(int days) {
    return 'पीरियड में $days दिन';
  }

  @override
  String get insightPeriodExpectedSoon => 'पीरियड जल्द संभावित';

  @override
  String insightLutealSub(int cycle, int period) {
    return 'औसत चक्र: $cycle दिन · पीरियड: $period दिन।';
  }

  @override
  String get irregularBadge => 'अनियमित';

  @override
  String irregularBufferNote(String note) {
    return '$note · फर्टाइल बफर बढ़ाया गया (±1 दिन)';
  }

  @override
  String get ovSourceConfirmed => 'LH पीक और BBT बदलाव से ओव्यूलेशन की पुष्टि';

  @override
  String get ovSourceLh => 'LH पीक स्ट्रिप के अनुसार समायोजित';

  @override
  String get ovSourceBbt => 'BBT 3-ओवर-6 बदलाव के अनुसार समायोजित';

  @override
  String ovSourcePredicted(int cycle, int period) {
    return 'औसत: $cycle दिन चक्र · $period दिन पीरियड';
  }

  @override
  String get nowWhatHeader => 'अब क्या करें?';

  @override
  String get whatDoesThisMean => 'इसका क्या मतलब है? →';

  @override
  String get learnMoreHormones => 'आपके हार्मोन क्या कर रहे हैं';

  @override
  String get learnMoreSymptoms => 'सामान्य लक्षण क्यों होते हैं';

  @override
  String get learnMoreNormal => 'क्या सामान्य माना जाता है';

  @override
  String get gotItButton => 'समझ गया';

  @override
  String get phasePeriodSummary =>
      'गर्भाशय की परत बाहर निकलती है और हार्मोन स्तर सबसे शांत अवस्था में होते हैं।';

  @override
  String get phasePeriodTip1 =>
      'गर्म पेय, आयरन युक्त भोजन और हल्की सैर को प्राथमिकता दें।';

  @override
  String get phasePeriodTip2 =>
      'रोज़ फ्लो दर्ज करें ताकि औसत अवधि और सटीक बने।';

  @override
  String get phasePeriodHormones =>
      'चक्र के पहले दिन एस्ट्रोजन और प्रोजेस्टेरोन कम होते हैं, जिससे ब्लीडिंग शुरू होती है। दिन 3–5 तक FSH नए फॉलिकल तैयार करता है।';

  @override
  String get phasePeriodSymptoms =>
      'शुरुआती 1–2 दिनों में प्रोस्टाग्लैंडिन के कारण हल्की ऐंठन, कमर दर्द या थकान महसूस हो सकती है।';

  @override
  String get phasePeriodNormal =>
      'आमतौर पर पीरियड 2–7 दिन चलते हैं। बहुत तेज़ दर्द या असामान्य ब्लीडिंग पर डॉक्टर से सलाह लें।';

  @override
  String get phaseFollicularSummary =>
      'बढ़ता एस्ट्रोजन आपकी ऊर्जा, फोकस और मूड को बेहतर बनाता है।';

  @override
  String get phaseFollicularTip1 =>
      'अच्छे वर्कआउट, प्लानिंग और नए कामों के लिए बढ़िया समय।';

  @override
  String get phaseFollicularTip2 =>
      'सर्वाइकल म्यूकस के सूखे से क्रीमी या पानी जैसा होने पर ध्यान दें।';

  @override
  String get phaseFollicularHormones =>
      'एस्ट्रोजन धीरे-धीरे बढ़ता है और गर्भाशय की परत तैयार होती है, जबकि FSH एक मुख्य अंडाणु परिपक्व करता है।';

  @override
  String get phaseFollicularSymptoms =>
      'सूजन कम होती है और त्वचा व मूड अक्सर हल्का और तरोताज़ा लगता है।';

  @override
  String get phaseFollicularNormal =>
      'यह चरण हर किसी में अलग अवधि (अक्सर 10–20 दिन) का हो सकता है।';

  @override
  String get phaseOvulationSummary =>
      'एस्ट्रोजन शिखर पर है और LH उछाल अंडाणु निकलने का संकेत देता है।';

  @override
  String get phaseOvulationTip1 =>
      'TTC मोड में पीक पकड़ने के लिए दिन में 1–2 बार LH स्ट्रिप स्कैन करें।';

  @override
  String get phaseOvulationTip2 =>
      'सटीक समय के लिए पानी जैसा या एग-व्हाइट म्यूकस दर्ज करें।';

  @override
  String get phaseOvulationHormones =>
      'एस्ट्रोजन के शिखर के बाद LH तेज़ी से बढ़ता है और लगभग 24–36 घंटे में अंडाणु निकलता है।';

  @override
  String get phaseOvulationSymptoms =>
      'बढ़ी हुई ऊर्जा/इच्छा, खिंचाव वाला म्यूकस या एक तरफ हल्का दर्द सामान्य है।';

  @override
  String get phaseOvulationNormal =>
      'अंडाणु लगभग 12–24 घंटे जीवित रहता है, जबकि शुक्राणु 5 दिन तक—इसलिए 6 दिन की फर्टाइल विंडो बनती है।';

  @override
  String get phaseLutealSummary =>
      'प्रोजेस्टेरोन बढ़कर शांत आराम और स्थिर तापमान में मदद करता है।';

  @override
  String get phaseLutealTip1 =>
      'संतुलित भोजन, मैग्नीशियम युक्त स्नैक्स और नियमित नींद लें।';

  @override
  String get phaseLutealTip2 =>
      'पीरियड से पहले के पैटर्न समझने के लिए ऐंठन व मूड लॉग करें।';

  @override
  String get phaseLutealHormones =>
      'ओव्यूलेशन के बाद प्रोजेस्टेरोन बढ़ता है, जिससे सुबह का तापमान (BBT) हल्का ऊपर रहता है।';

  @override
  String get phaseLutealSymptoms =>
      'सूजन, क्रेविंग, स्तनों में हल्की कोमलता या मूड बदलना हार्मोन बदलाव के कारण होता है।';

  @override
  String get phaseLutealNormal =>
      'स्वस्थ ल्यूटियल चरण अक्सर 10–16 दिन का होता है और लगभग एक जैसा रहता है।';

  @override
  String get quickActions => 'त्वरित कार्य';

  @override
  String get logPeriod => 'पीरियड दर्ज करें';

  @override
  String startPeriodSubtitle(int days) {
    return 'शुरू करें · सामान्य $days दिन चिह्नित होंगे';
  }

  @override
  String activePeriodTitle(int day, int total) {
    return 'पीरियड · दिन $day / $total';
  }

  @override
  String get activePeriodTapHint => 'आज का फ्लो और लक्षण दर्ज करें';

  @override
  String get noBleedingEnded => 'ब्लीडिंग बंद / खत्म';

  @override
  String get stillBleedingTitle => 'अभी भी ब्लीडिंग? +1 दिन';

  @override
  String stillBleedingSubtitle(String date, int day) {
    return 'केवल $date जोड़ता है (दिन $day)';
  }

  @override
  String get scanLhShort => 'LH स्कैन';

  @override
  String get logBbtShort => 'BBT दर्ज';

  @override
  String get dailyLogsShort => 'दैनिक लॉग';

  @override
  String get autoTcRatio => 'ऑटो T/C';

  @override
  String lastTc(String ratio) {
    return 'अंतिम $ratio';
  }

  @override
  String get morningTemp => 'सुबह का ताप';

  @override
  String get editEntries => 'संपादित करें';

  @override
  String get flowCmMood => 'फ्लो, मूड';

  @override
  String get intimacyNotes => 'इंटिमेसी और नोट्स';

  @override
  String loggedIntimacy(String label) {
    return 'दर्ज: $label';
  }

  @override
  String tapToLogIntimacy(String date) {
    return '$date के लिए इंटिमेसी दर्ज करें';
  }

  @override
  String latestLhStrip(String tag) {
    return 'नवीनतम LH स्ट्रिप · $tag';
  }

  @override
  String latestLhStripSub(String ratio, String date) {
    return '$date को T/C $ratio';
  }

  @override
  String get compare => 'तुलना';

  @override
  String get timerChipLabel => 'टाइमर';

  @override
  String timerActiveLabel(String remaining) {
    return 'टाइमर · $remaining';
  }

  @override
  String get timerSheetTitle => 'पैड / टैम्पोन / कप टाइमर';

  @override
  String get timerSheetSubtitle => 'समय पर बदलने के लिए निजी लोकल रिमाइंडर।';

  @override
  String timerHoursOption(int hours) {
    return '$hours घंटे';
  }

  @override
  String get timerCancel => 'सक्रिय टाइमर रद्द करें';

  @override
  String timerStartedSnack(int hours) {
    return '$hours घंटे बाद का रिमाइंडर सेट हुआ।';
  }

  @override
  String get timerCanceledSnack => 'टाइमर रद्द कर दिया गया।';

  @override
  String get timerNotifTitle => 'Rosava · बदलने का समय';

  @override
  String timerNotifBody(int hours) {
    return 'प्यारा रिमाइंडर: $hours घंटे हो गए हैं—कृपया पैड, टैम्पोन या कप जांचें।';
  }

  @override
  String get restockNotifTitle => 'Rosava · सामान साथ रखें';

  @override
  String get restockNotifBody =>
      'लगभग 2 दिनों में पीरियड संभावित — ज़रूरी सामान तैयार रखें।';

  @override
  String get periodNotifTitle => 'Rosava · पीरियड रिमाइंडर';

  @override
  String periodNotifBody(int days) {
    return 'आपका पीरियड लगभग $days दिनों में शुरू हो सकता है।';
  }

  @override
  String get fertileNotifTitle => 'Rosava · फर्टाइल विंडो';

  @override
  String get fertileNotifBody =>
      'आपकी अनुमानित फर्टाइल विंडो आज शुरू हो रही है।';

  @override
  String get bbtNotifTitle => 'Rosava · सुबह का BBT';

  @override
  String get bbtNotifBody => 'बिस्तर छोड़ने से पहले अपना तापमान दर्ज करें।';

  @override
  String get chartsTitle => 'चार्ट और रुझान';

  @override
  String get chartsSubtitle => 'BBT बदलाव, LH उछाल और इतिहास';

  @override
  String get bbtLhOverlay => 'BBT + LH ओवरले';

  @override
  String coverlineDetected(String temp) {
    return 'कवरलाइन $temp · बदलाव मिला';
  }

  @override
  String get coverlineHint => '3-ओवर-6 नियम तापमान बदलाव पहचानता है';

  @override
  String get keyCoverlineShift => 'कवरलाइन / शिफ्ट';

  @override
  String get keyLhPeak => 'LH पीक (≥1.0)';

  @override
  String get keyLhHigh => 'LH हाई (0.5–0.99)';

  @override
  String get avgCycle => 'औसत चक्र';

  @override
  String get avgPeriod => 'औसत पीरियड';

  @override
  String get irregularLabel => 'अनियमित';

  @override
  String get flaggedLabel => 'चिह्नित';

  @override
  String get regularLabel => 'नियमित';

  @override
  String lutealApprox(int days) {
    return 'ल्यूटियल ~$days दिन';
  }

  @override
  String get cycleHistoryTitle => 'चक्र लंबाई और पीरियड इतिहास';

  @override
  String get cycleHistorySubtitle =>
      'रंगीन पट्टी 21–35 दिन दर्शाती है। \"!\" अनियमित चक्र बताता है।';

  @override
  String get recentCyclesTitle => 'हाल के चक्र';

  @override
  String cycleFlowSummary(int cycle, int period) {
    return '$cycle दिन · $period दिन फ्लो';
  }

  @override
  String get cyclePatternsTitle => 'चक्र पैटर्न';

  @override
  String get cyclePatternsEmpty =>
      'कुछ चक्रों तक रोज़ लक्षण दर्ज करते रहें, Rosava यहां आसान पैटर्न दिखाएगा।';

  @override
  String patternPrePeriod(String symptoms, int count, int total) {
    return '$symptoms अक्सर पीरियड से 1–2 दिन पहले दिखते हैं ($total में से $count चक्र)।';
  }

  @override
  String patternPeriodLength(int days) {
    return 'हाल के चक्रों में आपका पीरियड औसतन $days दिन चला है।';
  }

  @override
  String patternOvulationTiming(int day) {
    return 'आपके फर्टाइल संकेत चक्र के दिन $day के आसपास दिखते हैं।';
  }

  @override
  String patternSteady(int days) {
    return 'आपके हाल के चक्र लगभग $days दिनों के साथ स्थिर रहे हैं।';
  }

  @override
  String get reflectionTitle => 'यह चक्र अलग क्यों है?';

  @override
  String reflectionPrompt(int actual, int usual) {
    return 'यह चक्र ($actual दिन) आपके सामान्य $usual दिनों से अलग लग रहा है — क्या तनाव, यात्रा, नींद में बदलाव या बीमारी कारण हो सकते हैं?';
  }

  @override
  String reflectionPeriodPrompt(int actual, int usual) {
    return 'यह पीरियड ($actual दिन) आपके सामान्य $usual दिनों से अलग लग रहा है — क्या तनाव, यात्रा, नींद में बदलाव या बीमारी कारण हो सकते हैं?';
  }

  @override
  String get reflectionTagStress => 'तनाव';

  @override
  String get reflectionTagTravel => 'यात्रा';

  @override
  String get reflectionTagSleep => 'नींद में बदलाव';

  @override
  String get reflectionTagIllness => 'बीमारी';

  @override
  String get reflectionTagRoutine => 'दिनचर्या';

  @override
  String get reflectionSaved => 'इस चक्र के नोट में सेव किया गया';

  @override
  String get calendarTitle => 'कैलेंडर';

  @override
  String get calendarEditHint => 'पीरियड दिन जोड़ने/हटाने के लिए टैप करें';

  @override
  String get calendarViewHint =>
      'लॉग देखने या बदलने के लिए किसी भी दिन टैप करें';

  @override
  String get editPeriod => 'संपादित करें';

  @override
  String get done => 'हो गया';

  @override
  String get testsTitle => 'LH स्ट्रिप स्कैनर';

  @override
  String get testsSubtitle => '100% ऑन-डिवाइस T/C विश्लेषण · लो / हाई / पीक';

  @override
  String get alignStripHint => 'स्ट्रिप को फ्रेम के बीच सीधा रखें';

  @override
  String get camera => 'कैमरा';

  @override
  String get gallery => 'गैलरी';

  @override
  String get manualTcEntry => 'मैनुअल T/C रीडिंग दर्ज करें';

  @override
  String get stripGalleryTitle => 'स्ट्रिप तुलना गैलरी';

  @override
  String savedCount(int count) {
    return '$count सहेजे गए';
  }

  @override
  String get noLhTests => 'अभी कोई LH टेस्ट नहीं है';

  @override
  String get noLhTestsSub =>
      'लो (<0.50) · हाई (0.50–0.99) · पीक (≥1.00)\nपीक टेस्ट से ओव्यूलेशन दिन अपने-आप अपडेट होता है।';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsSubtitle => 'भाषा, थीम, गोपनीयता और रिमाइंडर';

  @override
  String get profileAndMode => 'प्रोफ़ाइल और मोड';

  @override
  String get displayName => 'नाम';

  @override
  String get displayNameUnset => 'सेट नहीं है (सामान्य अभिवादन)';

  @override
  String get estimatedDueDate => 'अनुमानित ड्यू डेट';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get languageSubtitle => 'तुरंत भाषा बदलें · स्थानीय रूप से सेव';

  @override
  String get appearanceTitle => 'थीम और रंग';

  @override
  String get appearanceSubtitle => 'तुरंत लाइव थीम बदलें, डिवाइस पर सुरक्षित';

  @override
  String get useFahrenheit => 'फ़ारेनहाइट (°F) उपयोग करें';

  @override
  String get showingF => 'अभी °F दिख रहा है';

  @override
  String get showingC => 'अभी °C दिख रहा है';

  @override
  String get cycleDefaultsTitle => 'चक्र डिफ़ॉल्ट';

  @override
  String get cycleLengthLabel => 'चक्र अवधि';

  @override
  String get periodLengthLabel => 'पीरियड अवधि';

  @override
  String get lutealPhaseLabel => 'ल्यूटियल चरण';

  @override
  String daysUnit(int days) {
    return '$days दिन';
  }

  @override
  String get privacyTitle => 'गोपनीयता और लॉक';

  @override
  String get pinEnabled => 'PIN लॉक चालू है';

  @override
  String get setPin => '4-अंकों का PIN सेट करें';

  @override
  String get pinEnabledSub => 'बदलने या हटाने के लिए टैप करें';

  @override
  String get pinDisabledSub => 'ऐप खोलने पर सुरक्षा';

  @override
  String get biometricUnlock => 'बायोमेट्रिक अनलॉक';

  @override
  String get biometricSub => 'फ़िंगरप्रिंट / फेस अनलॉक';

  @override
  String get remindersTitle => 'स्मार्ट लोकल रिमाइंडर';

  @override
  String get remindersSubtitle => 'केवल आपके फ़ोन पर निजी तौर पर सेट';

  @override
  String get reminderRestockTitle => 'सामान साथ रखें';

  @override
  String get reminderRestockSub => 'पीरियड से 2 दिन पहले हल्का अलर्ट';

  @override
  String get reminderPeriodTitle => 'आगामी पीरियड';

  @override
  String reminderPeriodSub(int days) {
    return 'शुरू होने से $days दिन पहले';
  }

  @override
  String get reminderFertileTitle => 'फर्टाइल विंडो शुरुआत';

  @override
  String get reminderFertileSub => 'फर्टाइल विंडो शुरू होने पर अलर्ट';

  @override
  String get reminderBbtTitle => 'दैनिक BBT लॉगिंग';

  @override
  String reminderBbtSub(String time) {
    return 'हर सुबह $time बजे';
  }

  @override
  String changeTime(String time) {
    return 'समय बदलें ($time)';
  }

  @override
  String get offlineBadge =>
      'Rosava v2.0.1 · पूरी तरह ऑफ़लाइन।\nकोई INTERNET अनुमति नहीं, कोई क्लाउड, विज्ञापन या ट्रैकिंग नहीं।';

  @override
  String get themePinkCoral => 'पिंक कोरल';

  @override
  String get themePinkCoralSub => 'गर्म ब्लश और कोरल रोज़';

  @override
  String get themeLavender => 'लैवेंडर और व्हाइट';

  @override
  String get themeLavenderSub => 'साफ़ सफ़ेद और हल्के लिलैक रंग';

  @override
  String get themeSoftSage => 'सॉफ्ट सेज';

  @override
  String get themeSoftSageSub => 'ताज़ा मिंट-यूकेलिप्टस और क्रीम व्हाइट';

  @override
  String get themeWarmPeach => 'वॉर्म पीच';

  @override
  String get themeWarmPeachSub => 'हल्का सनसेट और टेराकोटा';

  @override
  String get themeMidnightPlum => 'मिडनाइट प्लम';

  @override
  String get themeMidnightPlumSub => 'OLED डार्क और स्पष्ट चार्ट रंग';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सेव करें';

  @override
  String get saveLog => 'लॉग सेव करें';

  @override
  String get dailyLogTitle => 'दैनिक लॉग';

  @override
  String get menstrualFlow => 'मासिक फ्लो';

  @override
  String get cervicalMucus => 'सर्वाइकल म्यूकस';

  @override
  String get bbtLabel => 'बेसल बॉडी टेम्परेचर (BBT)';

  @override
  String get physicalSymptoms => 'शारीरिक लक्षण';

  @override
  String get pregnancySymptoms => 'गर्भावस्था के लक्षण';

  @override
  String get moods => 'मूड';

  @override
  String get intimacy => 'इंटिमेसी';

  @override
  String get notes => 'नोट्स';

  @override
  String get notesHint => 'निजी नोट जोड़ें (केवल इस डिवाइस पर सेव)...';

  @override
  String pregTrimester(int num) {
    return 'तिमाही $num';
  }

  @override
  String pregDaysLeft(int days) {
    return '$days दिन शेष';
  }

  @override
  String pregDueDateLine(String date) {
    return 'अनुमानित ड्यू डेट: $date';
  }

  @override
  String pregCalendarSub(String date) {
    return 'ड्यू डेट $date';
  }

  @override
  String get pregDueDateAction => 'ड्यू डेट';

  @override
  String get pregUpdateInSettings => 'सेटिंग्स में बदलें';

  @override
  String get logToday => 'आज दर्ज करें';

  @override
  String get backupTitle => 'बैकअप और रीस्टोर';

  @override
  String get backupSubtitle =>
      'अपना डेटा स्थानीय JSON फ़ाइल के रूप में सेव या रीस्टोर करें';

  @override
  String lastBackedUp(String date) {
    return 'अंतिम बैकअप: $date';
  }

  @override
  String get lastBackedUpNever => 'अंतिम बैकअप: कभी नहीं';

  @override
  String get backupOverdueBadge =>
      '30+ दिनों से कोई बैकअप नहीं लिया गया। डेटा सुरक्षित रखने के लिए कॉपी सेव करें।';

  @override
  String get dismiss => 'हटाएँ';

  @override
  String get exportBackup => 'बैकअप एक्सपोर्ट करें';

  @override
  String get restoreBackup => 'बैकअप रीस्टोर करें';

  @override
  String get backupExportedSnack => 'बैकअप फ़ाइल सेव करने के लिए तैयार है।';

  @override
  String get backupExportFailedSnack =>
      'बैकअप एक्सपोर्ट नहीं हो सका। कृपया पुनः प्रयास करें।';

  @override
  String backupInvalidSnack(String reason) {
    return 'अमान्य बैकअप फ़ाइल: $reason';
  }

  @override
  String get restoreConfirmTitle => 'बैकअप रीस्टोर करें?';

  @override
  String restoreConfirmBody(int cycles, int logs) {
    String _temp0 = intl.Intl.pluralLogic(
      cycles,
      locale: localeName,
      other: 'साइकिल',
      one: 'साइकिल',
    );
    String _temp1 = intl.Intl.pluralLogic(
      logs,
      locale: localeName,
      other: 'लॉग',
      one: 'लॉग',
    );
    return 'इससे $cycles $_temp0 और $logs $_temp1 रीस्टोर होंगे और इस डिवाइस का मौजूदा डेटा बदल जाएगा।';
  }

  @override
  String get restoreAction => 'रीस्टोर करें';

  @override
  String get restoreSuccessSnack => 'बैकअप सफलतापूर्वक रीस्टोर हो गया।';

  @override
  String get restoreFailedSnack =>
      'बैकअप रीस्टोर नहीं हो सका। आपका मौजूदा डेटा सुरक्षित है।';

  @override
  String get storageSaveFailedSnack =>
      'बदलाव सेव नहीं हो सके। पिछली स्थिति वापस ला दी गई है।';

  @override
  String get emptyHomeBody =>
      'साइकिल पूर्वानुमान और फ़र्टाइल विंडो देखने के लिए अपना पहला पीरियड लॉग करें।';

  @override
  String get emptyCalendarBody =>
      'कैलेंडर पर पूर्वानुमान और फ़र्टाइल दिन देखने के लिए पहला पीरियड लॉग करें।';

  @override
  String get emptyBbtLhBody =>
      'यहाँ ग्राफ़ देखने के लिए सुबह का BBT लॉग करें या LH स्ट्रिप स्कैन करें।';

  @override
  String get emptyHistoryBody =>
      'साइकिल की लंबाई और अवधि के रुझान देखने के लिए कम से कम दो पीरियड लॉग करें।';

  @override
  String get emptyPatternsAction => 'दैनिक लॉग खोलें';

  @override
  String get emptyTestsBody =>
      'अपना LH सर्ज ट्रैक करने और ओव्यूलेशन सटीक करने के लिए पहली स्ट्रिप स्कैन करें।';

  @override
  String get scanFirstLhStrip => 'पहली स्ट्रिप स्कैन करें';

  @override
  String get todayLabel => 'आज';
}
