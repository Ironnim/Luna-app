import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('gu'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Rosava'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navCharts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get navCharts;

  /// No description provided for @navTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get navTests;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @greetingNamed.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingNamed(String greeting, String name);

  /// No description provided for @nightModeToggleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle Night Mode'**
  String get nightModeToggleTooltip;

  /// No description provided for @switchMode.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchMode;

  /// No description provided for @chooseFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your focus'**
  String get chooseFocusTitle;

  /// No description provided for @chooseFocusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your dashboard, charts, and tips adapt instantly.'**
  String get chooseFocusSubtitle;

  /// No description provided for @modeTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Track Cycle'**
  String get modeTrackTitle;

  /// No description provided for @modeTrackDesc.
  ///
  /// In en, this message translates to:
  /// **'Period countdown, cycle trends & daily logs'**
  String get modeTrackDesc;

  /// No description provided for @modeTtcTitle.
  ///
  /// In en, this message translates to:
  /// **'Trying to Conceive (TTC)'**
  String get modeTtcTitle;

  /// No description provided for @modeTtcDesc.
  ///
  /// In en, this message translates to:
  /// **'LH strip scanner, BBT shift & peak fertility'**
  String get modeTtcDesc;

  /// No description provided for @modePregnancyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy'**
  String get modePregnancyTitle;

  /// No description provided for @modePregnancyDesc.
  ///
  /// In en, this message translates to:
  /// **'Weekly growth, trimesters & due-date tracker'**
  String get modePregnancyDesc;

  /// No description provided for @curveTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle & Hormone Curve'**
  String get curveTitle;

  /// No description provided for @curveTitleTtc.
  ///
  /// In en, this message translates to:
  /// **'LH & Hormone Curve'**
  String get curveTitleTtc;

  /// No description provided for @curveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{phase} · {days}-day cycle'**
  String curveSubtitle(String phase, int days);

  /// No description provided for @legendPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get legendPeriod;

  /// No description provided for @legendEstrogen.
  ///
  /// In en, this message translates to:
  /// **'Estrogen'**
  String get legendEstrogen;

  /// No description provided for @legendFertile.
  ///
  /// In en, this message translates to:
  /// **'Fertile Window'**
  String get legendFertile;

  /// No description provided for @legendOvulation.
  ///
  /// In en, this message translates to:
  /// **'Ovulation'**
  String get legendOvulation;

  /// No description provided for @legendLhPeak.
  ///
  /// In en, this message translates to:
  /// **'LH Peak'**
  String get legendLhPeak;

  /// No description provided for @legendProgesterone.
  ///
  /// In en, this message translates to:
  /// **'Progesterone'**
  String get legendProgesterone;

  /// No description provided for @legendPredicted.
  ///
  /// In en, this message translates to:
  /// **'Predicted'**
  String get legendPredicted;

  /// No description provided for @dayPill.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String dayPill(int day);

  /// No description provided for @phasePeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get phasePeriod;

  /// No description provided for @phaseFollicular.
  ///
  /// In en, this message translates to:
  /// **'Follicular'**
  String get phaseFollicular;

  /// No description provided for @phaseFertile.
  ///
  /// In en, this message translates to:
  /// **'Fertile Window'**
  String get phaseFertile;

  /// No description provided for @phaseOvulation.
  ///
  /// In en, this message translates to:
  /// **'Ovulation Day'**
  String get phaseOvulation;

  /// No description provided for @phaseLuteal.
  ///
  /// In en, this message translates to:
  /// **'Luteal Phase'**
  String get phaseLuteal;

  /// No description provided for @axisFoll.
  ///
  /// In en, this message translates to:
  /// **'Foll.'**
  String get axisFoll;

  /// No description provided for @axisLuteal.
  ///
  /// In en, this message translates to:
  /// **'Luteal'**
  String get axisLuteal;

  /// No description provided for @insightPeriodDay.
  ///
  /// In en, this message translates to:
  /// **'Period Day {day}'**
  String insightPeriodDay(int day);

  /// No description provided for @insightPeriodSub.
  ///
  /// In en, this message translates to:
  /// **'Rest, hydrate, and log flow changes anytime. Next ovulation est. {date}.'**
  String insightPeriodSub(String date);

  /// No description provided for @insightOvulation.
  ///
  /// In en, this message translates to:
  /// **'Ovulation Day'**
  String get insightOvulation;

  /// No description provided for @insightOvulationTtc.
  ///
  /// In en, this message translates to:
  /// **'Peak Fertility · Ovulation Day'**
  String get insightOvulationTtc;

  /// No description provided for @insightOvulationSub.
  ///
  /// In en, this message translates to:
  /// **'Peak chance day. Predicted next period: {date}.'**
  String insightOvulationSub(String date);

  /// No description provided for @insightDaysToOvulation.
  ///
  /// In en, this message translates to:
  /// **'{days} {days, plural, =1{Day} other{Days}} to Ovulation'**
  String insightDaysToOvulation(int days);

  /// No description provided for @insightFertileActive.
  ///
  /// In en, this message translates to:
  /// **'Fertile Window Active'**
  String get insightFertileActive;

  /// No description provided for @insightFertileSub.
  ///
  /// In en, this message translates to:
  /// **'You are in your fertile window ({start}–{end}).'**
  String insightFertileSub(String start, String end);

  /// No description provided for @insightFertileTtcSub.
  ///
  /// In en, this message translates to:
  /// **'Scan LH strips morning & afternoon to catch your surge peak.'**
  String get insightFertileTtcSub;

  /// No description provided for @insightFollicularSub.
  ///
  /// In en, this message translates to:
  /// **'Estimated fertile window opens {date}.'**
  String insightFollicularSub(String date);

  /// No description provided for @insightPeriodInDays.
  ///
  /// In en, this message translates to:
  /// **'Period in {days} {days, plural, =1{Day} other{Days}}'**
  String insightPeriodInDays(int days);

  /// No description provided for @insightPeriodExpectedSoon.
  ///
  /// In en, this message translates to:
  /// **'Period Expected Soon'**
  String get insightPeriodExpectedSoon;

  /// No description provided for @insightLutealSub.
  ///
  /// In en, this message translates to:
  /// **'Cycle average: {cycle}d · Period avg: {period}d.'**
  String insightLutealSub(int cycle, int period);

  /// No description provided for @irregularBadge.
  ///
  /// In en, this message translates to:
  /// **'Irregular'**
  String get irregularBadge;

  /// No description provided for @irregularBufferNote.
  ///
  /// In en, this message translates to:
  /// **'{note} · Fertile buffer widened (±1d)'**
  String irregularBufferNote(String note);

  /// No description provided for @ovSourceConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Ovulation confirmed by Peak LH + BBT shift'**
  String get ovSourceConfirmed;

  /// No description provided for @ovSourceLh.
  ///
  /// In en, this message translates to:
  /// **'Adjusted from Peak LH strip'**
  String get ovSourceLh;

  /// No description provided for @ovSourceBbt.
  ///
  /// In en, this message translates to:
  /// **'Adjusted from BBT 3-over-6 thermal shift'**
  String get ovSourceBbt;

  /// No description provided for @ovSourcePredicted.
  ///
  /// In en, this message translates to:
  /// **'Rolling avg: {cycle}d cycle · {period}d period'**
  String ovSourcePredicted(int cycle, int period);

  /// No description provided for @nowWhatHeader.
  ///
  /// In en, this message translates to:
  /// **'Now What?'**
  String get nowWhatHeader;

  /// No description provided for @whatDoesThisMean.
  ///
  /// In en, this message translates to:
  /// **'What does this mean? →'**
  String get whatDoesThisMean;

  /// No description provided for @learnMoreHormones.
  ///
  /// In en, this message translates to:
  /// **'What your hormones are doing'**
  String get learnMoreHormones;

  /// No description provided for @learnMoreSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Why common symptoms happen'**
  String get learnMoreSymptoms;

  /// No description provided for @learnMoreNormal.
  ///
  /// In en, this message translates to:
  /// **'What\'s typical & normal'**
  String get learnMoreNormal;

  /// No description provided for @gotItButton.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotItButton;

  /// No description provided for @phasePeriodSummary.
  ///
  /// In en, this message translates to:
  /// **'Your uterus is shedding its lining and hormone levels are at their calmest baseline.'**
  String get phasePeriodSummary;

  /// No description provided for @phasePeriodTip1.
  ///
  /// In en, this message translates to:
  /// **'Prioritize warm drinks, iron-rich foods, and gentle movement.'**
  String get phasePeriodTip1;

  /// No description provided for @phasePeriodTip2.
  ///
  /// In en, this message translates to:
  /// **'Log flow intensity daily so Rosava refines your usual period length.'**
  String get phasePeriodTip2;

  /// No description provided for @phasePeriodHormones.
  ///
  /// In en, this message translates to:
  /// **'Estrogen and progesterone dip low at the start of Cycle Day 1, triggering bleeding. By days 3–5, FSH quietly nudges new follicles to begin growing.'**
  String get phasePeriodHormones;

  /// No description provided for @phasePeriodSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Mild prostaglandins cause uterine contractions (cramps), lower backache, or fatigue, especially during the heaviest first 1–2 days.'**
  String get phasePeriodSymptoms;

  /// No description provided for @phasePeriodNormal.
  ///
  /// In en, this message translates to:
  /// **'Periods typically last 2–7 days with heavier flow early on and lighter spotting as they wrap up. Severe pain that disrupts daily life is worth checking with a clinician.'**
  String get phasePeriodNormal;

  /// No description provided for @phaseFollicularSummary.
  ///
  /// In en, this message translates to:
  /// **'Rising estrogen helps your energy, focus, and mood bounce back cleanly after your period.'**
  String get phaseFollicularSummary;

  /// No description provided for @phaseFollicularTip1.
  ///
  /// In en, this message translates to:
  /// **'Great window for higher-intensity workouts, planning, and socializing.'**
  String get phaseFollicularTip1;

  /// No description provided for @phaseFollicularTip2.
  ///
  /// In en, this message translates to:
  /// **'Watch cervical mucus shift from dry toward creamy or watery.'**
  String get phaseFollicularTip2;

  /// No description provided for @phaseFollicularHormones.
  ///
  /// In en, this message translates to:
  /// **'Estrogen climbs steadily to rebuild the uterine lining while FSH matures a dominant follicle inside the ovary.'**
  String get phaseFollicularHormones;

  /// No description provided for @phaseFollicularSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Skin often clears and bloating eases. You may feel lighter, more rested, and notice growing hydration.'**
  String get phaseFollicularSymptoms;

  /// No description provided for @phaseFollicularNormal.
  ///
  /// In en, this message translates to:
  /// **'The follicular phase varies most from person to person (typically 10–20 days), which is why cycle lengths shift when life changes.'**
  String get phaseFollicularNormal;

  /// No description provided for @phaseOvulationSummary.
  ///
  /// In en, this message translates to:
  /// **'Estrogen peaks and an LH surge signals your ovary to release an egg—your most fertile days.'**
  String get phaseOvulationSummary;

  /// No description provided for @phaseOvulationTip1.
  ///
  /// In en, this message translates to:
  /// **'In TTC mode, scan LH strips 1–2 times daily to catch the surge peak.'**
  String get phaseOvulationTip1;

  /// No description provided for @phaseOvulationTip2.
  ///
  /// In en, this message translates to:
  /// **'Log watery or egg-white cervical mucus to confirm fertile timing.'**
  String get phaseOvulationTip2;

  /// No description provided for @phaseOvulationHormones.
  ///
  /// In en, this message translates to:
  /// **'Peak estrogen triggers a sharp luteinizing hormone (LH) spike, releasing an egg roughly 24–36 hours later.'**
  String get phaseOvulationHormones;

  /// No description provided for @phaseOvulationSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Higher libido, clearer stretchy mucus, tender breasts, or a brief one-sided twinge (mittelschmerz) can show up.'**
  String get phaseOvulationSymptoms;

  /// No description provided for @phaseOvulationNormal.
  ///
  /// In en, this message translates to:
  /// **'The egg stays viable for about 12–24 hours, while sperm can live up to 5 days—making the 5 days before plus ovulation day your fertile window.'**
  String get phaseOvulationNormal;

  /// No description provided for @phaseLutealSummary.
  ///
  /// In en, this message translates to:
  /// **'Progesterone rises to support calm rest and steadier temperatures before the next cycle.'**
  String get phaseLutealSummary;

  /// No description provided for @phaseLutealTip1.
  ///
  /// In en, this message translates to:
  /// **'Favor steady meals, magnesium-rich snacks, and consistent bedtime.'**
  String get phaseLutealTip1;

  /// No description provided for @phaseLutealTip2.
  ///
  /// In en, this message translates to:
  /// **'Track cramps, headaches, or mood shifts to spot pre-period patterns.'**
  String get phaseLutealTip2;

  /// No description provided for @phaseLutealHormones.
  ///
  /// In en, this message translates to:
  /// **'After ovulation, the follicle forms the corpus luteum and releases progesterone, raising resting body temperature (BBT) slightly.'**
  String get phaseLutealHormones;

  /// No description provided for @phaseLutealSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Bloating, cravings, breast tenderness, and mood sensitivity appear as progesterone climbs and then drops if no pregnancy begins.'**
  String get phaseLutealSymptoms;

  /// No description provided for @phaseLutealNormal.
  ///
  /// In en, this message translates to:
  /// **'A healthy luteal phase is typically 10–16 days and fairly consistent per person. Tracking BBT reveals the post-ovulation thermal shift.'**
  String get phaseLutealNormal;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @logPeriod.
  ///
  /// In en, this message translates to:
  /// **'Log Period'**
  String get logPeriod;

  /// No description provided for @startPeriodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start period · marks {days} usual days'**
  String startPeriodSubtitle(int days);

  /// No description provided for @activePeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Period · Day {day} of {total}'**
  String activePeriodTitle(int day, int total);

  /// No description provided for @activePeriodTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to log today\'s flow & symptoms'**
  String get activePeriodTapHint;

  /// No description provided for @noBleedingEnded.
  ///
  /// In en, this message translates to:
  /// **'No Bleeding / Ended'**
  String get noBleedingEnded;

  /// No description provided for @stillBleedingTitle.
  ///
  /// In en, this message translates to:
  /// **'Still Bleeding? +1 Day'**
  String get stillBleedingTitle;

  /// No description provided for @stillBleedingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds just {date} (Day {day})'**
  String stillBleedingSubtitle(String date, int day);

  /// No description provided for @scanLhShort.
  ///
  /// In en, this message translates to:
  /// **'Scan LH'**
  String get scanLhShort;

  /// No description provided for @logBbtShort.
  ///
  /// In en, this message translates to:
  /// **'Log BBT'**
  String get logBbtShort;

  /// No description provided for @dailyLogsShort.
  ///
  /// In en, this message translates to:
  /// **'Daily Logs'**
  String get dailyLogsShort;

  /// No description provided for @autoTcRatio.
  ///
  /// In en, this message translates to:
  /// **'Auto T/C'**
  String get autoTcRatio;

  /// No description provided for @lastTc.
  ///
  /// In en, this message translates to:
  /// **'Last {ratio}'**
  String lastTc(String ratio);

  /// No description provided for @morningTemp.
  ///
  /// In en, this message translates to:
  /// **'Morning temp'**
  String get morningTemp;

  /// No description provided for @editEntries.
  ///
  /// In en, this message translates to:
  /// **'Edit entries'**
  String get editEntries;

  /// No description provided for @flowCmMood.
  ///
  /// In en, this message translates to:
  /// **'Flow, CM, mood'**
  String get flowCmMood;

  /// No description provided for @intimacyNotes.
  ///
  /// In en, this message translates to:
  /// **'Intimacy & Notes'**
  String get intimacyNotes;

  /// No description provided for @loggedIntimacy.
  ///
  /// In en, this message translates to:
  /// **'Logged: {label}'**
  String loggedIntimacy(String label);

  /// No description provided for @tapToLogIntimacy.
  ///
  /// In en, this message translates to:
  /// **'Tap to log intimacy for {date}'**
  String tapToLogIntimacy(String date);

  /// No description provided for @latestLhStrip.
  ///
  /// In en, this message translates to:
  /// **'Latest LH Strip · {tag}'**
  String latestLhStrip(String tag);

  /// No description provided for @latestLhStripSub.
  ///
  /// In en, this message translates to:
  /// **'T/C {ratio} on {date}'**
  String latestLhStripSub(String ratio, String date);

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @timerChipLabel.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timerChipLabel;

  /// No description provided for @timerActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Timer · {remaining}'**
  String timerActiveLabel(String remaining);

  /// No description provided for @timerSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Change Timer'**
  String get timerSheetTitle;

  /// No description provided for @timerSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Private local notification to change your pad, tampon, or cup.'**
  String get timerSheetSubtitle;

  /// No description provided for @timerHoursOption.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String timerHoursOption(int hours);

  /// No description provided for @timerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel active timer'**
  String get timerCancel;

  /// No description provided for @timerStartedSnack.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for {hours}h from now.'**
  String timerStartedSnack(int hours);

  /// No description provided for @timerCanceledSnack.
  ///
  /// In en, this message translates to:
  /// **'Product change timer canceled.'**
  String get timerCanceledSnack;

  /// No description provided for @timerNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Rosava · Time to refresh'**
  String get timerNotifTitle;

  /// No description provided for @timerNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Friendly reminder: it has been {hours} hours—check or change your pad, tampon, or cup.'**
  String timerNotifBody(int hours);

  /// No description provided for @restockNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Rosava · Restock your bag'**
  String get restockNotifTitle;

  /// No description provided for @restockNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Period likely in 2 days — keep supplies handy.'**
  String get restockNotifBody;

  /// No description provided for @periodNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Rosava · Period reminder'**
  String get periodNotifTitle;

  /// No description provided for @periodNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Your period is estimated to start in {days} days.'**
  String periodNotifBody(int days);

  /// No description provided for @fertileNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Rosava · Fertile window'**
  String get fertileNotifTitle;

  /// No description provided for @fertileNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Your estimated fertile window begins today.'**
  String get fertileNotifBody;

  /// No description provided for @bbtNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Rosava · Morning BBT check'**
  String get bbtNotifTitle;

  /// No description provided for @bbtNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Log your basal body temperature before getting out of bed.'**
  String get bbtNotifBody;

  /// No description provided for @chartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Charts & Trends'**
  String get chartsTitle;

  /// No description provided for @chartsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'BBT shift, LH surge & cycle history'**
  String get chartsSubtitle;

  /// No description provided for @bbtLhOverlay.
  ///
  /// In en, this message translates to:
  /// **'BBT + LH Overlay'**
  String get bbtLhOverlay;

  /// No description provided for @coverlineDetected.
  ///
  /// In en, this message translates to:
  /// **'Coverline {temp} · Shift detected'**
  String coverlineDetected(String temp);

  /// No description provided for @coverlineHint.
  ///
  /// In en, this message translates to:
  /// **'3-over-6 rule detects thermal shift automatically'**
  String get coverlineHint;

  /// No description provided for @keyCoverlineShift.
  ///
  /// In en, this message translates to:
  /// **'Coverline / Shift'**
  String get keyCoverlineShift;

  /// No description provided for @keyLhPeak.
  ///
  /// In en, this message translates to:
  /// **'LH Peak (≥1.0)'**
  String get keyLhPeak;

  /// No description provided for @keyLhHigh.
  ///
  /// In en, this message translates to:
  /// **'LH High (0.5–0.99)'**
  String get keyLhHigh;

  /// No description provided for @avgCycle.
  ///
  /// In en, this message translates to:
  /// **'Avg Cycle'**
  String get avgCycle;

  /// No description provided for @avgPeriod.
  ///
  /// In en, this message translates to:
  /// **'Avg Period'**
  String get avgPeriod;

  /// No description provided for @irregularLabel.
  ///
  /// In en, this message translates to:
  /// **'Irregular'**
  String get irregularLabel;

  /// No description provided for @flaggedLabel.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get flaggedLabel;

  /// No description provided for @regularLabel.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get regularLabel;

  /// No description provided for @lutealApprox.
  ///
  /// In en, this message translates to:
  /// **'Luteal ~{days}d'**
  String lutealApprox(int days);

  /// No description provided for @cycleHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle Length & Period History'**
  String get cycleHistoryTitle;

  /// No description provided for @cycleHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shaded band marks typical 21–35 day range. \"!\" flags irregular cycles.'**
  String get cycleHistorySubtitle;

  /// No description provided for @recentCyclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Cycles'**
  String get recentCyclesTitle;

  /// No description provided for @cycleFlowSummary.
  ///
  /// In en, this message translates to:
  /// **'{cycle}d · {period}d flow'**
  String cycleFlowSummary(int cycle, int period);

  /// No description provided for @cyclePatternsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle Patterns'**
  String get cyclePatternsTitle;

  /// No description provided for @cyclePatternsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Keep logging daily symptoms across a couple of cycles and Rosava will highlight gentle patterns here.'**
  String get cyclePatternsEmpty;

  /// No description provided for @patternPrePeriod.
  ///
  /// In en, this message translates to:
  /// **'{symptoms} often appear 1–2 days before your period ({count} of {total} cycles).'**
  String patternPrePeriod(String symptoms, int count, int total);

  /// No description provided for @patternPeriodLength.
  ///
  /// In en, this message translates to:
  /// **'Your period typically lasts {days} days across recent cycles.'**
  String patternPeriodLength(int days);

  /// No description provided for @patternOvulationTiming.
  ///
  /// In en, this message translates to:
  /// **'Your fertile signs tend to cluster around Cycle Day {day}.'**
  String patternOvulationTiming(int day);

  /// No description provided for @patternSteady.
  ///
  /// In en, this message translates to:
  /// **'Your recent cycle lengths have stayed steady around {days} days.'**
  String patternSteady(int days);

  /// No description provided for @reflectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Why is this different?'**
  String get reflectionTitle;

  /// No description provided for @reflectionPrompt.
  ///
  /// In en, this message translates to:
  /// **'This cycle ({actual}d) looks different from your usual {usual}-day pattern — could stress, travel, sleep changes, or illness be a factor?'**
  String reflectionPrompt(int actual, int usual);

  /// No description provided for @reflectionPeriodPrompt.
  ///
  /// In en, this message translates to:
  /// **'This period ({actual}d) looks different from your usual {usual}-day pattern — could stress, travel, sleep changes, or illness be a factor?'**
  String reflectionPeriodPrompt(int actual, int usual);

  /// No description provided for @reflectionTagStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get reflectionTagStress;

  /// No description provided for @reflectionTagTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get reflectionTagTravel;

  /// No description provided for @reflectionTagSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep changes'**
  String get reflectionTagSleep;

  /// No description provided for @reflectionTagIllness.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get reflectionTagIllness;

  /// No description provided for @reflectionTagRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine shift'**
  String get reflectionTagRoutine;

  /// No description provided for @reflectionSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to this cycle\'s note'**
  String get reflectionSaved;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarEditHint.
  ///
  /// In en, this message translates to:
  /// **'Tap days to add or remove period dates'**
  String get calendarEditHint;

  /// No description provided for @calendarViewHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any day to view or edit logs'**
  String get calendarViewHint;

  /// No description provided for @editPeriod.
  ///
  /// In en, this message translates to:
  /// **'Edit Period'**
  String get editPeriod;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @testsTitle.
  ///
  /// In en, this message translates to:
  /// **'LH Strip Scanner'**
  String get testsTitle;

  /// No description provided for @testsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'100% on-device T/C pixel-intensity analyzer · Low / High / Peak'**
  String get testsSubtitle;

  /// No description provided for @alignStripHint.
  ///
  /// In en, this message translates to:
  /// **'Align horizontal strip inside the frame'**
  String get alignStripHint;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @manualTcEntry.
  ///
  /// In en, this message translates to:
  /// **'Enter manual T/C reading'**
  String get manualTcEntry;

  /// No description provided for @stripGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Strip Comparison Gallery'**
  String get stripGalleryTitle;

  /// No description provided for @savedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String savedCount(int count);

  /// No description provided for @noLhTests.
  ///
  /// In en, this message translates to:
  /// **'No LH tests yet'**
  String get noLhTests;

  /// No description provided for @noLhTestsSub.
  ///
  /// In en, this message translates to:
  /// **'Low (<0.50) · High (0.50–0.99) · Peak (≥1.00)\nA Peak test automatically updates your ovulation day.'**
  String get noLhTestsSub;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personalize language, themes, privacy & reminders'**
  String get settingsSubtitle;

  /// No description provided for @profileAndMode.
  ///
  /// In en, this message translates to:
  /// **'Profile & Mode'**
  String get profileAndMode;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayName;

  /// No description provided for @displayNameUnset.
  ///
  /// In en, this message translates to:
  /// **'Not set (generic greeting)'**
  String get displayNameUnset;

  /// No description provided for @estimatedDueDate.
  ///
  /// In en, this message translates to:
  /// **'Estimated Due Date'**
  String get estimatedDueDate;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch language instantly · saved locally'**
  String get languageSubtitle;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Instant live theme switching, saved locally'**
  String get appearanceSubtitle;

  /// No description provided for @useFahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Use Fahrenheit (°F)'**
  String get useFahrenheit;

  /// No description provided for @showingF.
  ///
  /// In en, this message translates to:
  /// **'Currently showing °F'**
  String get showingF;

  /// No description provided for @showingC.
  ///
  /// In en, this message translates to:
  /// **'Currently showing °C'**
  String get showingC;

  /// No description provided for @cycleDefaultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle Defaults'**
  String get cycleDefaultsTitle;

  /// No description provided for @cycleLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Cycle length'**
  String get cycleLengthLabel;

  /// No description provided for @periodLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Period length'**
  String get periodLengthLabel;

  /// No description provided for @lutealPhaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Luteal phase'**
  String get lutealPhaseLabel;

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String daysUnit(int days);

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & App Lock'**
  String get privacyTitle;

  /// No description provided for @pinEnabled.
  ///
  /// In en, this message translates to:
  /// **'PIN Lock enabled'**
  String get pinEnabled;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set 4-Digit PIN'**
  String get setPin;

  /// No description provided for @pinEnabledSub.
  ///
  /// In en, this message translates to:
  /// **'Tap to change or remove PIN'**
  String get pinEnabledSub;

  /// No description provided for @pinDisabledSub.
  ///
  /// In en, this message translates to:
  /// **'Protect Rosava on launch'**
  String get pinDisabledSub;

  /// No description provided for @biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Biometric Unlock'**
  String get biometricUnlock;

  /// No description provided for @biometricSub.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint / Face unlock on launch'**
  String get biometricSub;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Local Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled privately on your device'**
  String get remindersSubtitle;

  /// No description provided for @reminderRestockTitle.
  ///
  /// In en, this message translates to:
  /// **'Restock your bag'**
  String get reminderRestockTitle;

  /// No description provided for @reminderRestockSub.
  ///
  /// In en, this message translates to:
  /// **'Gentle heads-up 2 days before your period'**
  String get reminderRestockSub;

  /// No description provided for @reminderPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Period'**
  String get reminderPeriodTitle;

  /// No description provided for @reminderPeriodSub.
  ///
  /// In en, this message translates to:
  /// **'{days} days before estimated start'**
  String reminderPeriodSub(int days);

  /// No description provided for @reminderFertileTitle.
  ///
  /// In en, this message translates to:
  /// **'Fertile Window Start'**
  String get reminderFertileTitle;

  /// No description provided for @reminderFertileSub.
  ///
  /// In en, this message translates to:
  /// **'Alert when fertile window begins'**
  String get reminderFertileSub;

  /// No description provided for @reminderBbtTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily BBT Logging'**
  String get reminderBbtTitle;

  /// No description provided for @reminderBbtSub.
  ///
  /// In en, this message translates to:
  /// **'Every morning at {time}'**
  String reminderBbtSub(String time);

  /// No description provided for @changeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time ({time})'**
  String changeTime(String time);

  /// No description provided for @offlineBadge.
  ///
  /// In en, this message translates to:
  /// **'Rosava v2.0.1 · Strictly offline.\nNo INTERNET permission, no cloud sync, no ads, no telemetry.'**
  String get offlineBadge;

  /// No description provided for @themePinkCoral.
  ///
  /// In en, this message translates to:
  /// **'Pink Coral'**
  String get themePinkCoral;

  /// No description provided for @themePinkCoralSub.
  ///
  /// In en, this message translates to:
  /// **'Warm blush & coral rose'**
  String get themePinkCoralSub;

  /// No description provided for @themeLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender & White'**
  String get themeLavender;

  /// No description provided for @themeLavenderSub.
  ///
  /// In en, this message translates to:
  /// **'Crisp white with soft lilac accents'**
  String get themeLavenderSub;

  /// No description provided for @themeSoftSage.
  ///
  /// In en, this message translates to:
  /// **'Soft Sage'**
  String get themeSoftSage;

  /// No description provided for @themeSoftSageSub.
  ///
  /// In en, this message translates to:
  /// **'Fresh mint-eucalyptus & warm white'**
  String get themeSoftSageSub;

  /// No description provided for @themeWarmPeach.
  ///
  /// In en, this message translates to:
  /// **'Warm Peach'**
  String get themeWarmPeach;

  /// No description provided for @themeWarmPeachSub.
  ///
  /// In en, this message translates to:
  /// **'Gentle sunset & terracotta'**
  String get themeWarmPeachSub;

  /// No description provided for @themeMidnightPlum.
  ///
  /// In en, this message translates to:
  /// **'Midnight Plum'**
  String get themeMidnightPlum;

  /// No description provided for @themeMidnightPlumSub.
  ///
  /// In en, this message translates to:
  /// **'OLED dark with vibrant chart colors'**
  String get themeMidnightPlumSub;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveLog.
  ///
  /// In en, this message translates to:
  /// **'Save Log'**
  String get saveLog;

  /// No description provided for @dailyLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Log'**
  String get dailyLogTitle;

  /// No description provided for @menstrualFlow.
  ///
  /// In en, this message translates to:
  /// **'Menstrual Flow'**
  String get menstrualFlow;

  /// No description provided for @cervicalMucus.
  ///
  /// In en, this message translates to:
  /// **'Cervical Mucus'**
  String get cervicalMucus;

  /// No description provided for @bbtLabel.
  ///
  /// In en, this message translates to:
  /// **'Basal Body Temperature (BBT)'**
  String get bbtLabel;

  /// No description provided for @physicalSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Physical Symptoms'**
  String get physicalSymptoms;

  /// No description provided for @pregnancySymptoms.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy Symptoms'**
  String get pregnancySymptoms;

  /// No description provided for @moods.
  ///
  /// In en, this message translates to:
  /// **'Moods'**
  String get moods;

  /// No description provided for @intimacy.
  ///
  /// In en, this message translates to:
  /// **'Intimacy'**
  String get intimacy;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Add a private note (stored only on this device)...'**
  String get notesHint;

  /// No description provided for @pregTrimester.
  ///
  /// In en, this message translates to:
  /// **'Trimester {num}'**
  String pregTrimester(int num);

  /// No description provided for @pregDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days}d left'**
  String pregDaysLeft(int days);

  /// No description provided for @pregDueDateLine.
  ///
  /// In en, this message translates to:
  /// **'Estimated due date: {date}'**
  String pregDueDateLine(String date);

  /// No description provided for @pregCalendarSub.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String pregCalendarSub(String date);

  /// No description provided for @pregDueDateAction.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get pregDueDateAction;

  /// No description provided for @pregUpdateInSettings.
  ///
  /// In en, this message translates to:
  /// **'Update in Settings'**
  String get pregUpdateInSettings;

  /// No description provided for @logToday.
  ///
  /// In en, this message translates to:
  /// **'Log today'**
  String get logToday;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupTitle;

  /// No description provided for @backupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save or restore a local JSON copy on this device'**
  String get backupSubtitle;

  /// No description provided for @lastBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Last backed up: {date}'**
  String lastBackedUp(String date);

  /// No description provided for @lastBackedUpNever.
  ///
  /// In en, this message translates to:
  /// **'Last backed up: Never'**
  String get lastBackedUpNever;

  /// No description provided for @backupOverdueBadge.
  ///
  /// In en, this message translates to:
  /// **'No backup exported in 30+ days. Save a local copy to keep your data safe.'**
  String get backupOverdueBadge;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get exportBackup;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get restoreBackup;

  /// No description provided for @backupExportedSnack.
  ///
  /// In en, this message translates to:
  /// **'Backup file ready to save locally.'**
  String get backupExportedSnack;

  /// No description provided for @backupExportFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Could not export backup. Please try again.'**
  String get backupExportFailedSnack;

  /// No description provided for @backupInvalidSnack.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file: {reason}'**
  String backupInvalidSnack(String reason);

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will restore {cycles} {cycles, plural, =1{cycle} other{cycles}} and {logs} {logs, plural, =1{log} other{logs}}, replacing your current data on this device.'**
  String restoreConfirmBody(int cycles, int logs);

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @restoreSuccessSnack.
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully.'**
  String get restoreSuccessSnack;

  /// No description provided for @restoreFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Could not restore backup. Your existing data is safe.'**
  String get restoreFailedSnack;

  /// No description provided for @storageSaveFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Could not save changes. Reverted to previous state.'**
  String get storageSaveFailedSnack;

  /// No description provided for @emptyHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Log your first period to unlock cycle predictions and fertile windows.'**
  String get emptyHomeBody;

  /// No description provided for @emptyCalendarBody.
  ///
  /// In en, this message translates to:
  /// **'Log your first period to see predictions and fertile days on your calendar.'**
  String get emptyCalendarBody;

  /// No description provided for @emptyBbtLhBody.
  ///
  /// In en, this message translates to:
  /// **'Log morning BBT or scan an LH strip to chart your curve here.'**
  String get emptyBbtLhBody;

  /// No description provided for @emptyHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Log at least two periods to unlock cycle length and duration trends.'**
  String get emptyHistoryBody;

  /// No description provided for @emptyPatternsAction.
  ///
  /// In en, this message translates to:
  /// **'Open Daily Logs'**
  String get emptyPatternsAction;

  /// No description provided for @emptyTestsBody.
  ///
  /// In en, this message translates to:
  /// **'Scan your first LH strip to track your surge and refine ovulation.'**
  String get emptyTestsBody;

  /// No description provided for @scanFirstLhStrip.
  ///
  /// In en, this message translates to:
  /// **'Scan First Strip'**
  String get scanFirstLhStrip;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
