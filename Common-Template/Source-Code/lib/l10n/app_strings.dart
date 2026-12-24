import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/assessment.dart';
import '../models/feedback.dart';
import '../services/auth_service.dart';
import '../utils/password_policy.dart';

/// English and Tamil strings used throughout LICENSIA.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    final result = Localizations.of<AppStrings>(context, AppStrings);
    assert(result != null, 'No AppStrings found in context.');
    return result!;
  }

  bool get _ta => locale.languageCode == 'ta';

  String _s(String en, String ta) => _ta ? ta : en;

  // Shared / branding
  String get tagline => _s(
    'Creative Commons & legal awareness',
    'கிரியேட்டிவ் காமன்ஸ் & சட்ட விழிப்புணர்வு',
  );

  String get disclaimer => _s(
    'LICENSIA provides educational information, not legal advice.',
    'LICENSIA கல்வித் தகவலை மட்டுமே வழங்குகிறது; இது சட்ட ஆலோசனை அல்ல.',
  );

  // Welcome screen
  String get welcomeHeadline => _s(
    'Create, share and reuse with confidence.',
    'நம்பிக்கையுடன் உருவாக்குங்கள், பகிருங்கள், மீண்டும் பயன்படுத்துங்கள்.',
  );

  String get welcomeSubtitle => _s(
    'LICENSIA turns copyright and content licensing into clear, practical '
        'guidance — so you always know what you can use and how to credit it.',
    'LICENSIA பதிப்புரிமை மற்றும் உள்ளடக்க உரிமத்தை தெளிவான, நடைமுறை '
        'வழிகாட்டுதலாக மாற்றுகிறது — எனவே எதைப் பயன்படுத்தலாம், '
        'எவ்வாறு நன்றி கூறுவது என்பதை எப்போதும் அறிவீர்கள்.',
  );

  String get getStarted => _s('Get started', 'தொடங்குங்கள்');

  String get learnMore => _s('Learn more', 'மேலும் அறிக');

  String get trustFree => _s('Free to use', 'இலவசமாகப் பயன்படுத்தலாம்');

  String get trustOffline => _s('Works offline', 'இணையம் இல்லாமல் செயல்படும்');

  String get trustNoAccount => _s('No account needed', 'கணக்கு தேவையில்லை');

  String get whatYouCanDo => _s('WHAT YOU CAN DO', 'நீங்கள் செய்யக்கூடியவை');

  String get featureCopyrightTitle =>
      _s('Understand copyright', 'பதிப்புரிமையைப் புரிந்து கொள்ளுங்கள்');

  String get featureCopyrightDesc => _s(
    'Short, plain-language lessons on copyright, fair use and the public '
        'domain.',
    'பதிப்புரிமை, நியாயமான பயன்பாடு மற்றும் பொது உரிமை பற்றிய '
        'சுருக்கமான, எளிய பாடங்கள்.',
  );

  String get featureLicenseTitle =>
      _s('Choose the right license', 'சரியான உரிமத்தைத் தேர்வு செய்யுங்கள்');

  String get featureLicenseDesc => _s(
    'Answer a few questions and get a Creative Commons license that fits '
        'your work.',
    'சில கேள்விகளுக்கு பதிலளித்து, உங்கள் படைப்பிற்கு ஏற்ற '
        'கிரியேட்டிவ் காமன்ஸ் உரிமத்தைப் பெறுங்கள்.',
  );

  String get featureReuseTitle =>
      _s('Reuse safely', 'பாதுகாப்பாக மீண்டும் பயன்படுத்துங்கள்');

  String get featureReuseDesc => _s(
    'Check how content can be used and generate a correct attribution '
        'every time.',
    'உள்ளடக்கத்தை எவ்வாறு பயன்படுத்தலாம் எனப் பாருங்கள், ஒவ்வொரு '
        'முறையும் சரியான நன்றி உரையை உருவாக்குங்கள்.',
  );

  String get aboutSummary => _s(
    'Understand copyright, choose a license and reuse content safely.',
    'பதிப்புரிமையைப் புரிந்து கொள்ளுங்கள், உரிமத்தைத் தேர்வு செய்யுங்கள், '
        'உள்ளடக்கத்தை பாதுகாப்பாக மீண்டும் பயன்படுத்துங்கள்.',
  );

  // Home & navigation
  String get homeTitle =>
      _s('Welcome to LICENSIA', 'LICENSIA-விற்கு வரவேற்கிறோம்');

  String get homeMessage => _s(
    'Start by exploring copyright basics or choosing a license.',
    'பதிப்புரிமையின் அடிப்படைகளை அறியத் தொடங்குங்கள் அல்லது '
        'உரிமத்தைத் தேர்வு செய்யுங்கள்.',
  );

  String get learnTitle => _s('Learn', 'கற்க');

  String get learnMessage => _s(
    'Plain-language lessons on copyright and Creative Commons.',
    'பதிப்புரிமை மற்றும் கிரியேட்டிவ் காமன்ஸ் பற்றிய எளிய பாடங்கள்.',
  );

  String get licensesTitle => _s('Licenses', 'உரிமங்கள்');

  String get licensesMessage => _s(
    'Compare licenses and find the right one for your work.',
    'உரிமங்களை ஒப்பிட்டு, உங்கள் படைப்பிற்கு ஏற்றதைக் கண்டறியுங்கள்.',
  );

  String get navHome => _s('Home', 'முகப்பு');

  String get navLearn => _s('Learn', 'கற்க');

  String get navLicenses => _s('Licenses', 'உரிமங்கள்');

  String get navAccount => _s('Account', 'கணக்கு');

  // Search
  String get searchTooltip => _s('Search', 'தேடு');

  String get searchTitle => _s('Search LICENSIA', 'LICENSIA-வில் தேடுங்கள்');

  String get searchHint => _s(
    'Search lessons, licenses and legal terms',
    'பாடங்கள், உரிமங்கள் மற்றும் சட்டச் சொற்களைத் தேடுங்கள்',
  );

  String get searchIntroTitle =>
      _s('Find what you need', 'உங்களுக்குத் தேவையானதைக் கண்டறியுங்கள்');

  String get searchIntroBody => _s(
    'Search every lesson, Creative Commons license and copyright term in '
        'English or Tamil.',
    'ஒவ்வொரு பாடம், கிரியேட்டிவ் காமன்ஸ் உரிமம் மற்றும் பதிப்புரிமைச் '
        'சொல்லையும் ஆங்கிலம் அல்லது தமிழில் தேடுங்கள்.',
  );

  String searchCoverage(int lessons, int licenses, int terms) => _s(
    '$lessons lessons · $licenses licenses · $terms legal terms',
    '$lessons பாடங்கள் · $licenses உரிமங்கள் · $terms சட்டச் சொற்கள்',
  );

  String get searchTry => _s('Try searching for', 'இவற்றைத் தேடிப் பாருங்கள்');

  String get searchSuggestionFairUse => _s('Fair use', 'நியாயமான பயன்பாடு');

  String get searchSuggestionPublicDomain => _s('Public domain', 'பொது உரிமை');

  String get searchFilterAll => _s('All', 'அனைத்தும்');

  String get searchCategoryLessons => _s('Lessons', 'பாடங்கள்');

  String get searchCategoryLicenses => _s('Licenses', 'உரிமங்கள்');

  String get searchCategoryLegalTerms => _s('Legal terms', 'சட்டச் சொற்கள்');

  String get searchCategoryLesson => _s('Lesson', 'பாடம்');

  String get searchCategoryLicense => _s('License', 'உரிமம்');

  String get searchCategoryLegalTerm => _s('Legal term', 'சட்டச் சொல்');

  String searchResultsCount(int count) => count == 1
      ? _s('1 result', '1 முடிவு')
      : _s('$count results', '$count முடிவுகள்');

  String get searchNoResultsTitle =>
      _s('No matches found', 'பொருத்தங்கள் எதுவும் இல்லை');

  String get searchNoResultsBody => _s(
    'Try a shorter word, check the spelling, or search for a different topic.',
    'சிறிய சொல்லை முயற்சிக்கவும், எழுத்துப்பிழையைச் சரிபார்க்கவும் '
        'அல்லது வேறு தலைப்பைத் தேடவும்.',
  );

  String get searchClear => _s('Clear search', 'தேடலை அழி');

  String get searchMatch => _s('Search match', 'தேடல் பொருத்தம்');

  String get searchCtaTitle => _s('Search LICENSIA', 'LICENSIA-வில் தேடுங்கள்');

  String get searchCtaSubtitle => _s(
    'Find lessons, licenses and legal terms fast.',
    'பாடங்கள், உரிமங்கள் மற்றும் சட்டச் சொற்களை விரைவாகக் கண்டறியுங்கள்.',
  );

  // Glossary
  String get glossaryBannerTitle => _s('Legal glossary', 'சட்டச் சொல் அகராதி');

  String get glossaryBannerSubtitle => _s(
    'Explore 30 copyright, sharing and licensing terms in plain language.',
    'பதிப்புரிமை, பகிர்வு மற்றும் உரிமமிடல் தொடர்பான 30 சொற்களை எளிய '
        'மொழியில் அறியுங்கள்.',
  );

  String get glossaryBannerButton => _s('Open glossary', 'அகராதியைத் திற');

  String get glossaryTitle => _s('Legal glossary', 'சட்டச் சொல் அகராதி');

  String get glossaryHeadline => _s(
    'Copyright and legal terms, explained simply',
    'பதிப்புரிமை மற்றும் சட்டச் சொற்கள், எளிமையாக விளக்கப்பட்டுள்ளன',
  );

  String get glossaryIntro => _s(
    'From attribution to orphan works, browse plain-language definitions and '
        'real-world examples for the terms you meet when sharing and '
        'licensing creative work.',
    'நன்றி கூறுதல் முதல் அனாதைப் படைப்புகள் வரை, படைப்புகளைப் பகிர்ந்தும் '
        'உரிமமிட்டும் போது சந்திக்கும் சொற்களுக்கு எளிய விளக்கங்களையும் '
        'நடைமுறை எடுத்துக்காட்டுகளையும் இங்கே காணலாம்.',
  );

  String get glossarySearchHint =>
      _s('Filter glossary terms', 'அகராதிச் சொற்களை வடிகட்டுங்கள்');

  String get glossaryFilterAll => _s('All terms', 'அனைத்துச் சொற்கள்');

  String get glossaryCategoryFundamentals => _s('Fundamentals', 'அடிப்படைகள்');

  String get glossaryCategoryRights =>
      _s('Rights & ownership', 'உரிமைகள் & உடைமை');

  String get glossaryCategoryUsing =>
      _s('Using & sharing', 'பயன்பாடு & பகிர்வு');

  String get glossaryCategoryLicensing => _s('Licensing', 'உரிமமிடல்');

  String glossaryTermCount(int count) => count == 1
      ? _s('1 term', '1 சொல்')
      : _s('$count terms', '$count சொற்கள்');

  String get glossaryDefinitionLabel =>
      _s('Simple definition', 'எளிய விளக்கம்');

  String get glossaryExampleLabel =>
      _s('Real-world example', 'நடைமுறை எடுத்துக்காட்டு');

  String get glossaryRelatedTitle => _s('Related terms', 'தொடர்புடைய சொற்கள்');

  String get glossaryNoResultsTitle =>
      _s('No glossary terms found', 'அகராதிச் சொற்கள் எதுவும் கிடைக்கவில்லை');

  String get glossaryNoResultsBody => _s(
    'Try a shorter word or choose a different category.',
    'சிறிய சொல்லை முயற்சிக்கவும் அல்லது வேறு வகையைத் தேர்ந்தெடுக்கவும்.',
  );

  String get glossaryClearFilters => _s('Clear filters', 'வடிகட்டிகளை அழி');

  // FAQs
  String get faqTitle =>
      _s('Frequently asked questions', 'அடிக்கடி கேட்கப்படும் கேள்விகள்');

  String get faqBannerTitle => _s('FAQs', 'அடிக்கடி கேட்கப்படும் கேள்விகள்');

  String get faqBannerSubtitle => _s(
    'Quick answers about copyright, Creative Commons, sharing and using '
        'LICENSIA.',
    'பதிப்புரிமை, கிரியேட்டிவ் காமன்ஸ், பகிர்வு மற்றும் LICENSIA பயன்பாடு '
        'குறித்த விரைவான பதில்கள்.',
  );

  String get faqBannerButton => _s('Browse FAQs', 'கேள்விகளைப் பார்');

  String get faqHeadline =>
      _s('Answers to common questions', 'பொதுவான கேள்விகளுக்கான பதில்கள்');

  String get faqIntro => _s(
    'Clear, plain-language answers about copyright, licensing and learning '
        'with LICENSIA.',
    'பதிப்புரிமை, உரிமமிடல் மற்றும் LICENSIA மூலம் கற்பது குறித்த தெளிவான '
        'எளிய பதில்கள்.',
  );

  String get faqSearchHint => _s('Search FAQs', 'கேள்விகளைத் தேடுங்கள்');

  String get faqFilterAll => _s('All topics', 'அனைத்து தலைப்புகள்');

  String get faqCategoryBasics =>
      _s('Copyright basics', 'பதிப்புரிமை அடிப்படைகள்');

  String get faqCategoryLicensing => _s('Licensing', 'உரிமமிடல்');

  String get faqCategoryUsing => _s('Using content', 'உள்ளடக்கப் பயன்பாடு');

  String get faqCategorySharing =>
      _s('Sharing your work', 'உங்கள் படைப்பைப் பகிர்வது');

  String get faqCategoryLearning => _s('Learning & account', 'கற்றல் & கணக்கு');

  String faqCount(int count) => count == 1
      ? _s('1 question', '1 கேள்வி')
      : _s('$count questions', '$count கேள்விகள்');

  String faqTotalCount(int count) => count == 1
      ? _s('1 question', '1 கேள்வி')
      : _s('$count questions', '$count கேள்விகள்');

  String get faqFocusBadge => _s('Related answer', 'தொடர்புடைய பதில்');

  String get faqRelatedLabel =>
      _s('Explore related content', 'தொடர்புடைய உள்ளடக்கத்தைப் பார்');

  String get faqNoResultsTitle =>
      _s('No answers found', 'பதில்கள் எதுவும் கிடைக்கவில்லை');

  String get faqNoResultsBody => _s(
    'Try a shorter question or choose a different topic.',
    'சிறிய கேள்வியை முயற்சிக்கவும் அல்லது வேறு தலைப்பைத் தேர்ந்தெடுக்கவும்.',
  );

  String get faqClearFilters => _s('Clear filters', 'வடிகட்டிகளை அழி');

  String get faqDisclaimer => _s(
    'These answers are general education, not legal advice. Laws differ by '
        'country, so consult a qualified professional for real disputes.',
    'இந்தப் பதில்கள் பொதுக் கல்விக்கானவை; சட்ட ஆலோசனை அல்ல. சட்டங்கள் '
        'நாடுகளுக்கு ஏற்ப வேறுபடும்; எனவே உண்மையான சர்ச்சைகளுக்குத் '
        'தகுதியான நிபுணரை அணுகுங்கள்.',
  );

  String get faqDisclaimerShort => _s(
    'General education · not legal advice',
    'பொதுக் கல்வி · சட்ட ஆலோசனை அல்ல',
  );

  // Learning assistant
  String get assistantTitle => _s('Learning assistant', 'கற்றல் உதவியாளர்');

  String get assistantBannerTitle =>
      _s('Learning assistant', 'கற்றல் உதவியாளர்');

  String get assistantBannerSubtitle => _s(
    'Ask what to learn next or get plain-language explanations.',
    'அடுத்து என்ன கற்பது என்று கேளுங்கள் அல்லது எளிய விளக்கங்களைப் பெறுங்கள்.',
  );

  String get assistantBannerButton =>
      _s('Ask the assistant', 'உதவியாளரிடம் கேளுங்கள்');

  String get assistantHeadline =>
      _s('Your study guide', 'உங்கள் படிப்பு வழிகாட்டி');

  String get assistantIntro => _s(
    'Ask about copyright, fair use, Creative Commons, attribution or what to '
        'learn next. Answers are prepared offline from LICENSIA content and '
        'give educational guidance, not legal advice.',
    'பதிப்புரிமை, நியாயமான பயன்பாடு, கிரியேட்டிவ் காமன்ஸ், நன்றி கூறுதல் '
        'அல்லது அடுத்து என்ன கற்பது பற்றிக் கேளுங்கள். பதில்கள் LICENSIA '
        'உள்ளடக்கத்திலிருந்து ஆஃப்லைனில் தயாராகின்றன; இவை கல்வி '
        'வழிகாட்டலே தவிர சட்ட ஆலோசனை அல்ல.',
  );

  String get assistantDisclaimerShort => _s(
    'Offline educational guidance, not legal advice.',
    'ஆஃப்லைன் கல்வி வழிகாட்டி; சட்ட ஆலோசனை அல்ல.',
  );

  String get assistantTryAsking =>
      _s('Try asking', 'இவற்றைக் கேட்டுப் பாருங்கள்');

  String get assistantSuggestionNext =>
      _s('What should I learn next?', 'அடுத்து நான் என்ன கற்க வேண்டும்?');

  String get assistantSuggestionFairUse =>
      _s('Explain fair use', 'நியாயமான பயன்பாட்டை விளக்குங்கள்');

  String get assistantSuggestionChooseLicense =>
      _s('Help me choose a license', 'உரிமத்தைத் தேர்வு செய்ய உதவுங்கள்');

  String get assistantSuggestionAttribution =>
      _s('How do I give credit?', 'எப்படி நன்றி கூறுவது?');

  String get assistantSuggestionPublicDomain =>
      _s('What is public domain?', 'பொது உரிமை என்றால் என்ன?');

  String get assistantSuggestionStudyPlan =>
      _s('Make a study plan', 'படிப்புத் திட்டம் தயார் செய்யுங்கள்');

  String get assistantInputHint => _s(
    'Ask about copyright, licenses or learning',
    'பதிப்புரிமை, உரிமங்கள் அல்லது கற்றல் பற்றிக் கேளுங்கள்',
  );

  String get assistantSendTooltip => _s('Send', 'அனுப்பு');

  String get assistantNextSteps => _s('Next steps', 'அடுத்த படிகள்');

  String get assistantClearTooltip => _s('New conversation', 'புதிய உரையாடல்');

  String get assistantActionAssessment =>
      _s('Take the awareness check', 'விழிப்புணர்வுத் தேர்வை எடுங்கள்');

  String get assistantActionCertification =>
      _s('Open certification path', 'சான்றிதழ்ப் பாதையைத் திற');

  // Account
  String get accountTitle => _s('Your account', 'உங்கள் கணக்கு');

  String get accountSignedOutMessage => _s(
    'Sign in or create a local account to save your licenses and progress '
        'on this device.',
    'இந்தச் சாதனத்தில் உங்கள் உரிமங்களையும் முன்னேற்றத்தையும் சேமிக்க '
        'உள்நுழையுங்கள் அல்லது உள்ளூர் கணக்கை உருவாக்குங்கள்.',
  );

  String get signInOrCreate => _s(
    'Sign in or create account',
    'உள்நுழையவும் அல்லது கணக்கை உருவாக்கவும்',
  );

  String get signedInOnDevice =>
      _s('Signed in on this device', 'இந்தச் சாதனத்தில் உள்நுழைந்துள்ளீர்கள்');

  String get changePassword => _s('Change password', 'கடவுச்சொல்லை மாற்றுக');

  String get logout => _s('Log out', 'வெளியேறு');

  String get signedOut => _s('Signed out.', 'வெளியேறிவிட்டீர்கள்.');

  String get accountSecurityNote => _s(
    'Your password is stored on this device only, as a salted hash. Never '
        'share your password or recovery code.',
    'உங்கள் கடவுச்சொல் இந்தச் சாதனத்தில் மட்டுமே, உப்பு (salt) சேர்க்கப்பட்ட '
        'ஹாஷ் ஆகச் சேமிக்கப்படுகிறது. உங்கள் கடவுச்சொல்லையோ '
        'மீட்டெடுப்புக் குறியீட்டையோ யாருடனும் பகிர வேண்டாம்.',
  );

  String get accountCloudSecurityNote => _s(
    'Your account is protected by the LICENSIA server with bcrypt password '
        'hashing, short-lived JWT sessions and rotating refresh tokens. An '
        'offline copy of your data stays on this device. Never share your '
        'password or recovery code.',
    'உங்கள் கணக்கு LICENSIA சேவையகத்தால் bcrypt கடவுச்சொல் ஹாஷிங், '
        'குறுகிய கால JWT அமர்வுகள் மற்றும் சுழற்சி புதுப்பிப்பு டோக்கன்களால் '
        'பாதுகாக்கப்படுகிறது. உங்கள் தரவின் ஆஃப்லைன் நகல் இந்தச் சாதனத்தில் '
        'இருக்கும். உங்கள் கடவுச்சொல்லையோ மீட்டெடுப்புக் குறியீட்டையோ '
        'யாருடனும் பகிர வேண்டாம்.',
  );

  // Auth screens
  String get authCreateTitle =>
      _s('Create your account', 'உங்கள் கணக்கை உருவாக்குங்கள்');

  String get authWelcomeBack => _s('Welcome back', 'மீண்டும் வருக');

  String get authCreateSubtitle => _s(
    'Save your licenses and progress on this device.',
    'உங்கள் உரிமங்களையும் முன்னேற்றத்தையும் இந்தச் சாதனத்தில் சேமிக்கவும்.',
  );

  String get authLoginSubtitle => _s(
    'Sign in to continue with your LICENSIA account.',
    'உங்கள் LICENSIA கணக்குடன் தொடர உள்நுழையுங்கள்.',
  );

  String get emailLabel => _s('Email', 'மின்னஞ்சல்');

  String get passwordLabel => _s('Password', 'கடவுச்சொல்');

  String get confirmPasswordLabel =>
      _s('Confirm password', 'கடவுச்சொல்லை உறுதிப்படுத்துங்கள்');

  String get newPasswordLabel => _s('New password', 'புதிய கடவுச்சொல்');

  String get currentPasswordLabel =>
      _s('Current password', 'தற்போதைய கடவுச்சொல்');

  String get confirmNewPasswordLabel =>
      _s('Confirm new password', 'புதிய கடவுச்சொல்லை உறுதிப்படுத்துங்கள்');

  String get showPassword => _s('Show password', 'கடவுச்சொல்லைக் காட்டு');

  String get hidePassword => _s('Hide password', 'கடவுச்சொல்லை மறை');

  String get forgotPassword => _s('Forgot password?', 'கடவுச்சொல் மறந்ததா?');

  String get createAccount => _s('Create account', 'கணக்கை உருவாக்கு');

  String get signIn => _s('Sign in', 'உள்நுழை');

  String get alreadyHaveAccount =>
      _s('Already have an account?', 'ஏற்கனவே கணக்கு உள்ளதா?');

  String get dontHaveAccount => _s("Don't have an account?", 'கணக்கு இல்லையா?');

  String get createOne => _s('Create one', 'ஒன்றை உருவாக்குங்கள்');

  String get recoveryTitle => _s(
    'Save your recovery code',
    'உங்கள் மீட்டெடுப்புக் குறியீட்டைச் சேமிக்கவும்',
  );

  String get recoveryMessage => _s(
    'Use this one-time code to reset your password if you forget it. It '
        'will not be shown again.',
    'உங்கள் கடவுச்சொல்லை மறந்தால் அதை மீட்டமைக்க இந்த ஒரு முறை குறியீடு '
        'தேவைப்படும். இது மீண்டும் காட்டப்படாது.',
  );

  String get copy => _s('Copy', 'நகலெடு');

  String get recoveryCopied =>
      _s('Recovery code copied.', 'மீட்டெடுப்புக் குறியீடு நகலெடுக்கப்பட்டது.');

  String get recoverySaved => _s('I have saved it', 'நான் சேமித்துவிட்டேன்');

  String get resetPasswordTitle => _s('Reset password', 'கடவுச்சொல்லை மீட்டமை');

  String get resetPasswordMessage => _s(
    'Enter the recovery code you saved when you created your account, then '
        'choose a new password.',
    'உங்கள் கணக்கை உருவாக்கும்போது சேமித்த மீட்டெடுப்புக் குறியீட்டை '
        'உள்ளிடுங்கள், பின்னர் புதிய கடவுச்சொல்லைத் தேர்வு செய்யுங்கள்.',
  );

  String get recoveryCodeLabel =>
      _s('Recovery code', 'மீட்டெடுப்புக் குறியீடு');

  String get resetPasswordButton =>
      _s('Reset password', 'கடவுச்சொல்லை மீட்டமை');

  String get resetPasswordSuccess => _s(
    'Password updated. You can sign in with your new password.',
    'கடவுச்சொல் புதுப்பிக்கப்பட்டது. உங்கள் புதிய கடவுச்சொல்லுடன் உள்நுழையலாம்.',
  );

  String get changePasswordTitle =>
      _s('Change password', 'கடவுச்சொல்லை மாற்றுக');

  String get changePasswordMessage => _s(
    'Choose a new password for your account. You will stay signed in on '
        'this device.',
    'உங்கள் கணக்கிற்கு புதிய கடவுச்சொல்லைத் தேர்வு செய்யுங்கள். '
        'இந்தச் சாதனத்தில் நீங்கள் உள்நுழைந்தே இருப்பீர்கள்.',
  );

  String get updatePassword => _s('Update password', 'கடவுச்சொல்லைப் புதுப்பி');

  String get changePasswordSuccess => _s(
    'Password changed successfully.',
    'கடவுச்சொல் வெற்றிகரமாக மாற்றப்பட்டது.',
  );

  // Validation
  String get emailRequired => _s('Email is required.', 'மின்னஞ்சல் தேவை.');

  String get invalidEmail => _s(
    'Enter a valid email address.',
    'சரியான மின்னஞ்சல் முகவரியை உள்ளிடுங்கள்.',
  );

  String get passwordRequired =>
      _s('Password is required.', 'கடவுச்சொல் தேவை.');

  String get newPasswordRequired =>
      _s('New password is required.', 'புதிய கடவுச்சொல் தேவை.');

  String get currentPasswordRequired =>
      _s('Current password is required.', 'தற்போதைய கடவுச்சொல் தேவை.');

  String get recoveryCodeRequired =>
      _s('Recovery code is required.', 'மீட்டெடுப்புக் குறியீடு தேவை.');

  String get passwordsDoNotMatch =>
      _s('Passwords do not match.', 'கடவுச்சொற்கள் பொருந்தவில்லை.');

  String get passwordSummary => _s(
    'Use at least 8 characters with an uppercase letter, a lowercase '
        'letter, a number and a symbol.',
    'குறைந்தது 8 எழுத்துகள், ஒரு பெரிய எழுத்து, ஒரு சிறிய எழுத்து, '
        'ஒரு எண் மற்றும் ஒரு சின்னம் பயன்படுத்தவும்.',
  );

  // Password checklist
  String get passwordStrength => _s('Password strength', 'கடவுச்சொல் வலிமை');

  String passwordRule(PasswordRule rule) {
    switch (rule) {
      case PasswordRule.minLength:
        return _s('At least 8 characters', 'குறைந்தது 8 எழுத்துகள்');
      case PasswordRule.uppercase:
        return _s('One uppercase letter (A-Z)', 'ஒரு பெரிய எழுத்து (A-Z)');
      case PasswordRule.lowercase:
        return _s('One lowercase letter (a-z)', 'ஒரு சிறிய எழுத்து (a-z)');
      case PasswordRule.number:
        return _s('One number (0-9)', 'ஒரு எண் (0-9)');
      case PasswordRule.symbol:
        return _s('One symbol (!@#\$%...)', 'ஒரு சின்னம் (!@#\$%...)');
    }
  }

  // Auth service errors
  String authError(AuthError error) {
    switch (error) {
      case AuthError.emailRequired:
        return emailRequired;
      case AuthError.invalidEmail:
        return invalidEmail;
      case AuthError.weakPassword:
        return _s(
          'Password does not meet the requirements.',
          'கடவுச்சொல் தேவைகளைப் பூர்த்தி செய்யவில்லை.',
        );
      case AuthError.passwordsDoNotMatch:
        return passwordsDoNotMatch;
      case AuthError.emailInUse:
        return _s(
          'An account with this email already exists.',
          'இந்த மின்னஞ்சலுடன் ஒரு கணக்கு ஏற்கனவே உள்ளது.',
        );
      case AuthError.missingCredentials:
        return _s(
          'Enter your email and password.',
          'உங்கள் மின்னஞ்சலையும் கடவுச்சொல்லையும் உள்ளிடுங்கள்.',
        );
      case AuthError.invalidCredentials:
        return _s(
          'Invalid email or password.',
          'தவறான மின்னஞ்சல் அல்லது கடவுச்சொல்.',
        );
      case AuthError.notSignedIn:
        return _s(
          'You must be signed in.',
          'நீங்கள் உள்நுழைந்திருக்க வேண்டும்.',
        );
      case AuthError.accountNotFound:
        return _s('Account not found.', 'கணக்கு கிடைக்கவில்லை.');
      case AuthError.currentPasswordIncorrect:
        return _s(
          'Current password is incorrect.',
          'தற்போதைய கடவுச்சொல் தவறானது.',
        );
      case AuthError.newPasswordWeak:
        return _s(
          'New password does not meet the requirements.',
          'புதிய கடவுச்சொல் தேவைகளைப் பூர்த்தி செய்யவில்லை.',
        );
      case AuthError.newPasswordSame:
        return _s(
          'New password must be different from the current one.',
          'புதிய கடவுச்சொல் தற்போதையதிலிருந்து வேறுபட்டதாக இருக்க வேண்டும்.',
        );
      case AuthError.invalidRecovery:
        return _s(
          'Invalid email or recovery code.',
          'தவறான மின்னஞ்சல் அல்லது மீட்டெடுப்புக் குறியீடு.',
        );
      case AuthError.rateLimited:
        return _s(
          'Too many attempts. Please wait and try again.',
          'அதிக முயற்சிகள். சிறிது காத்திருந்து மீண்டும் முயற்சிக்கவும்.',
        );
      case AuthError.serverUnavailable:
        return _s(
          'Could not reach the LICENSIA server. Check your connection and try '
              'again.',
          'LICENSIA சேவையகத்தை அணுக முடியவில்லை. இணைப்பைச் சரிபார்த்து '
              'மீண்டும் முயற்சிக்கவும்.',
        );
    }
  }

  // Initial legal awareness assessment
  String get assessmentTitle =>
      _s('Legal awareness check', 'சட்ட விழிப்புணர்வு சோதனை');

  String get assessmentIntro => _s(
    'Answer 5 quick questions so we can personalize your learning path.',
    'உங்கள் கற்றல் பாதையை தனிப்பயனாக்க 5 சிறிய கேள்விகளுக்கு '
        'பதிலளியுங்கள்.',
  );

  String get assessmentCovers => _s(
    'Covers copyright basics, fair use, Creative Commons, attribution and '
        'the public domain.',
    'பதிப்புரிமை அடிப்படைகள், நியாயமான பயன்பாடு, கிரியேட்டிவ் காமன்ஸ், '
        'நன்றி கூறுதல் மற்றும் பொது உரிமை ஆகியவை அடங்கும்.',
  );

  String get startAssessment => _s('Start assessment', 'சோதனையைத் தொடங்கு');

  String questionOf(int current, int total) =>
      _s('Question $current of $total', 'கேள்வி $current / $total');

  String get previousQuestion => _s('Back', 'முந்தையது');

  String get nextQuestion => _s('Next', 'அடுத்தது');

  String get seeResults => _s('See my results', 'என் முடிவுகளைக் காண்க');

  String get yourAwarenessScore =>
      _s('Your awareness score', 'உங்கள் விழிப்புணர்வு மதிப்பெண்');

  String get levelBeginner => _s('Beginner', 'தொடக்கநிலை');

  String get levelBeginnerDesc => _s(
    'A great start — focus on the basics first.',
    'நல்ல தொடக்கம் — முதலில் அடிப்படைகளில் கவனம் செலுத்துங்கள்.',
  );

  String get levelIntermediate => _s('Intermediate', 'இடைநிலை');

  String get levelIntermediateDesc => _s(
    'You have a good foundation. Strengthen the topics you missed.',
    'உங்களுக்கு நல்ல அடித்தளம் உள்ளது. தவறவிட்ட தலைப்புகளை வலுப்படுத்துங்கள்.',
  );

  String get levelAdvanced => _s('Advanced', 'மேம்பட்ட நிலை');

  String get levelAdvancedDesc => _s(
    'Strong awareness! Keep exploring to stay sharp.',
    'வலுவான விழிப்புணர்வு! தொடர்ந்து அறிந்து கொள்ளுங்கள்.',
  );

  String get personalizedLearningTitle =>
      _s('Your personalized learning path', 'உங்கள் தனிப்பயன் கற்றல் பாதை');

  String get personalizedLearningIntro => _s(
    'Based on your answers, start with these topics:',
    'உங்கள் பதில்களின் அடிப்படையில், இந்த தலைப்புகளில் தொடங்குங்கள்:',
  );

  String get allCorrectMessage => _s(
    'You answered everything correctly. Review these topics to keep your '
        'knowledge fresh:',
    'அனைத்திற்கும் சரியாக பதிலளித்தீர்கள். உங்கள் அறிவை புதுப்பிக்க '
        'இந்த தலைப்புகளை மீண்டும் பாருங்கள்:',
  );

  String get retakeAssessment =>
      _s('Retake assessment', 'சோதனையை மீண்டும் எடு');

  String assessmentQuestion(String id) {
    switch (id) {
      case 'q1':
        return _s(
          'When is a work automatically protected by copyright?',
          'ஒரு படைப்பு எப்போது தானாகவே பதிப்புரிமை பாதுகாப்பைப் பெறுகிறது?',
        );
      case 'q2':
        return _s(
          'Using a short quote from a book for teaching is usually an example '
              'of:',
          'கற்பித்தலுக்காக ஒரு புத்தகத்திலிருந்து சிறு மேற்கோளைப் '
              'பயன்படுத்துவது பொதுவாக எதற்கு எடுத்துக்காட்டு?',
        );
      case 'q3':
        return _s(
          'Which Creative Commons license requires you to credit the creator '
              'and share adaptations under the same license?',
          'உருவாக்கியவருக்கு நன்றி கூறி, மாற்றியமைப்புகளை அதே உரிமத்தில் '
              'பகிர வேண்டிய கிரியேட்டிவ் காமன்ஸ் உரிமம் எது?',
        );
      case 'q4':
        return _s(
          'What does the TASL attribution format stand for?',
          'TASL நன்றி உரை வடிவம் எதைக் குறிக்கிறது?',
        );
      case 'q5':
        return _s(
          'A work enters the public domain when:',
          'ஒரு படைப்பு பொது உரிமைக்கு (public domain) வருவது எப்போது?',
        );
      default:
        return '';
    }
  }

  String assessmentOption(String id, int index) {
    switch ('$id:$index') {
      case 'q1:0':
        return _s(
          'Only after you register it with a copyright office',
          'பதிப்புரிமை அலுவலகத்தில் பதிவு செய்த பிறகு மட்டுமே',
        );
      case 'q1:1':
        return _s(
          'As soon as it is created and fixed in a tangible form',
          'உருவாக்கப்பட்டு ஏதாவது வடிவில் பதிவு செய்யப்பட்டவுடன்',
        );
      case 'q1:2':
        return _s('Only if it has a © symbol', '© குறியீடு இருந்தால் மட்டுமே');
      case 'q1:3':
        return _s(
          'Only when it is published online',
          'இணையத்தில் வெளியிடப்பட்டால் மட்டுமே',
        );
      case 'q2:0':
        return _s('Copyright infringement', 'பதிப்புரிமை மீறல்');
      case 'q2:1':
        return _s('Fair use', 'நியாயமான பயன்பாடு');
      case 'q2:2':
        return _s('Public domain', 'பொது உரிமை');
      case 'q2:3':
        return _s('Plagiarism', 'இலக்கியத் திருட்டு');
      case 'q3:0':
        return 'CC0';
      case 'q3:1':
        return 'CC BY';
      case 'q3:2':
        return 'CC BY-SA';
      case 'q3:3':
        return 'CC BY-ND';
      case 'q4:0':
        return _s(
          'Title, Author, Source, License',
          'தலைப்பு, ஆசிரியர், மூலம், உரிமம்',
        );
      case 'q4:1':
        return _s(
          'Text, Audio, Software, Link',
          'உரை, ஒலி, மென்பொருள், இணைப்பு',
        );
      case 'q4:2':
        return _s(
          'Terms, Access, Share, Law',
          'விதிகள், அணுகல், பங்கு, சட்டம்',
        );
      case 'q4:3':
        return _s('Type, Artist, Site, Limit', 'வகை, கலைஞர், தளம், வரம்பு');
      case 'q5:0':
        return _s('It has no views online', 'இணையத்தில் பார்வைகள் இல்லாதபோது');
      case 'q5:1':
        return _s(
          'Its copyright expires or the creator waives it',
          'பதிப்புரிமைக் காலம் முடிந்தபோது அல்லது உருவாக்கியவர் அதைத் '
              'துறந்தபோது',
        );
      case 'q5:2':
        return _s(
          'It is free to download',
          'இலவசமாகப் பதிவிறக்கக் கிடைக்கும்போது',
        );
      case 'q5:3':
        return _s(
          'It is posted on social media',
          'சமூக வலைத்தளத்தில் பகிரப்படும்போது',
        );
      default:
        return '';
    }
  }

  String assessmentTopic(AssessmentTopic topic) {
    switch (topic) {
      case AssessmentTopic.copyrightBasics:
        return _s('Copyright basics', 'பதிப்புரிமை அடிப்படைகள்');
      case AssessmentTopic.fairUse:
        return _s('Fair use', 'நியாயமான பயன்பாடு');
      case AssessmentTopic.creativeCommons:
        return _s(
          'Creative Commons licenses',
          'கிரியேட்டிவ் காமன்ஸ் உரிமங்கள்',
        );
      case AssessmentTopic.attribution:
        return _s('Giving credit', 'நன்றி கூறுதல்');
      case AssessmentTopic.publicDomain:
        return _s('Public domain', 'பொது உரிமை');
    }
  }

  String assessmentTopicDescription(AssessmentTopic topic) {
    switch (topic) {
      case AssessmentTopic.copyrightBasics:
        return _s(
          'What copyright protects and how it starts.',
          'பதிப்புரிமை எதைப் பாதுகாக்கிறது, எப்படித் தொடங்குகிறது.',
        );
      case AssessmentTopic.fairUse:
        return _s(
          "When limited use of others' work is allowed.",
          'பிறர் படைப்பை எந்த அளவில் பயன்படுத்தலாம்.',
        );
      case AssessmentTopic.creativeCommons:
        return _s(
          'How CC licenses let creators share on their terms.',
          'CC உரிமங்கள் உருவாக்குநர்கள் தங்கள் விதிகளில் பகிர உதவுகின்றன.',
        );
      case AssessmentTopic.attribution:
        return _s(
          'How to write a correct TASL attribution.',
          'சரியான TASL நன்றி உரையை எழுதுவது எப்படி.',
        );
      case AssessmentTopic.publicDomain:
        return _s(
          'Works free from copyright and how they get there.',
          'பதிப்புரிமை இல்லாத படைப்புகள், அவை எவ்வாறு பொது உரிமைக்கு வருகின்றன.',
        );
    }
  }

  String assessmentLevel(AssessmentLevel level) {
    switch (level) {
      case AssessmentLevel.beginner:
        return levelBeginner;
      case AssessmentLevel.intermediate:
        return levelIntermediate;
      case AssessmentLevel.advanced:
        return levelAdvanced;
    }
  }

  String assessmentLevelDescription(AssessmentLevel level) {
    switch (level) {
      case AssessmentLevel.beginner:
        return levelBeginnerDesc;
      case AssessmentLevel.intermediate:
        return levelIntermediateDesc;
      case AssessmentLevel.advanced:
        return levelAdvancedDesc;
    }
  }

  // Dashboard
  String get dashboardTitle => _s('Your dashboard', 'உங்கள் டாஷ்போர்டு');

  String get dashboardSubtitle =>
      _s('Your personal learning snapshot.', 'உங்கள் தனிப்பட்ட கற்றல் பார்வை.');

  String get dashboardProgress => _s('Progress', 'முன்னேற்றம்');

  String get dashboardTopicsCompleted =>
      _s('Topics completed', 'முடிக்கப்பட்ட தலைப்புகள்');

  String get dashboardStreak => _s('Learning streak', 'கற்றல் தொடர்');

  String get dashboardQuizScore =>
      _s('Latest quiz score', 'சமீபத்திய வினாடி வினா மதிப்பெண்');

  String get dashboardNotTaken => _s('Not taken yet', 'இன்னும் எடுக்கவில்லை');

  String _daysEn(int days) => days == 1 ? '1 day' : '$days days';

  String _daysTa(int days) => days == 1 ? '1 நாள்' : '$days நாட்கள்';

  String dashboardDays(int days) => _s(_daysEn(days), _daysTa(days));

  String dashboardLongestStreak(int days) =>
      _s('Longest: ${_daysEn(days)}', 'நீண்ட தொடர்: ${_daysTa(days)}');

  String dashboardBestScore(int best, int total) =>
      _s('Best: $best / $total', 'சிறந்தது: $best / $total');

  String dashboardAttempts(int count) => _s(
    count == 1 ? '1 attempt' : '$count attempts',
    count == 1 ? '1 முயற்சி' : '$count முயற்சிகள்',
  );

  String get streakActiveToday =>
      _s('Active today — keep it going!', 'இன்று செயலில் உள்ளது — தொடருங்கள்!');

  String get streakKeepGoing => _s(
    'Review a topic today to extend it.',
    'இன்று ஒரு தலைப்பைப் பார்த்து தொடரை நீட்டுங்கள்.',
  );

  String get streakStartToday => _s(
    'Start today by reviewing a topic.',
    'இன்று ஒரு தலைப்பைப் பார்த்து தொடங்குங்கள்.',
  );

  String get dashboardYourLevel => _s('Your level', 'உங்கள் நிலை');

  String dashboardPathProgress(int done, int total) => _s(
    '$done of $total topics reviewed',
    '$total தலைப்புகளில் $done பார்த்துவிட்டீர்கள்',
  );

  String get dashboardOpenLearningPath =>
      _s('Open learning path', 'கற்றல் பாதையைத் திற');

  String get dashboardCheckTitle => _s(
    'Take your legal awareness check',
    'உங்கள் சட்ட விழிப்புணர்வு சோதனையை எடுங்கள்',
  );

  String get dashboardCheckMessage => _s(
    'Answer 5 quick questions to unlock your personalized level, '
        'recommendations and progress path.',
    'உங்கள் தனிப்பயன் நிலை, பரிந்துரைகள் மற்றும் முன்னேற்றப் பாதையை அறிய '
        '5 சிறிய கேள்விகளுக்கு பதிலளியுங்கள்.',
  );

  String get dashboardStartCheck => _s('Start check', 'சோதனையைத் தொடங்கு');

  String get dashboardRecommendations =>
      _s('Recommended next', 'அடுத்து பரிந்துரைக்கப்படுபவை');

  String get dashboardRecommendationsSubtitle => _s(
    'Based on your latest quiz score and completed topics.',
    'உங்கள் சமீபத்திய வினாடி மதிப்பெண் மற்றும் முடிக்கப்பட்ட தலைப்புகளின் '
        'அடிப்படையில்.',
  );

  String get dashboardRecommendationsNoAssessment => _s(
    'Take the legal awareness check to unlock recommendations.',
    'பரிந்துரைகளைப் பெற சட்ட விழிப்புணர்வு சோதனையை எடுங்கள்.',
  );

  String get dashboardAllComplete => _s(
    'You have completed all five topics. Retake the check to keep your '
        'knowledge sharp.',
    'ஐந்து தலைப்புகளையும் முடித்துவிட்டீர்கள். உங்கள் அறிவை புதுப்பிக்க '
        'சோதனையை மீண்டும் எடுங்கள்.',
  );

  String get dashboardViewAll =>
      _s('View all in Learn', 'அனைத்தையும் கற்க பிரிவில் காண்க');

  String get quizHistoryTitle => _s('Quiz history', 'வினாடி வினா வரலாறு');

  String attemptNumber(int number) => _s('Attempt $number', 'முயற்சி $number');

  String get markTopicCompleted => _s('Mark as reviewed', 'பார்த்ததாகக் குறி');

  String get topicCompleted => _s('Reviewed', 'பார்த்துவிட்டீர்கள்');

  String dashboardLessonsCompleted(int done, int total) => _s(
    '$done of $total lessons completed',
    '$total பாடங்களில் $done முடிந்தது',
  );

  // Copyright basics quick guide
  String get copyrightBasicsGuideTitle =>
      _s('Copyright basics made simple', 'பதிப்புரிமை அடிப்படைகள் எளிமையாக');

  String get copyrightBasicsGuideSubtitle => _s(
    'Plain-language definitions with real-world examples.',
    'எளிய விளக்கங்களும் நடைமுறை உலக எடுத்துக்காட்டுகளும்.',
  );

  String get copyrightBasicsGuideButton =>
      _s('Open quick guide', 'விரைவு வழிகாட்டியைத் திற');

  String get copyrightBasicsScreenTitle =>
      _s('Copyright basics', 'பதிப்புரிமை அடிப்படைகள்');

  String get copyrightBasicsHeadline => _s(
    'Copyright basics, simply explained',
    'பதிப்புரிமை அடிப்படைகள், எளிமையாக விளக்கப்பட்டவை',
  );

  String get copyrightBasicsIntro => _s(
    'Learn what copyright is, what it protects and when others may use a '
        'work — in plain words, with real-world examples.',
    'பதிப்புரிமை என்றால் என்ன, அது எதைப் பாதுகாக்கிறது, மற்றவர்கள் எப்போது '
        'பயன்படுத்தலாம் என்பதை எளிய சொற்களிலும் நிஜ உலக எடுத்துக்காட்டுகளிலும் '
        'அறியுங்கள்.',
  );

  String get copyrightBasicsAtAGlance => _s('At a glance', 'ஒரு பார்வையில்');

  String get copyrightBasicsRulesTitle =>
      _s('Four simple rules', 'நான்கு எளிய விதிகள்');

  String get copyrightBasicsDefinitionsTitle =>
      _s('Simple definitions', 'எளிய விளக்கங்கள்');

  String get copyrightBasicsDefinitionsSubtitle => _s(
    'A plain-language glossary with real-world examples.',
    'நடைமுறை உலக எடுத்துக்காட்டுகளுடன் கூடிய எளிய சொற்களஞ்சியம்.',
  );

  String copyrightBasicsTermCount(int count) =>
      _s(count == 1 ? '1 term' : '$count terms', '$count சொற்கள்');

  String get copyrightBasicsSimpleDefinition =>
      _s('Simple definition', 'எளிய விளக்கம்');

  String get copyrightBasicsRealWorldExample =>
      _s('Real-world example', 'நடைமுறை உலக எடுத்துக்காட்டு');

  String get copyrightBasicsGoDeeperTitle => _s(
    'Go deeper: Copyright Basics module',
    'மேலும் ஆழமாக: பதிப்புரிமை அடிப்படைகள் தொகுதி',
  );

  String get copyrightBasicsGoDeeperSubtitle => _s(
    'Explore these ideas in two detailed lessons with examples and key '
        'takeaways.',
    'இரண்டு விரிவான பாடங்களிலும் எடுத்துக்காட்டுகளிலும் இதே கருத்துகளை '
        'ஆராயுங்கள்.',
  );

  String get copyrightBasicsStartLesson =>
      _s('Start lesson 1', 'பாடம் 1-ஐத் தொடங்கு');

  // Creative Commons licence comparison guide
  String get ccGuideTitle =>
      _s('Compare all six CC licences', 'ஆறு CC உரிமங்களையும் ஒப்பிடுங்கள்');

  String get ccGuideSubtitle => _s(
    'See what each licence allows with practical examples.',
    'ஒவ்வொரு உரிமமும் எதை அனுமதிக்கிறது என்பதை நடைமுறை '
        'எடுத்துக்காட்டுகளுடன் பாருங்கள்.',
  );

  String get ccGuideButton => _s('Compare licences', 'உரிமங்களை ஒப்பிடு');

  String get ccGuideScreenTitle =>
      _s('Creative Commons licences', 'கிரியேட்டிவ் காமன்ஸ் உரிமங்கள்');

  String get ccGuideHeadline => _s(
    'Six Creative Commons licences, compared',
    'ஆறு கிரியேட்டிவ் காமன்ஸ் உரிமங்கள், ஒப்பிட்டுப் பாருங்கள்',
  );

  String get ccGuideIntro => _s(
    'Every CC licence lets others share a work as long as they give '
        'credit. The six licences differ on commercial use, adaptations '
        'and whether adaptations must stay under the same licence. Compare '
        'all six below, with practical examples.',
    'ஒவ்வொரு CC உரிமமும் நன்றி கூறும் வரை மற்றவர்கள் படைப்பைப் பகிர '
        'அனுமதிக்கிறது. வணிகப் பயன்பாடு, மாற்றியமைப்பு மற்றும் '
        'மாற்றியமைப்புகள் அதே உரிமத்தில் இருக்க வேண்டுமா ஆகியவற்றில் ஆறு '
        'உரிமங்கள் வேறுபடுகின்றன. கீழே ஆறையும் நடைமுறை '
        'எடுத்துக்காட்டுகளுடன் ஒப்பிடுங்கள்.',
  );

  String get ccBuildingBlocksTitle =>
      _s('The four building blocks', 'நான்கு அடிப்படைக் கூறுகள்');

  String get ccBuildingBlocksSubtitle => _s(
    'Every licence includes BY. The other three blocks are added to it.',
    'ஒவ்வொரு உரிமத்திலும் BY உள்ளது. மற்ற மூன்று கூறுகள் அதனுடன் '
        'சேர்க்கப்படுகின்றன.',
  );

  String get ccComparisonTitle =>
      _s('Compare all six at a glance', 'ஆறையும் ஒரே பார்வையில் ஒப்பிடுங்கள்');

  String get ccComparisonSubtitle => _s(
    'All six require credit (BY). Here is what changes.',
    'ஆறும் நன்றி (BY) கோருகின்றன. மாறுவது எது என்பதைப் பாருங்கள்.',
  );

  String get ccColumnLicense => _s('Licence', 'உரிமம்');

  String get ccColumnCommercial => _s('Commercial use', 'வணிகப் பயன்பாடு');

  String get ccColumnAdaptations => _s('Adaptations', 'மாற்றியமைப்பு');

  String get ccColumnShareAlike => _s('ShareAlike', 'அதே உரிமத்தில் பகிர்');

  String get ccColumnCredit => _s('Credit', 'நன்றி');

  String get ccYes => _s('Yes', 'ஆம்');

  String get ccNo => _s('No', 'இல்லை');

  String get ccNoAdaptations => _s('No — ND', 'இல்லை — ND');

  String get ccYesUnderSame =>
      _s('Yes — under the same licence', 'ஆம் — அதே உரிமத்தில்');

  String get ccRequired => _s('Required', 'தேவை');

  String get ccNotRequired => _s('Not required', 'தேவையில்லை');

  String get ccNotApplicable => _s('Not applicable', 'பொருந்தாது');

  String get ccDetailSectionTitle =>
      _s('The six licences in detail', 'ஆறு உரிமங்களின் விரிவான விளக்கம்');

  String get ccCanDoTitle => _s('What you can do', 'நீங்கள் என்ன செய்யலாம்');

  String get ccPracticalExample =>
      _s('Practical example', 'நடைமுறை எடுத்துக்காட்டு');

  String get ccBestFor => _s('Best for', 'இது சிறந்தது');

  String get ccRemember => _s('Remember', 'நினைவில் கொள்ளுங்கள்');

  String get cc0Title => _s(
    'CC0 is not one of the six licences',
    'CC0 ஆறு உரிமங்களில் ஒன்று அல்ல',
  );

  String get cc0Body => _s(
    'CC0 is a public domain dedication: the creator gives up copyright as '
        'far as the law allows, so no credit is required. Choose CC0 only '
        'if you want others to use your work freely; otherwise pick one of '
        'the six licences above.',
    'CC0 என்பது பொது உரிமைக்கான அர்ப்பணிப்பு: சட்டம் அனுமதிக்கும் '
        'அளவுக்கு உருவாக்குநர் பதிப்புரிமையைத் துறக்கிறார்; எனவே நன்றி '
        'கூற வேண்டிய அவசியமில்லை. மற்றவர்கள் உங்கள் படைப்பை '
        'சுதந்திரமாகப் பயன்படுத்த வேண்டுமானால் மட்டுமே CC0-வைத் '
        'தேர்ந்தெடுங்கள்; இல்லையெனில் மேலே உள்ள ஆறு உரிமங்களில் '
        'ஒன்றைத் தேர்வு செய்யுங்கள்.',
  );

  String get ccGuideOpenModule =>
      _s('Open Creative Commons module', 'கிரியேட்டிவ் காமன்ஸ் தொகுதியைத் திற');

  // CC0 and public domain guide
  String get pdGuideTitle =>
      _s('CC0 and public domain guide', 'CC0 மற்றும் பொது உரிமை வழிகாட்டி');

  String get pdGuideSubtitle => _s(
    'Detailed sections on dedicating and using free works.',
    'இலவசப் படைப்புகளை அர்ப்பணிப்பது, பயன்படுத்துவது பற்றிய விரிவான பகுதிகள்.',
  );

  String get pdGuideButton => _s('Read the guide', 'வழிகாட்டியைப் படியுங்கள்');

  String get pdGuideScreenTitle =>
      _s('CC0 and public domain', 'CC0 மற்றும் பொது உரிமை');

  String get pdGuideHeadline =>
      _s('CC0 and public domain, in detail', 'CC0 மற்றும் பொது உரிமை, விரிவாக');

  String get pdGuideIntro => _s(
    'CC0 and the public domain both let people use a work without asking '
        'permission, but they are not the same thing. Explore detailed '
        'sections on what each one means, how to use such works and what to '
        'watch out for.',
    'CC0-வும் பொது உரிமையும் மக்கள் அனுமதி கேட்காமல் படைப்பைப் பயன்படுத்த '
        'உதவுகின்றன; ஆனால் இரண்டும் ஒன்றல்ல. ஒவ்வொன்றின் பொருள், அவற்றை '
        'எப்படிப் பயன்படுத்துவது மற்றும் கவனிக்க வேண்டியவை பற்றிய விரிவான '
        'பகுதிகளை அறியுங்கள்.',
  );

  String get pdCc0SectionTitle => _s('CC0 in detail', 'CC0 விரிவாக');

  String get pdCc0SectionSubtitle => _s(
    'How creators give up their copyright with a public domain dedication.',
    'உருவாக்குநர்கள் பொது உரிமை அர்ப்பணிப்பு மூலம் தம் பதிப்புரிமையை எப்படித் '
        'துறக்கிறார்கள்.',
  );

  String get pdPublicDomainSectionTitle =>
      _s('Public domain in detail', 'பொது உரிமை விரிவாக');

  String get pdPublicDomainSectionSubtitle => _s(
    'What it means for a work to be free of copyright, and how to use it '
        'responsibly.',
    'ஒரு படைப்பு பதிப்புரிமையற்றதாக இருப்பதன் பொருள் மற்றும் அதைப் பொறுப்புடன் '
        'எப்படிப் பயன்படுத்துவது.',
  );

  String get pdCompareTitle => _s(
    'CC0 vs public domain at a glance',
    'CC0 vs பொது உரிமை — ஒரே பார்வையில்',
  );

  String get pdCompareSubtitle => _s(
    'Both are free to use, but for different reasons.',
    'இரண்டையும் இலவசமாகப் பயன்படுத்தலாம்; ஆனால் காரணங்கள் வேறு.',
  );

  String get pdColumnAspect => _s('Aspect', 'அம்சம்');

  String get pdColumnCc0 => _s('CC0', 'CC0');

  String get pdColumnPublicDomain => _s('Public domain', 'பொது உரிமை');

  String get pdKeyPoints => _s('Key points', 'முக்கிய குறிப்புகள்');

  String get pdExample => _s('Example', 'எடுத்துக்காட்டு');

  String pdSectionCount(int count) =>
      _s(count == 1 ? '1 section' : '$count sections', '$count பகுதிகள்');

  String get pdGoDeeperTitle => _s('Go deeper', 'மேலும் ஆழமாக');

  String get pdGoDeeperSubtitle => _s(
    'Study these topics in full lessons with examples and takeaways.',
    'இந்தத் தலைப்புகளை எடுத்துக்காட்டுகளும் முக்கியக் குறிப்புகளும் கொண்ட '
        'முழுப் பாடங்களில் படியுங்கள்.',
  );

  String get pdOpenPublicDomainModule =>
      _s('Open Public Domain module', 'பொது உரிமைத் தொகுதியைத் திற');

  String get pdOpenSharingModule => _s(
    'Open Sharing Your Work module',
    'உங்கள் படைப்பைப் பகிர்வது தொகுதியைத் திற',
  );

  // TASL attribution guide
  String get taslGuideTitle =>
      _s('TASL attribution guide', 'TASL நன்றி வழிகாட்டி');

  String get taslGuideSubtitle => _s(
    'Credit Title, Author, Source and License with a worked example.',
    'தலைப்பு, ஆசிரியர், மூலம் மற்றும் உரிமத்தை ஒரு எடுத்துக்காட்டுடன் நன்றி '
        'கூறுங்கள்.',
  );

  String get taslGuideButton => _s('Open TASL guide', 'TASL வழிகாட்டியைத் திற');

  String get taslScreenTitle => _s('TASL attribution', 'TASL நன்றி உரை');

  String get taslHeadline =>
      _s('Give credit with TASL', 'TASL-உடன் நன்றி கூறுங்கள்');

  String get taslIntro => _s(
    'TASL is a simple checklist for crediting openly licensed work: Title, '
        'Author, Source and License. Use it every time you share, adapt or '
        'publish someone else’s work.',
    'திறந்த உரிமப் படைப்புகளுக்கு நன்றி கூறுவதற்கான எளிய சரிபார்ப்புப் '
        'பட்டியல் TASL: தலைப்பு, ஆசிரியர், மூலம் மற்றும் உரிமம். மற்றவரின் '
        'படைப்பைப் பகிரும்போது, மாற்றியமைக்கும்போது அல்லது வெளியிடும்போது '
        'இதைப் பயன்படுத்துங்கள்.',
  );

  String get taslAcronymTitle => _s('What TASL stands for', 'TASL-இன் பொருள்');

  String get taslAcronymSubtitle => _s(
    'Four pieces of information make a credit complete.',
    'நான்கு தகவல்கள் நன்றி உரையை முழுமையாக்குகின்றன.',
  );

  String get taslTemplateLabel => _s('What to write', 'எழுத வேண்டியது');

  String get taslExampleLabel => _s('Example', 'எடுத்துக்காட்டு');

  String get taslTipLabel => _s('Tip', 'குறிப்பு');

  String get taslWorkedExampleTitle =>
      _s('Worked example', 'விளக்க எடுத்துக்காட்டு');

  String get taslWorkedExampleSubtitle => _s(
    'See how one photo is credited, piece by piece.',
    'ஒரு புகைப்படத்திற்கு எப்படிப் பகுதி பகுதியாக நன்றி கூறுவது எனப் பாருங்கள்.',
  );

  String get taslCreditLineLabel =>
      _s('Complete credit line', 'முழுமையான நன்றி வரி');

  String get taslBreakdownLabel =>
      _s('Breaking it down', 'பகுதிகளாகப் பிரித்தல்');

  String get taslTemplatesTitle =>
      _s('Templates you can copy', 'நகலெடுக்கக்கூடிய வார்ப்புருக்கள்');

  String get taslTemplatesSubtitle => _s(
    'Adjust the wording to fit your page, video or post.',
    'உங்கள் பக்கம், வீடியோ அல்லது இடுகைக்கு ஏற்ப சொற்களை மாற்றுங்கள்.',
  );

  String get taslMistakesTitle =>
      _s('Common mistakes to avoid', 'தவிர்க்க வேண்டிய பொதுவான தவறுகள்');

  String get taslMistakesSubtitle => _s(
    'Vague credits do not meet attribution requirements.',
    'தெளிவற்ற நன்றி உரைகள் நன்றி கூறும் நிபந்தனையை நிறைவேற்றாது.',
  );

  String get taslAvoidLabel => _s('Avoid', 'தவிர்க்க');

  String get taslBetterLabel => _s('Better', 'சிறந்தது');

  String get taslGoDeeperTitle => _s(
    'Go deeper: Giving Credit module',
    'மேலும் ஆழமாக: நன்றி கூறுதல் தொகுதி',
  );

  String get taslGoDeeperSubtitle => _s(
    'Explore attribution in two detailed lessons with examples and takeaways.',
    'நன்றி கூறுதலை எடுத்துக்காட்டுகளும் முக்கியக் குறிப்புகளும் கொண்ட இரண்டு '
        'விரிவான பாடங்களில் ஆராயுங்கள்.',
  );

  String get taslOpenModule =>
      _s('Open Giving Credit module', 'நன்றி கூறுதல் தொகுதியைத் திற');

  // Practice quizzes
  String get quizBannerTitle =>
      _s('Practice quizzes', 'பயிற்சி வினாடி வினாக்கள்');

  String get quizBannerSubtitle => _s(
    'Test your knowledge with instant feedback.',
    'உடனடி பின்னூட்டத்துடன் உங்கள் அறிவைச் சோதியுங்கள்.',
  );

  String get quizBannerButton =>
      _s('Start a quiz', 'வினாடி வினாவைத் தொடங்குங்கள்');

  String get quizHubScreenTitle =>
      _s('Practice quizzes', 'பயிற்சி வினாடி வினாக்கள்');

  String get quizHubHeadline =>
      _s('Test what you have learned', 'கற்றதைச் சோதியுங்கள்');

  String get quizHubIntro => _s(
    'Choose a topic and answer multiple-choice questions. You will see straight '
        'away whether an answer is right, with a short explanation.',
    'ஒரு தலைப்பைத் தேர்ந்தெடுத்து பல்தேர்வு வினாக்களுக்குப் பதிலளியுங்கள். '
        'சரியா தவறா என்பதை உடனே சுருக்கமான விளக்கத்துடன் பார்ப்பீர்கள்.',
  );

  String quizQuestionCount(int count) =>
      _s('$count questions', '$count வினாக்கள்');

  String get quizStartButton => _s('Start quiz', 'வினாடியைத் தொடங்கு');

  String quizQuestionOf(int current, int total) =>
      _s('Question $current of $total', 'வினா $current / $total');

  String get quizCorrectTitle => _s('Correct!', 'சரி!');

  String get quizIncorrectTitle => _s('Not quite', 'சரியில்லை');

  String quizCorrectAnswer(String answer) =>
      _s('Correct answer: $answer', 'சரியான விடை: $answer');

  String get quizExplanationLabel => _s('Explanation', 'விளக்கம்');

  String get quizNextQuestion => _s('Next question', 'அடுத்த வினா');

  String get quizSeeResults => _s('See results', 'முடிவுகளைப் பார்');

  String get quizResultsTitle => _s('Quiz complete', 'வினாடி முடிந்தது');

  String quizScoreLabel(int score, int total) =>
      _s('$score / $total correct', '$total-இல் $score சரி');

  String quizScorePercent(int percent) => _s('$percent%', '$percent%');

  String get quizResultPerfect => _s(
    'Excellent — every answer is correct!',
    'அருமை — எல்லா விடைகளும் சரி!',
  );

  String get quizResultGood => _s(
    'Good work — review the explanations to improve.',
    'நல்ல முயற்சி — மேலும் மேம்பட விளக்கங்களைப் பாருங்கள்.',
  );

  String get quizResultKeepPractising => _s(
    'Keep practising — read the explanations and try again.',
    'தொடர்ந்து பயிற்சி செய்யுங்கள் — விளக்கங்களைப் படித்து மீண்டும் '
        'முயலுங்கள்.',
  );

  String get quizReviewTitle =>
      _s('Review your answers', 'உங்கள் விடைகளை மீள்பார்வை செய்யுங்கள்');

  String get quizYourAnswer => _s('Your answer', 'உங்கள் விடை');

  String get quizCorrectAnswerLabel => _s('Correct answer', 'சரியான விடை');

  String get quizAnswerCorrect => _s('Correct', 'சரி');

  String get quizAnswerIncorrect => _s('Incorrect', 'தவறு');

  String get quizTryAgain => _s('Try again', 'மீண்டும் முயற்சி செய்');

  String get quizBackToQuizzes =>
      _s('Back to quizzes', 'வினாடிகளுக்குத் திரும்பு');

  String get quizResultsSummary => _s('Your result', 'உங்கள் முடிவு');

  String quizBestScore(int best, int total) =>
      _s('Best: $best / $total', 'சிறந்தது: $best / $total');

  String get quizNotAttempted =>
      _s('Not attempted yet', 'இன்னும் முயற்சிக்கவில்லை');

  String get quizWeakTitle =>
      _s('Your weak topics', 'உங்கள் பலவீனமான தலைப்புகள்');

  String get quizWeakSubtitle => _s(
    'Based on your latest quiz scores. Review these topics first.',
    'உங்கள் சமீபத்திய வினாடி மதிப்பெண்களின் அடிப்படையில். இந்தத் '
        'தலைப்புகளை முதலில் பாருங்கள்.',
  );

  String get quizWeakHubIntro => _s(
    'These topics had missed answers in your latest quizzes. Retake a quiz to '
        'strengthen them.',
    'உங்கள் சமீபத்திய வினாடிகளில் தவறிய விடைகளைக் கொண்ட தலைப்புகள். '
        'வலுப்படுத்த மீண்டும் ஒரு வினாடியை எடுங்கள்.',
  );

  String get quizWeakBadge => _s('Needs review', 'மீள்பார்வை தேவை');

  String quizWeakScore(int score, int total, int percent) => _s(
    '$score / $total correct · $percent%',
    '$total-இல் $score சரி · $percent%',
  );

  String get quizWeakRetake => _s('Retake quiz', 'வினாடியை மீண்டும் எடு');

  String get quizWeakReviewTopic =>
      _s('Review lessons', 'பாடங்களை மீள்பார்வை செய்');

  String get quizWeakResultTitle =>
      _s('Topic to review', 'மீள்பார்வை செய்ய வேண்டிய தலைப்பு');

  String quizWeakResultMessage(int missed, int total) => _s(
    'You missed $missed of $total answers. Review the lesson, then try the '
        'quiz again.',
    '$total-இல் $missed விடைகளைத் தவறவிட்டீர்கள். பாடத்தைப் பார்த்து, '
        'பின்னர் வினாடியை மீண்டும் முயலுங்கள்.',
  );

  String get quizWeakReviewLesson =>
      _s('Review lesson', 'பாடத்தை மீள்பார்வை செய்');

  // Certification assessments
  String get certBannerTitle =>
      _s('Certification assessments', 'சான்றிதழ் மதிப்பீடுகள்');

  String get certBannerSubtitle => _s(
    'Earn Beginner, Intermediate and Final certification badges.',
    'தொடக்கநிலை, இடைநிலை மற்றும் இறுதிச் சான்றிதழ் பதக்கங்களைப் பெறுங்கள்.',
  );

  String get certBannerButton =>
      _s('Open certification path', 'சான்றிதழ் பாதையைத் திற');

  String get certHubTitle => _s('Certification path', 'சான்றிதழ் பாதை');

  String get certHubHeadline => _s(
    'Earn your LICENSIA certifications',
    'உங்கள் LICENSIA சான்றிதழ்களைப் பெறுங்கள்',
  );

  String get certHubIntro => _s(
    'Pass three assessments in order: Beginner, Intermediate and Final '
        'certification. Each pass unlocks the next level, and your progress is '
        'saved on this device.',
    'தொடக்கநிலை, இடைநிலை மற்றும் இறுதிச் சான்றிதழ் என மூன்று மதிப்பீடுகளை '
        'வரிசையாக வெற்றி பெறுங்கள். ஒவ்வொரு வெற்றியும் அடுத்த நிலையைத் '
        'திறக்கும்; உங்கள் முன்னேற்றம் இந்தச் சாதனத்தில் சேமிக்கப்படும்.',
  );

  String certEarnedCount(int earned, int total) => _s(
    '$earned of $total certifications earned',
    '$total சான்றிதழ்களில் $earned பெற்றுவிட்டீர்கள்',
  );

  String certPassMark(int pass, int total) =>
      _s('Pass mark: $pass / $total', 'தேர்ச்சி மதிப்பெண்: $pass / $total');

  String certQuestionCount(int count) =>
      _s('$count questions', '$count வினாக்கள்');

  String get certStartButton => _s('Start assessment', 'மதிப்பீட்டைத் தொடங்கு');

  String get certRetakeButton => _s('Retake', 'மீண்டும் எடு');

  String get certLocked => _s('Locked', 'பூட்டப்பட்டது');

  String get certCertified => _s('Certified', 'சான்றளிக்கப்பட்டது');

  String get certAvailable => _s('Available', 'கிடைக்கிறது');

  String certUnlockHint(String level) => _s(
    'Pass the $level to unlock this assessment.',
    'இந்த மதிப்பீட்டைத் திறக்க $level-இல் தேர்ச்சி பெறுங்கள்.',
  );

  String certBestScore(int score, int total) =>
      _s('Best score: $score / $total', 'சிறந்த மதிப்பெண்: $score / $total');

  String get certSubmitButton =>
      _s('Submit assessment', 'மதிப்பீட்டைச் சமர்ப்பி');

  String get certPassedTitle =>
      _s('Assessment passed!', 'மதிப்பீட்டில் தேர்ச்சி!');

  String get certFailedTitle =>
      _s('Not passed yet', 'இன்னும் தேர்ச்சி பெறவில்லை');

  String certPassedMessage(String level) => _s(
    'Well done — certification earned: $level.',
    'வாழ்த்துகள் — பெற்ற சான்றிதழ்: $level.',
  );

  String certFailedMessage(int pass, int total) => _s(
    'You need $pass of $total correct to pass. Review the explanations and '
        'try again.',
    'தேர்ச்சி பெற $total-இல் $pass சரியான விடைகள் தேவை. விளக்கங்களைப் '
        'படித்து மீண்டும் முயலுங்கள்.',
  );

  String get certFinalEarned => _s(
    'Final certification earned — you completed the full path!',
    'இறுதிச் சான்றிதழ் கிடைத்தது — முழுப் பாதையையும் முடித்துவிட்டீர்கள்!',
  );

  String get certCertificateTitle =>
      _s('Certificate earned', 'சான்றிதழ் கிடைத்தது');

  String certCertificateBody(String level, int score, int total) => _s(
    'You passed the $level assessment with $score / $total correct.',
    '$level மதிப்பீட்டில் $total-இல் $score சரியாகப் பதிலளித்துத் தேர்ச்சி '
        'பெற்றீர்கள்.',
  );

  String get certBackToPath =>
      _s('Back to certification path', 'சான்றிதழ் பாதைக்குத் திரும்பு');

  String certContinueWith(String title) =>
      _s('Continue: $title', 'தொடரவும்: $title');

  String get certDashboardTitle => _s('Certifications', 'சான்றிதழ்கள்');

  String get certDashboardMessage => _s(
    'Pass the Beginner, Intermediate and Final assessments to earn all three '
        'badges.',
    'மூன்று பதக்கங்களையும் பெற தொடக்கநிலை, இடைநிலை மற்றும் இறுதி '
        'மதிப்பீடுகளில் தேர்ச்சி பெறுங்கள்.',
  );

  String get certDashboardOpen =>
      _s('Open certification path', 'சான்றிதழ் பாதையைத் திற');

  String get certViewCertificate => _s('View certificate', 'சான்றிதழைப் பார்');

  String get certDocumentTitle =>
      _s('Certificate of Completion', 'நிறைவுச் சான்றிதழ்');

  String get certKicker => _s('LEARNING CERTIFICATION', 'கற்றல் சான்றளிப்பு');

  String get certLevelLabel => _s('Certification earned', 'பெற்ற சான்றிதழ்');

  String get certScoreLabel => _s('Assessment score', 'மதிப்பீட்டு மதிப்பெண்');

  String get certCancel => _s('Cancel', 'ரத்து செய்');

  String get certVerificationCodeLabel =>
      _s('Verification code', 'சரிபார்ப்புக் குறியீடு');

  String certVerificationCode(String code) =>
      _s('Verification code: $code', 'சரிபார்ப்புக் குறியீடு: $code');

  String get certCopyCode => _s('Copy code', 'குறியீட்டை நகலெடு');

  String get certCodeCopied => _s(
    'Verification code copied',
    'சரிபார்ப்புக் குறியீடு நகலெடுக்கப்பட்டது',
  );

  String get certEditName => _s('Edit name', 'பெயரை மாற்று');

  String get certNameLabel =>
      _s('Name on certificate', 'சான்றிதழில் உள்ள பெயர்');

  String get certNameSave => _s('Save name', 'பெயரைச் சேமி');

  String get certNameRequired => _s(
    'Enter a name for the certificate.',
    'சான்றிதழுக்கு ஒரு பெயரை உள்ளிடுங்கள்.',
  );

  String get certNameUpdated =>
      _s('Certificate name updated', 'சான்றிதழ் பெயர் புதுப்பிக்கப்பட்டது');

  String get certDefaultHolder => _s('LICENSIA Learner', 'LICENSIA கற்பவர்');

  String get certPresentedTo => _s('This certifies that', 'இது சான்றளிக்கிறது');

  String get certHasCompleted =>
      _s('has successfully completed the', 'இவர் வெற்றிகரமாக முடித்துள்ளார்');

  String get certIssuedOn => _s('Issued on', 'வழங்கப்பட்ட நாள்');

  String certScoreSummary(int score, int total, int percent) => _s(
    'Assessment score: $score / $total ($percent%)',
    'மதிப்பீட்டு மதிப்பெண்: $total-இல் $score ($percent%)',
  );

  String get certOfficialSeal =>
      _s('Verified Learning', 'சரிபார்க்கப்பட்ட கற்றல்');

  String get certSignatory =>
      _s('LICENSIA Learning Team', 'LICENSIA கற்றல் குழு');

  String get certAuthorizedSignature =>
      _s('Authorised signature', 'அதிகாரப்பூர்வக் கையொப்பம்');

  String get certVerificationHint => _s(
    'Share this code so the certificate can be verified.',
    'சான்றிதழைச் சரிபார்க்க இந்தக் குறியீட்டைப் பகிருங்கள்.',
  );

  String get certVerifyOpen => _s('Verify a code', 'குறியீட்டைச் சரிபார்');

  String get certVerifyTitle =>
      _s('Verify a certificate', 'சான்றிதழைச் சரிபார்');

  String get certVerifyIntro => _s(
    'Enter the verification code printed on a LICENSIA certificate.',
    'LICENSIA சான்றிதழில் உள்ள சரிபார்ப்புக் குறியீட்டை உள்ளிடுங்கள்.',
  );

  String get certVerifyInputLabel =>
      _s('Verification code', 'சரிபார்ப்புக் குறியீடு');

  String get certVerifyHint => _s(
    'For example, LIC-ABCD-EFGH-JKLM',
    'எடுத்துக்காட்டு: LIC-ABCD-EFGH-JKLM',
  );

  String get certVerifyAction =>
      _s('Verify certificate', 'சான்றிதழைச் சரிபார்');

  String get certVerifyValidTitle =>
      _s('Certificate verified', 'சான்றிதழ் சரிபார்க்கப்பட்டது');

  String get certVerifyInvalidTitle =>
      _s('Certificate not found', 'சான்றிதழ் கிடைக்கவில்லை');

  String get certVerifyInvalidBody => _s(
    'Check the code and try again. Certificates are checked against those '
        'saved on this device.',
    'குறியீட்டைச் சரிபார்த்து மீண்டும் முயலுங்கள். இந்தச் சாதனத்தில் '
        'சேமிக்கப்பட்ட சான்றிதழ்களுடன் மட்டுமே சரிபார்க்கப்படும்.',
  );

  String get certVerifyLocalNote => _s(
    'Works offline: verification uses certificates saved on this device.',
    'இணையம் இல்லாமல் செயல்படும்: இந்தச் சாதனத்தில் சேமிக்கப்பட்ட '
        'சான்றிதழ்களைக் கொண்டு சரிபார்க்கப்படும்.',
  );

  String certDate(DateTime date) {
    const englishMonths = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const tamilMonths = [
      'ஜனவரி',
      'பிப்ரவரி',
      'மார்ச்',
      'ஏப்ரல்',
      'மே',
      'ஜூன்',
      'ஜூலை',
      'ஆகஸ்ட்',
      'செப்டம்பர்',
      'அக்டோபர்',
      'நவம்பர்',
      'டிசம்பர்',
    ];
    final months = _ta ? tamilMonths : englishMonths;
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // Learning modules and lessons
  String get learningModulesTitle => _s('Learning modules', 'கற்றல் தொகுதிகள்');

  String learningModulesSummary(int modules, int lessons) => _s(
    '$modules modules · $lessons lessons',
    '$modules தொகுதிகள் · $lessons பாடங்கள்',
  );

  String moduleLessonsProgress(int done, int total) => _s(
    '$done of $total lessons complete',
    '$total பாடங்களில் $done முடிந்தது',
  );

  String get moduleComplete => _s('Module complete', 'தொகுதி முடிந்தது');

  String get moduleRecommended => _s('Recommended', 'பரிந்துரைக்கப்பட்டது');

  String lessonMinutes(int minutes) =>
      _s('$minutes min read', '$minutes நிமிட வாசிப்பு');

  String lessonOf(int current, int total) =>
      _s('Lesson $current of $total', 'பாடம் $current / $total');

  String get lessonExample => _s('Example', 'எடுத்துக்காட்டு');

  String get lessonTakeaways => _s('Key takeaways', 'முக்கிய குறிப்புகள்');

  String get lessonMarkComplete =>
      _s('Mark lesson complete', 'பாடத்தை முடிந்ததாகக் குறி');

  String get lessonCompleted => _s('Lesson completed', 'பாடம் முடிந்தது');

  String get previousLesson => _s('Previous lesson', 'முந்தைய பாடம்');

  String get nextLesson => _s('Next lesson', 'அடுத்த பாடம்');

  String get backToModules => _s('Back to modules', 'தொகுதிகளுக்குத் திரும்பு');

  String get lessonFooterNote => _s(
    'Completing all lessons in a module also marks its topic as reviewed.',
    'ஒரு தொகுதியின் அனைத்துப் பாடங்களையும் முடித்தால் அதன் தலைப்பும் '
        'பார்த்ததாகக் குறிக்கப்படும்.',
  );

  // Library, bookmarks and offline reading
  String get addBookmark => _s('Add bookmark', 'புக்மார்க் சேர்');

  String get removeBookmark => _s('Remove bookmark', 'புக்மார்க் நீக்கு');

  String get saveOffline => _s('Save for offline', 'ஆஃப்லைனுக்கு சேமி');

  String get removeOffline => _s('Remove offline copy', 'ஆஃப்லைன் நகலை நீக்கு');

  String get savedOffline => _s('Saved offline', 'ஆஃப்லைனில் சேமிக்கப்பட்டது');

  String readingProgressLabel(int percent) =>
      _s('Reading progress: $percent%', 'வாசிப்பு முன்னேற்றம்: $percent%');

  String lessonCompletedOn(String date) =>
      _s('Completed on $date', '$date அன்று முடிந்தது');

  String get libraryTitle => _s('My library', 'என் நூலகம்');

  String get libraryBannerTitle => _s('My library', 'என் நூலகம்');

  String get libraryBannerSubtitle => _s(
    'Bookmarks, offline lessons and where you left off.',
    'புக்மார்க்குகள், ஆஃப்லைன் பாடங்கள் மற்றும் நீங்கள் நிறுத்திய இடம்.',
  );

  String get libraryBannerButton => _s('Open library', 'நூலகத்தைத் திற');

  String get librarySummaryTitle =>
      _s('Your reading space', 'உங்கள் வாசிப்பு இடம்');

  String librarySummaryBody(int done, int total) => _s(
    '$done of $total lessons marked complete',
    '$total பாடங்களில் $done முடிந்ததாகக் குறிக்கப்பட்டுள்ளது',
  );

  String libraryStatBookmarks(int count) =>
      _s('Bookmarks: $count', 'புக்மார்க்குகள்: $count');

  String libraryStatOffline(int count) =>
      _s('Offline: $count', 'ஆஃப்லைன்: $count');

  String get continueReading => _s('Continue reading', 'வாசிப்பைத் தொடரவும்');

  String get continueReadingAction => _s('Continue', 'தொடரவும்');

  String get offlineReadings => _s('Saved offline', 'ஆஃப்லைனில் சேமித்தவை');

  String get offlineLibraryNote => _s(
    'Saved lessons stay readable without an internet connection on this device.',
    'சேமித்த பாடங்கள் இந்தச் சாதனத்தில் இணையம் இல்லாமலும் படிக்கக்கூடியதாக '
        'இருக்கும்.',
  );

  String get libraryContinueEmpty => _s(
    'Open a lesson to pick up where you left off.',
    'எங்கு நிறுத்தினீர்களோ அங்கிருந்து தொடர ஒரு பாடத்தைத் திறக்கவும்.',
  );

  String get libraryOfflineEmpty => _s(
    'No offline lessons yet. Open a lesson and tap Save for offline.',
    'ஆஃப்லைன் பாடங்கள் இன்னும் இல்லை. ஒரு பாடத்தைத் திறந்து ஆஃப்லைனுக்கு '
        'சேமி என்பதைத் தட்டவும்.',
  );

  String get libraryBookmarksEmpty => _s(
    'No bookmarks yet. Tap the bookmark icon in any lesson.',
    'புக்மார்க்குகள் இன்னும் இல்லை. எந்தப் பாடத்திலும் புக்மார்க் ஐகானைத் '
        'தட்டவும்.',
  );

  String get bookmarksTitle => _s('Bookmarks', 'புக்மார்க்குகள்');

  // Learner feedback
  String get feedbackTitle => _s('Send feedback', 'கருத்தை அனுப்பு');

  String get feedbackTileTitle => _s('Send feedback', 'கருத்தை அனுப்பு');

  String get feedbackTileSubtitle => _s(
    'Share ideas or report a problem',
    'யோசனைகளைப் பகிரவும் அல்லது சிக்கலைத் தெரிவிக்கவும்',
  );

  String get feedbackSubtitle => _s(
    'Tell us what works, what is confusing or what you would like to see next. '
        'Feedback is stored on this device.',
    'எது சரியாக உள்ளது, எது குழப்பமாக உள்ளது அல்லது அடுத்து என்ன வேண்டும் '
        'எனச் சொல்லுங்கள். கருத்து இந்தச் சாதனத்தில் சேமிக்கப்படும்.',
  );

  String get feedbackCategoryLabel => _s('Topic', 'தலைப்பு');

  String get feedbackMessageLabel => _s('Your message', 'உங்கள் செய்தி');

  String get feedbackMessageHint => _s(
    'Describe the issue or idea...',
    'சிக்கல் அல்லது யோசனையை விவரிக்கவும்...',
  );

  String get feedbackMessageRequired => _s(
    'Write a short message first.',
    'முதலில் ஒரு சிறிய செய்தியை எழுதுங்கள்.',
  );

  String get feedbackSubmit => _s('Send feedback', 'கருத்தை அனுப்பு');

  String get feedbackSent => _s(
    'Thanks! Your feedback was saved.',
    'நன்றி! உங்கள் கருத்து சேமிக்கப்பட்டது.',
  );

  String get feedbackMineTitle => _s('Your feedback', 'உங்கள் கருத்துகள்');

  String get feedbackMineEmpty => _s(
    'You have not sent feedback yet.',
    'நீங்கள் இன்னும் கருத்து அனுப்பவில்லை.',
  );

  String feedbackStatus(FeedbackStatus status) {
    switch (status) {
      case FeedbackStatus.newFeedback:
        return _s('New', 'புதியது');
      case FeedbackStatus.reviewing:
        return _s('Reviewing', 'பரிசீலனையில்');
      case FeedbackStatus.resolved:
        return _s('Resolved', 'தீர்க்கப்பட்டது');
    }
  }

  String get feedbackAdminNoteLabel => _s('Admin note', 'நிர்வாகக் குறிப்பு');

  // Admin panel
  String get adminTitle => _s('Admin panel', 'நிர்வாகப் பலகை');

  String get adminSubtitle => _s(
    'Manage local users, lessons, quizzes, questions and feedback.',
    'உள்ளூர் பயனர்கள், பாடங்கள், வினாவிடைகள், வினாக்கள் மற்றும் கருத்துகளை '
        'நிர்வகிக்கவும்.',
  );

  String get adminEntrySubtitle => _s(
    'Manage users, content and feedback',
    'பயனர்கள், உள்ளடக்கம் மற்றும் கருத்துகளை நிர்வகிக்கவும்',
  );

  String get adminTabOverview => _s('Overview', 'மேலோட்டம்');

  String get adminTabUsers => _s('Users', 'பயனர்கள்');

  String get adminTabLessons => _s('Lessons', 'பாடங்கள்');

  String get adminTabQuizzes => _s('Quizzes', 'வினாவிடைகள்');

  String get adminTabFeedback => _s('Feedback', 'கருத்துகள்');

  String get adminAdminOnly =>
      _s('Administrator access required.', 'நிர்வாகி அணுகல் தேவை.');

  String get adminAdminOnlyBody => _s(
    'Sign in with an administrator account on this device to open the admin '
        'panel.',
    'இந்தச் சாதனத்தில் நிர்வாகிக் கணக்கில் உள்நுழைந்து நிர்வாகப் பலகையைத் '
        'திறக்கவும்.',
  );

  String get adminOverviewTitle => _s('Local workspace', 'உள்ளூர் பணியிடம்');

  String get adminOverviewNote => _s(
    'Everything is stored on this device. Changes apply immediately to the '
        'learner experience.',
    'அனைத்தும் இந்தச் சாதனத்தில் சேமிக்கப்படுகின்றன. மாற்றங்கள் உடனே பயனர் '
        'அனுபவத்தில் பொருந்தும்.',
  );

  String get adminUsersLabel => _s('Local users', 'உள்ளூர் பயனர்கள்');

  String get adminLessonsLabel => _s('Lessons', 'பாடங்கள்');

  String get adminQuizzesLabel => _s('Quizzes', 'வினாவிடைகள்');

  String get adminQuestionsLabel => _s('Questions', 'வினாக்கள்');

  String get adminFeedbackLabel => _s('Feedback entries', 'கருத்துப் பதிவுகள்');

  String get adminOpenFeedback =>
      _s('New feedback waiting', 'காத்திருக்கும் புதிய கருத்து');

  String get adminCustomContent =>
      _s('Customized content', 'தனிப்பயன் உள்ளடக்கம்');

  String get adminBundledContent =>
      _s('Bundled content', 'இணைக்கப்பட்ட உள்ளடக்கம்');

  String get adminResetContent =>
      _s('Restore bundled content', 'இணைக்கப்பட்ட உள்ளடக்கத்தை மீட்டமை');

  String get adminResetContentTitle =>
      _s('Restore bundled content?', 'இணைக்கப்பட்ட உள்ளடக்கத்தை மீட்டமையா?');

  String get adminResetContentBody => _s(
    'This replaces all edited lessons, quizzes and questions with the original '
        'bundled curriculum.',
    'திருத்தப்பட்ட அனைத்துப் பாடங்கள், வினாவிடைகள் மற்றும் வினாக்களையும் மூல '
        'இணைக்கப்பட்ட பாடத்திட்டத்தால் மாற்றும்.',
  );

  String get adminResetConfirm => _s('Restore', 'மீட்டமை');

  String get adminResetDone => _s(
    'Bundled content restored.',
    'இணைக்கப்பட்ட உள்ளடக்கம் மீட்டமைக்கப்பட்டது.',
  );

  String get adminRefresh => _s('Sync with server', 'சேவையகத்துடன் ஒத்திசை');

  String get adminRefreshDone =>
      _s('Synced with the server.', 'சேவையகத்துடன் ஒத்திசைக்கப்பட்டது.');

  String get adminRefreshFailed => _s(
    'Could not reach the server. Showing saved data on this device.',
    'சேவையகத்தை அணுக முடியவில்லை. இந்தச் சாதனத்தில் சேமித்த தரவு காட்டப்படுகிறது.',
  );

  String get cancelAction => _s('Cancel', 'ரத்து');

  String get saveAction => _s('Save', 'சேமி');

  String get deleteAction => _s('Delete', 'நீக்கு');

  String get editAction => _s('Edit', 'திருத்து');

  String get addAction => _s('Add', 'சேர்');

  String get closeAction => _s('Close', 'மூடு');

  String get adminUsersTitle => _s('Users', 'பயனர்கள்');

  String adminUsersSummary(int total, int admins) => _s(
    '$total accounts · $admins admins',
    '$total கணக்குகள் · $admins நிர்வாகிகள்',
  );

  String get adminRoleAdmin => _s('Admin', 'நிர்வாகி');

  String get adminRoleLearner => _s('Learner', 'கற்பவர்');

  String get adminYou => _s('You', 'நீங்கள்');

  String get adminMakeAdmin => _s('Make admin', 'நிர்வாகியாக்கு');

  String get adminMakeLearner => _s('Change to learner', 'கற்பவராக மாற்று');

  String get adminDeleteUser => _s('Delete user', 'பயனரை நீக்கு');

  String get adminDeleteUserTitle =>
      _s('Delete this local account?', 'இந்த உள்ளூர்க் கணக்கை நீக்கவா?');

  String adminDeleteUserBody(String email) => _s(
    '$email will be removed from this device. This cannot be undone.',
    '$email இந்தச் சாதனத்திலிருந்து நீக்கப்படும். இதைத் திரும்பப் பெற முடியாது.',
  );

  String get adminUserUpdated =>
      _s('Role updated.', 'பங்கு புதுப்பிக்கப்பட்டது.');

  String get adminUserRemoved => _s('User deleted.', 'பயனர் நீக்கப்பட்டார்.');

  String get adminRoleBlocked => _s(
    'At least one administrator is required.',
    'குறைந்தது ஒரு நிர்வாகி தேவை.',
  );

  String get adminCannotDeleteSelf => _s(
    'You cannot delete the account you are signed in with.',
    'நீங்கள் உள்நுழைந்துள்ள கணக்கை நீக்க முடியாது.',
  );

  String get adminNoUsers =>
      _s('No local accounts yet.', 'உள்ளூர்க் கணக்குகள் இன்னும் இல்லை.');

  String adminJoinedOn(String date) =>
      _s('Joined $date', '$date அன்று சேர்ந்தார்');

  String get adminJoinedUnknown =>
      _s('Join date unknown', 'சேர்ந்த தேதி தெரியவில்லை');

  String get adminLessonsTitle => _s('Lessons', 'பாடங்கள்');

  String adminLessonsSummary(int lessons, int modules) => _s(
    '$lessons lessons across $modules modules',
    '$modules தொகுதிகளில் $lessons பாடங்கள்',
  );

  String get adminAddLesson => _s('Add lesson', 'பாடம் சேர்');

  String get adminEditLesson => _s('Edit lesson', 'பாடத்தைத் திருத்து');

  String get adminNewLesson => _s('New lesson', 'புதிய பாடம்');

  String get adminLessonTitle => _s('Lesson title', 'பாடத் தலைப்பு');

  String get adminLessonModule => _s('Module', 'தொகுதி');

  String get adminEnglish => _s('English', 'ஆங்கிலம்');

  String get adminTamil => _s('Tamil', 'தமிழ்');

  String get adminEnglishRequired =>
      _s('English text is required.', 'ஆங்கில உரை தேவை.');

  String get adminMinutes =>
      _s('Reading time (minutes)', 'வாசிப்பு நேரம் (நிமிடங்கள்)');

  String get adminMinutesInvalid => _s(
    'Enter minutes between 1 and 600.',
    '1 முதல் 600 வரையிலான நிமிடங்களை உள்ளிடவும்.',
  );

  String get adminSummaryLabel => _s('Short summary', 'சுருக்கம்');

  String get adminSectionsLabel => _s('Lesson sections', 'பாடப் பிரிவுகள்');

  String get adminAddSection => _s('Add section', 'பிரிவைச் சேர்');

  String get adminRemoveSection => _s('Remove section', 'பிரிவை நீக்கு');

  String get adminSectionHeading => _s('Section heading', 'பிரிவுத் தலைப்பு');

  String get adminSectionParagraphs =>
      _s('Paragraphs (one per line)', 'பத்திகள் (ஒரு வரிக்கு ஒன்று)');

  String get adminParagraphsRequired =>
      _s('Add at least one paragraph.', 'குறைந்தது ஒரு பத்தி சேர்க்கவும்.');

  String get adminSectionsRequired =>
      _s('Add at least one section.', 'குறைந்தது ஒரு பிரிவு சேர்க்கவும்.');

  String get adminTakeawaysLabel => _s(
    'Key takeaways (one per line)',
    'முக்கிய குறிப்புகள் (ஒரு வரிக்கு ஒன்று)',
  );

  String get adminExampleLabel =>
      _s('Example (optional)', 'எடுத்துக்காட்டு (விருப்பம்)');

  String get adminSaveLesson => _s('Save lesson', 'பாடத்தைச் சேமி');

  String get adminSaving => _s('Saving...', 'சேமிக்கிறது...');

  String get adminLessonSaved => _s('Lesson saved.', 'பாடம் சேமிக்கப்பட்டது.');

  String get adminLessonDeleted =>
      _s('Lesson deleted.', 'பாடம் நீக்கப்பட்டது.');

  String get adminDeleteLesson => _s('Delete lesson', 'பாடத்தை நீக்கு');

  String adminDeleteLessonTitle(String title) =>
      _s('Delete "$title"?', '"$title" ஐ நீக்கவா?');

  String get adminDeleteLessonBody => _s(
    'Learners will no longer see this lesson. Bookmarks and offline copies for '
        'it will be removed.',
    'இனி கற்பவர்களுக்கு இந்தப் பாடம் தெரியாது. இதற்கான புக்மார்க்குகளும் '
        'ஆஃப்லைன் நகல்களும் நீக்கப்படும்.',
  );

  String get adminNoLessons => _s(
    'No lessons in this module yet.',
    'இந்தத் தொகுதியில் பாடங்கள் இன்னும் இல்லை.',
  );

  String get adminQuizzesTitle => _s('Quizzes', 'வினாவிடைகள்');

  String adminQuizzesSummary(int quizzes, int questions) => _s(
    '$quizzes quizzes · $questions questions',
    '$quizzes வினாவிடைகள் · $questions வினாக்கள்',
  );

  String get adminAddQuiz => _s('Add quiz', 'வினாவிடையைச் சேர்');

  String get adminEditQuiz => _s('Edit quiz', 'வினாவிடையைத் திருத்து');

  String get adminNewQuiz => _s('New quiz', 'புதிய வினாவிடை');

  String get adminQuizTitle => _s('Quiz title', 'வினாவிடைத் தலைப்பு');

  String get adminQuizDescription => _s('Description', 'விளக்கம்');

  String get adminSaveQuiz => _s('Save quiz', 'வினாவிடையைச் சேமி');

  String get adminQuizSaved => _s('Quiz saved.', 'வினாவிடை சேமிக்கப்பட்டது.');

  String get adminQuizDeleted => _s('Quiz deleted.', 'வினாவிடை நீக்கப்பட்டது.');

  String get adminDeleteQuiz => _s('Delete quiz', 'வினாவிடையை நீக்கு');

  String adminDeleteQuizTitle(String title) =>
      _s('Delete "$title"?', '"$title" ஐ நீக்கவா?');

  String get adminDeleteQuizBody => _s(
    'This removes the quiz and all of its questions from the learner experience.',
    'இது வினாவிடையையும் அதன் அனைத்து வினாக்களையும் கற்பவர் அனுபவத்திலிருந்து '
        'நீக்கும்.',
  );

  String get adminQuestionsTitle => _s('Questions', 'வினாக்கள்');

  String get adminAddQuestion => _s('Add question', 'வினாவைச் சேர்');

  String get adminEditQuestion => _s('Edit question', 'வினாவைத் திருத்து');

  String get adminNewQuestion => _s('New question', 'புதிய வினா');

  String get adminQuestionPrompt => _s('Question', 'வினா');

  String adminOptionLabel(int number) =>
      _s('Option $number', 'விருப்பம் $number');

  String get adminCorrectOption => _s('Correct answer', 'சரியான விடை');

  String get adminExplanation => _s('Explanation', 'விளக்கம்');

  String get adminOptionsRequired =>
      _s('Fill in all four options.', 'நான்கு விருப்பங்களையும் நிரப்பவும்.');

  String get adminSaveQuestion => _s('Save question', 'வினாவைச் சேமி');

  String get adminQuestionSaved =>
      _s('Question saved.', 'வினா சேமிக்கப்பட்டது.');

  String get adminQuestionDeleted =>
      _s('Question deleted.', 'வினா நீக்கப்பட்டது.');

  String get adminDeleteQuestion => _s('Delete question', 'வினாவை நீக்கு');

  String get adminDeleteQuestionTitle =>
      _s('Delete this question?', 'இந்த வினாவை நீக்கவா?');

  String get adminDeleteQuestionBody => _s(
    'Learners will no longer answer this question.',
    'இனி கற்பவர்கள் இந்த வினாவுக்குப் பதிலளிக்க மாட்டார்கள்.',
  );

  String get adminNoQuestions => _s(
    'No questions yet. Add at least one question before learners can take this '
        'quiz.',
    'வினாக்கள் இன்னும் இல்லை. கற்பவர்கள் இந்த வினாவிடையை எடுப்பதற்கு முன் '
        'குறைந்தது ஒரு வினாவைச் சேர்க்கவும்.',
  );

  String get adminQuizNoQuestionsBadge => _s('No questions', 'வினாக்கள் இல்லை');

  String get adminFeedbackTitle =>
      _s('Feedback moderation', 'கருத்து மதிப்பாய்வு');

  String adminFeedbackSummary(int total, int pending) => _s(
    '$total entries · $pending waiting',
    '$total பதிவுகள் · $pending காத்திருக்கின்றன',
  );

  String get adminFeedbackEmpty => _s(
    'No feedback entries match this filter.',
    'இந்த வடிகட்டலுக்குப் பொருந்தும் கருத்துகள் இல்லை.',
  );

  String get adminFilterAll => _s('All', 'அனைத்தும்');

  String get adminDeleteFeedback => _s('Delete feedback', 'கருத்தை நீக்கு');

  String get adminDeleteFeedbackTitle =>
      _s('Delete this feedback?', 'இந்தக் கருத்தை நீக்கவா?');

  String get adminDeleteFeedbackBody => _s(
    'The entry and any admin note will be removed from this device.',
    'பதிவும் நிர்வாகக் குறிப்பும் இந்தச் சாதனத்திலிருந்து நீக்கப்படும்.',
  );

  String get adminFeedbackDeleted =>
      _s('Feedback deleted.', 'கருத்து நீக்கப்பட்டது.');

  String get adminFeedbackStatusUpdated =>
      _s('Status updated.', 'நிலை புதுப்பிக்கப்பட்டது.');

  String get adminEditNote => _s('Edit note', 'குறிப்பைத் திருத்து');

  String get adminAddNote => _s('Add note', 'குறிப்பைச் சேர்');

  String get adminClearNote => _s('Clear note', 'குறிப்பை அழி');

  String get adminNoteHint => _s(
    'Internal note for administrators',
    'நிர்வாகிகளுக்கான உள்ளகக் குறிப்பு',
  );

  String get adminSaveNote => _s('Save note', 'குறிப்பைச் சேமி');

  String get adminNoteSaved => _s('Note saved.', 'குறிப்பு சேமிக்கப்பட்டது.');

  String get adminMarkReviewing => _s('Start review', 'மதிப்பாய்வைத் தொடங்கு');

  String get adminMarkResolved => _s('Resolve', 'தீர்க்கப்பட்டதாகக் குறி');

  String get adminReopen => _s('Reopen', 'மீண்டும் திற');

  String get adminAnonymous =>
      _s('Anonymous learner', 'அடையாளம் தெரியாத கற்பவர்');

  String get quizUnavailableTitle =>
      _s('Quiz unavailable', 'வினாவிடை கிடைக்கவில்லை');

  String get quizUnavailableBody => _s(
    'This quiz has no questions yet. Check back soon.',
    'இந்த வினாவிடையில் இன்னும் வினாக்கள் இல்லை. விரைவில் மீண்டும் பாருங்கள்.',
  );

  // Language switcher
  String get language => _s('Language', 'மொழி');

  String get changeLanguage => _s('Change language', 'மொழியை மாற்றுக');
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'ta';

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture<AppStrings>(AppStrings(locale));

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}
