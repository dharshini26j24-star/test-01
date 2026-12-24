import '../data/learning_content.dart';
import '../data/quiz_content.dart';
import '../models/assessment.dart';
import '../models/assistant.dart';
import '../models/learning.dart';
import '../models/quiz.dart';
import 'search_service.dart';

/// Offline rule-based learning assistant that gives educational guidance,
/// explanations and next-step recommendations from bundled LICENSIA content.
class LearningAssistantEngine {
  const LearningAssistantEngine();

  static const Set<String> _greetingTokens = {
    'hi',
    'hello',
    'hey',
    'vanakkam',
    'வணக்கம்',
  };

  static const Set<String> _thanksPhrases = {
    'thanks',
    'thank you',
    'thankyou',
    'நன்றி',
    'மிக்க நன்றி',
  };

  AssistantReply welcome() {
    return const AssistantReply(
      intent: AssistantIntent.greeting,
      message: LocalizedText(
        'Hi! I am the LICENSIA learning assistant. I can explain copyright '
            'and licensing topics, suggest what to learn next and help you '
            'plan for quizzes and certificates. What would you like to '
            'explore?',
        'வணக்கம்! நான் LICENSIA கற்றல் உதவியாளர். பதிப்புரிமை மற்றும் '
            'உரிமமிடல் தலைப்புகளை விளக்கவும், அடுத்து என்ன கற்பது என்று '
            'பரிந்துரைக்கவும், வினாடி வினா மற்றும் சான்றிதழ்களுக்குத் '
            'திட்டமிடவும் என்னால் முடியும். எதைப் பற்றி அறிய '
            'விரும்புகிறீர்கள்?',
      ),
    );
  }

  /// Detects the learner's intent from an English or Tamil question.
  static AssistantIntent detectIntent(String rawQuery) {
    final query = SearchService.normalize(rawQuery);
    if (query.isEmpty) return AssistantIntent.fallback;

    final tokens = query
        .split(' ')
        .where((token) => token.isNotEmpty)
        .toList(growable: false);
    if (tokens.isNotEmpty &&
        tokens.every(
          (token) => _greetingTokens.contains(token) || token == 'licensia',
        )) {
      return AssistantIntent.greeting;
    }
    if (_thanksPhrases.contains(query)) return AssistantIntent.thanks;

    if (_hasAny(query, const [
      'next',
      'what next',
      'what should i learn',
      'what to learn',
      'where do i start',
      'where should i start',
      'start learning',
      'next lesson',
      'continue learning',
      'அடுத்து',
      'அடுத்த பாடம்',
      'எங்கு தொடங்க',
      'எங்கிருந்து தொடங்க',
      'என்ன கற்க',
      'தொடங்க வேண்டும்',
    ])) {
      return AssistantIntent.nextStep;
    }

    if (_hasAny(query, const [
      'progress',
      'how am i doing',
      'my score',
      'my level',
      'completed lessons',
      'how many lessons',
      'முன்னேற்றம்',
      'என் மதிப்பெண்',
      'எவ்வளவு முடித்த',
      'எத்தனை பாடங்கள்',
    ])) {
      return AssistantIntent.progress;
    }

    if (_hasAny(query, const [
      'study plan',
      'how to study',
      'how do i prepare',
      'prepare for',
      'certificate',
      'certification',
      'exam',
      'revision plan',
      'படிப்புத் திட்டம்',
      'திட்டம்',
      'தயார்',
      'சான்றிதழ்',
      'தேர்வு',
      'மனப்பாடம்',
    ])) {
      return AssistantIntent.studyPlan;
    }

    if (_hasAny(query, const [
      'which license',
      'which licence',
      'choose a license',
      'choose a licence',
      'choose license',
      'choose licence',
      'pick a license',
      'pick a licence',
      'best license',
      'best licence',
      'select a license',
      'select a licence',
      'share my work',
      'share my own',
      'license for my',
      'licence for my',
      'எந்த உரிமம்',
      'உரிமம் தேர்வு',
      'உரிமத்தைத்',
      'உரிமத்தை',
      'தேர்வு செய்ய',
      'என் படைப்பை பகிர',
      'என் படைப்பைப் பகிர',
      'பகிர எந்த',
    ])) {
      return AssistantIntent.chooseLicense;
    }

    if (_hasAny(query, const [
      'fair use',
      'fair dealing',
      'நியாயமான பயன்பாடு',
      'நியாயமான கையாளுகை',
      'நியாயமான',
    ])) {
      return AssistantIntent.fairUse;
    }

    if (_hasAny(query, const [
      'public domain',
      'cc0',
      'cc zero',
      'பொது உரிமை',
      'காலாவதி',
    ])) {
      return AssistantIntent.publicDomain;
    }

    if (_hasAny(query, const [
      'attribution',
      'credit',
      'tasl',
      'cite',
      'citation',
      'நன்றி',
      'மேற்கோள்',
      'படைப்பாளர்',
    ])) {
      return AssistantIntent.attribution;
    }

    if (_hasAny(query, const [
      'infringement',
      'infringe',
      'takedown',
      'stolen',
      'without permission',
      'someone used my',
      'copied my',
      'மீறல்',
      'திருட',
      'அனுமதியின்றி',
      'நீக்க',
    ])) {
      return AssistantIntent.infringement;
    }

    if (_hasAny(query, const [
      'creative commons',
      'cc by',
      'cc license',
      'cc licence',
      'license',
      'licence',
      'licensing',
      'உரிமம்',
      'உரிமங்கள்',
      'லைசென்ஸ்',
      'உரிமமிடல்',
    ])) {
      return AssistantIntent.creativeCommons;
    }

    if (_hasAny(query, const [
      'copyright',
      'registration',
      'register',
      'notice',
      '©',
      'பதிப்புரிமை',
      'பதிவு',
      'அறிவிப்பு',
    ])) {
      return AssistantIntent.copyrightBasics;
    }

    if (_hasAny(query, const [
      'account',
      'offline',
      'password',
      'tamil',
      'language',
      'privacy',
      'free',
      'data',
      'கணக்கு',
      'கடவுச்சொல்',
      'ஆஃப்லைன்',
      'தமிழ்',
      'இலவசம்',
      'தனியுரிமை',
      'மொழி',
    ])) {
      return AssistantIntent.accountPrivacy;
    }

    return AssistantIntent.fallback;
  }

  static bool _hasAny(String query, List<String> keywords) {
    final padded = ' $query ';
    final tokens = query.split(' ').where((token) => token.isNotEmpty).toSet();
    for (final raw in keywords) {
      final keyword = SearchService.normalize(raw);
      if (keyword.isEmpty) continue;
      if (keyword.contains(' ')) {
        if (padded.contains(' $keyword ')) return true;
        continue;
      }
      if (tokens.contains(keyword)) return true;
      if (keyword.length >= 4 &&
          tokens.any((token) => token.startsWith(keyword))) {
        return true;
      }
    }
    return false;
  }

  AssistantReply reply(
    String query, {
    AssistantContext context = const AssistantContext(),
  }) {
    final intent = detectIntent(query);
    switch (intent) {
      case AssistantIntent.greeting:
        return welcome();
      case AssistantIntent.thanks:
        return const AssistantReply(
          intent: AssistantIntent.thanks,
          message: LocalizedText(
            'You are welcome! Ask another question whenever you want to keep '
                'learning.',
            'மகிழ்ச்சி! தொடர்ந்து கற்றுக்கொள்ள விரும்பும்போது மற்றொரு '
                'கேள்வியைக் கேளுங்கள்.',
          ),
        );
      case AssistantIntent.nextStep:
        return _nextStepReply(context);
      case AssistantIntent.progress:
        return _progressReply(context);
      case AssistantIntent.studyPlan:
        return _studyPlanReply(context);
      case AssistantIntent.fairUse:
        return _fairUseReply();
      case AssistantIntent.creativeCommons:
        return _creativeCommonsReply();
      case AssistantIntent.chooseLicense:
        return _chooseLicenseReply();
      case AssistantIntent.attribution:
        return _attributionReply();
      case AssistantIntent.publicDomain:
        return _publicDomainReply();
      case AssistantIntent.infringement:
        return _infringementReply();
      case AssistantIntent.copyrightBasics:
        return _copyrightBasicsReply();
      case AssistantIntent.accountPrivacy:
        return _accountPrivacyReply();
      case AssistantIntent.fallback:
        return _fallbackReply();
    }
  }

  AssistantReply _nextStepReply(AssistantContext context) {
    final done = context.completedLessons.length;
    final total = kAllLessons.length;
    final next = _nextLesson(context);
    final weakQuiz = _weakQuiz(context);
    final actions = <AssistantAction>[
      if (next != null) AssistantAction(AssistantActionType.lesson, next.id),
      if (weakQuiz != null)
        AssistantAction(AssistantActionType.quiz, weakQuiz.id),
      if (context.assessment == null)
        const AssistantAction(AssistantActionType.assessment, '')
      else if (next == null)
        const AssistantAction(AssistantActionType.certification, ''),
    ];

    if (next == null) {
      return AssistantReply(
        intent: AssistantIntent.nextStep,
        message: LocalizedText(
          'You have completed all $total lessons! Keep your skills sharp by '
              'retaking a practice quiz'
              '${weakQuiz == null ? ' or moving on to the three-level certification path' : ''}.',
          'நீங்கள் $total பாடங்களையும் முடித்துவிட்டீர்கள்! பயிற்சி வினாடி '
              'வினாவை மீண்டும் எழுதி திறனைக் கூர்மையாக்குங்கள்'
              '${weakQuiz == null ? ' அல்லது மூன்று நிலைச் சான்றிதழ்ப் பாதைக்குச் செல்லுங்கள்' : ''}.',
        ),
        actions: actions,
      );
    }

    final module = moduleForLesson(next.id)!;
    final tailEn = StringBuffer();
    final tailTa = StringBuffer();
    if (weakQuiz != null) {
      tailEn.write(
        ' Your latest practice quiz for ${weakQuiz.title.en} flagged a topic '
        'to review, so retaking that quiz after the lesson will help.',
      );
      tailTa.write(
        ' உங்கள் சமீபத்திய பயிற்சி வினாடி வினா ${weakQuiz.title.ta} '
        'மீண்டும் பார்க்க வேண்டிய தலைப்பைக் காட்டியது; பாடத்திற்குப் '
        'பிறகு அதை மீண்டும் எழுதுவது உதவும்.',
      );
    }
    if (context.assessment == null) {
      tailEn.write(
        ' Taking the legal awareness check first will personalise your '
        'learning path.',
      );
      tailTa.write(
        ' முதலில் சட்ட விழிப்புணர்வுத் தேர்வைச் செய்தால் உங்கள் கற்றல் பாதை '
        'உங்களுக்கேற்ப தனிப்பயனாகும்.',
      );
    }

    return AssistantReply(
      intent: AssistantIntent.nextStep,
      message: LocalizedText(
        'You have completed $done of $total lessons. A good next step is '
            '“${next.title.en}” in the ${module.title.en} module '
            '(${next.minutes} minutes).${tailEn.toString()}',
        'நீங்கள் $total பாடங்களில் $done முடித்துள்ளீர்கள். அடுத்ததாக '
            '“${next.title.ta}” படிப்பது நல்லது; இது ${module.title.ta} '
            'தொகுதியில் உள்ளது (${next.minutes} நிமிடங்கள்).'
            '${tailTa.toString()}',
      ),
      actions: actions,
    );
  }

  AssistantReply _progressReply(AssistantContext context) {
    final done = context.completedLessons.length;
    final total = kAllLessons.length;
    final topics = context.completedTopics.length;
    final topicTotal = AssessmentTopic.values.length;
    final result = context.assessment;
    final weakQuiz = _weakQuiz(context);
    final next = _nextLesson(context);
    final actions = <AssistantAction>[
      if (result == null)
        const AssistantAction(AssistantActionType.assessment, ''),
      if (weakQuiz != null)
        AssistantAction(AssistantActionType.quiz, weakQuiz.id),
      if (next != null) AssistantAction(AssistantActionType.lesson, next.id),
    ];

    final bufferEn = StringBuffer(
      'Progress: you have completed $done of $total lessons and reviewed '
      '$topics of $topicTotal topics.',
    );
    final bufferTa = StringBuffer(
      'முன்னேற்றம்: $total பாடங்களில் $done முடித்துள்ளீர்கள்; '
      '$topicTotal தலைப்புகளில் $topics பார்த்துள்ளீர்கள்.',
    );
    if (result == null) {
      bufferEn.write(' You have not taken the legal awareness check yet.');
      bufferTa.write(
        ' நீங்கள் இன்னும் சட்ட விழிப்புணர்வுத் தேர்வை எடுக்கவில்லை.',
      );
    } else {
      final levelEn = _levelName(result.level, 'en');
      final levelTa = _levelName(result.level, 'ta');
      bufferEn.write(
        ' Latest awareness check: ${result.score}/${result.total} '
        '($levelEn).',
      );
      bufferTa.write(
        ' சமீபத்திய விழிப்புணர்வுத் தேர்வு: ${result.score}/${result.total} '
        '($levelTa).',
      );
    }
    if (weakQuiz != null) {
      bufferEn.write(' A practice quiz to revisit: ${weakQuiz.title.en}.');
      bufferTa.write(
        ' மீண்டும் பார்க்க வேண்டிய பயிற்சி வினாடி வினா: ${weakQuiz.title.ta}.',
      );
    }
    return AssistantReply(
      intent: AssistantIntent.progress,
      message: LocalizedText(bufferEn.toString(), bufferTa.toString()),
      actions: actions.take(3).toList(growable: false),
    );
  }

  AssistantReply _studyPlanReply(AssistantContext context) {
    final done = context.completedLessons.length;
    final total = kAllLessons.length;
    final next = _nextLesson(context);
    final weakQuiz = _weakQuiz(context);
    final actions = <AssistantAction>[
      if (context.assessment == null)
        const AssistantAction(AssistantActionType.assessment, ''),
      if (next != null) AssistantAction(AssistantActionType.lesson, next.id),
      if (weakQuiz != null)
        AssistantAction(AssistantActionType.quiz, weakQuiz.id)
      else
        const AssistantAction(AssistantActionType.certification, ''),
    ];

    final nextEn = next == null
        ? ' All lessons are complete, so focus on quizzes and certification.'
        : ' Suggested next lesson: “${next.title.en}”.';
    final nextTa = next == null
        ? ' எல்லாப் பாடங்களும் முடிந்துவிட்டன; வினாடி வினா மற்றும் '
              'சான்றிதழில் கவனம் செலுத்துங்கள்.'
        : ' அடுத்ததாகப் படிக்க வேண்டிய பாடம்: “${next.title.ta}”.';

    return AssistantReply(
      intent: AssistantIntent.studyPlan,
      message: LocalizedText(
        'A simple study plan: 1) Take the legal awareness check if you have '
            'not yet. 2) Finish lessons in short sessions — you have '
            'completed $done of $total. 3) After each module, take its '
            'practice quiz to check your understanding. 4) When quizzes feel '
            'easy, work through the three certification levels.$nextEn',
        'எளிய படிப்புத் திட்டம்: 1) இன்னும் எடுக்கவில்லை என்றால் சட்ட '
            'விழிப்புணர்வுத் தேர்வை எடுங்கள். 2) குறுகிய அமர்வுகளில் பாடங்களை '
            'முடியுங்கள் — $total பாடங்களில் $done முடித்துள்ளீர்கள். '
            '3) ஒவ்வொரு தொகுதிக்குப் பிறகும் அதன் பயிற்சி வினாடி வினாவை '
            'எழுதி புரிதலைச் சரிபாருங்கள். 4) வினாடி வினாக்கள் எளிதாக '
            'இருந்தால் மூன்று சான்றிதழ் நிலைகளை முடியுங்கள்.$nextTa',
      ),
      actions: actions.take(3).toList(growable: false),
    );
  }

  AssistantReply _fairUseReply() {
    return const AssistantReply(
      intent: AssistantIntent.fairUse,
      message: LocalizedText(
        'Fair use (called fair dealing in some countries) is a limited '
            'exception that lets you reuse a protected work without '
            'permission for purposes such as teaching, news, criticism or '
            'parody. Courts look at four factors: the purpose of use, the '
            'nature of the work, the amount used and the effect on the '
            'market. It is not a blanket rule, and it varies by country.',
        'நியாயமான பயன்பாடு (சில நாடுகளில் fair dealing) என்பது கற்பித்தல், '
            'செய்தி, விமர்சனம் அல்லது நகைச்சுவைப் பிரதி போன்ற '
            'நோக்கங்களுக்கு அனுமதியின்றிப் பாதுகாக்கப்பட்ட படைப்பைப் '
            'பயன்படுத்த வழங்கும் வரம்புடைய விதிவிலக்கு. பயன்பாட்டின் '
            'நோக்கம், படைப்பின் தன்மை, பயன்படுத்திய அளவு, சந்தை தாக்கம் '
            'என நான்கு காரணிகளை நீதிமன்றங்கள் பார்க்கும். இது '
            'எல்லாவற்றுக்குமான பொது அனுமதி அல்ல; நாடுகளுக்கு ஏற்ப மாறும்.',
      ),
      actions: [
        AssistantAction(AssistantActionType.lesson, 'fair-use-four-factors'),
        AssistantAction(AssistantActionType.glossary, 'fair-use'),
        AssistantAction(AssistantActionType.faq, 'faq-fair-use'),
      ],
    );
  }

  AssistantReply _creativeCommonsReply() {
    return const AssistantReply(
      intent: AssistantIntent.creativeCommons,
      message: LocalizedText(
        'Creative Commons gives creators standard licences to share work '
            'while keeping copyright. BY requires credit; SA requires '
            'adaptations to use the same licence, NC limits commercial use '
            'and ND forbids adaptations. CC0 is a public domain dedication, '
            'not one of the six licences.',
        'கிரியேட்டிவ் காமன்ஸ், பதிப்புரிமையை வைத்துக்கொண்டே படைப்பைப் '
            'பகிர பொதுவான உரிமங்களை உருவாக்குநர்களுக்கு வழங்குகிறது. '
            'BY நன்றி கூறச் சொல்கிறது; SA மாற்றியமைப்புகளை அதே உரிமத்தில் '
            'பகிரக் கோருகிறது; NC வணிகப் பயன்பாட்டைக் கட்டுப்படுத்துகிறது; '
            'ND மாற்றியமைப்பைத் தடுக்கிறது. CC0 ஆறு உரிமங்களில் ஒன்றல்ல; '
            'அது பொது உரிமைக்கான அர்ப்பணிப்பு.',
      ),
      actions: [
        AssistantAction(
          AssistantActionType.lesson,
          'cc-license-building-blocks',
        ),
        AssistantAction(AssistantActionType.glossary, 'creative-commons'),
        AssistantAction(
          AssistantActionType.faq,
          'faq-what-is-creative-commons',
        ),
      ],
    );
  }

  AssistantReply _chooseLicenseReply() {
    return const AssistantReply(
      intent: AssistantIntent.chooseLicense,
      message: LocalizedText(
        'To choose a Creative Commons licence, decide whether you want to '
            'allow commercial use (NC blocks it), whether adaptations are '
            'allowed (ND blocks them; SA requires sharing alike) and whether '
            'credit is required (BY). CC BY is the most open licence with '
            'credit; CC0 has no conditions at all.',
        'கிரியேட்டிவ் காமன்ஸ் உரிமத்தைத் தேர்வு செய்ய, வணிகப் பயன்பாட்டை '
            'அனுமதிக்கிறீர்களா (NC தடுக்கும்), மாற்றியமைப்பை அனுமதிக்கிறீர்களா '
            '(ND தடுக்கும்; SA அதே உரிமத்தில் பகிரக் கோரும்), நன்றி கூற '
            'வேண்டுமா (BY) என்பதை முடிவு செய்யுங்கள். நன்றியுடன் மிகத் '
            'திறந்த உரிமம் CC BY; CC0-வில் எந்த நிபந்தனையும் இல்லை.',
      ),
      actions: [
        AssistantAction(AssistantActionType.lesson, 'cc-choosing-and-reusing'),
        AssistantAction(AssistantActionType.faq, 'faq-choose-cc-license'),
        AssistantAction(AssistantActionType.glossary, 'share-alike'),
      ],
    );
  }

  AssistantReply _attributionReply() {
    return const AssistantReply(
      intent: AssistantIntent.attribution,
      message: LocalizedText(
        'Use TASL to credit openly licensed work: Title, Author, Source and '
            'License. Link to the original and to the licence deed, and note '
            'any changes you made. Giving credit is always good practice, '
            'but it does not replace permission for all-rights-reserved '
            'works.',
        'திறந்த உரிமப் படைப்புகளுக்கு TASL மூலம் நன்றி கூறுங்கள்: தலைப்பு, '
            'ஆசிரியர், மூலம் மற்றும் உரிமம். மூலப் படைப்பிற்கும் உரிமப் '
            'பக்கத்திற்கும் இணைப்பு வழங்கி, நீங்கள் செய்த மாற்றங்களைக் '
            'குறிப்பிடுங்கள். நன்றி கூறுவது எப்போதும் நல்ல நடைமுறை; '
            'எனினும் அது அனைத்து உரிமைகளும் பாதுகாக்கப்பட்ட படைப்புகளுக்கு '
            'அனுமதிக்கு மாற்றல்ல.',
      ),
      actions: [
        AssistantAction(AssistantActionType.lesson, 'attribution-tasl-formula'),
        AssistantAction(AssistantActionType.glossary, 'attribution'),
        AssistantAction(AssistantActionType.faq, 'faq-how-to-attribute'),
      ],
    );
  }

  AssistantReply _publicDomainReply() {
    return const AssistantReply(
      intent: AssistantIntent.publicDomain,
      message: LocalizedText(
        'The public domain contains works with no copyright protection, for '
            'example because copyright expired (often the author’s lifetime '
            'plus 70 years) or because the creator dedicated the work with '
            'CC0. You can reuse public domain works freely, but check the '
            'rules in your country and respect moral rights.',
        'பதிப்புரிமைப் பாதுகாப்பு இல்லாத படைப்புகள் பொது உரிமையில் உள்ளன; '
            'எடுத்துக்காட்டாக பதிப்புரிமைக் காலம் முடிந்ததால் (பொதுவாக '
            'உருவாக்குநரின் வாழ்நாள் மற்றும் 70 ஆண்டுகள்) அல்லது CC0-வில் '
            'அர்ப்பணித்ததால். பொது உரிமைப் படைப்புகளைச் சுதந்திரமாக மீண்டும் '
            'பயன்படுத்தலாம்; எனினும் உங்கள் நாட்டு விதிகளைச் சரிபார்த்து '
            'தார்மீக உரிமைகளை மதியுங்கள்.',
      ),
      actions: [
        AssistantAction(
          AssistantActionType.lesson,
          'public-domain-finding-and-using',
        ),
        AssistantAction(AssistantActionType.glossary, 'public-domain'),
        AssistantAction(AssistantActionType.faq, 'faq-cc0-vs-public-domain'),
      ],
    );
  }

  AssistantReply _infringementReply() {
    return const AssistantReply(
      intent: AssistantIntent.infringement,
      message: LocalizedText(
        'Using a protected work without permission or a valid exception can '
            'be copyright infringement. If someone used your work, gather '
            'evidence, contact them or the platform politely, and use notice '
            'and takedown if needed. For serious disputes, consult a '
            'qualified lawyer.',
        'அனுமதியின்றி அல்லது செல்லுபடியாகும் விதிவிலக்கின்றிப் '
            'பாதுகாக்கப்பட்ட படைப்பைப் பயன்படுத்துவது பதிப்புரிமை '
            'மீறலாகலாம். ஒருவர் உங்கள் படைப்பைப் பயன்படுத்தியிருந்தால், '
            'சான்றுகளைச் சேமித்து, அவரையோ தளத்தையோ கண்ணியமாகத் '
            'தொடர்பு கொண்டு, தேவைப்பட்டால் அறிவிப்பு மற்றும் நீக்க '
            'நடைமுறையைப் பயன்படுத்துங்கள். பெரிய சர்ச்சைகளுக்குத் '
            'தகுதியான வழக்கறிஞரை அணுகுங்கள்.',
      ),
      actions: [
        AssistantAction(AssistantActionType.glossary, 'notice-and-takedown'),
        AssistantAction(
          AssistantActionType.faq,
          'faq-work-used-without-permission',
        ),
        AssistantAction(
          AssistantActionType.lesson,
          'copyright-permission-and-exceptions',
        ),
      ],
    );
  }

  AssistantReply _copyrightBasicsReply() {
    return const AssistantReply(
      intent: AssistantIntent.copyrightBasics,
      message: LocalizedText(
        'Copyright protects original creative works automatically once they '
            'are fixed, such as books, songs, photos and code. The creator '
            'usually controls copying, sharing, performing and adapting. '
            'Registration or a © notice is not required in most countries, '
            'though it can help prove ownership.',
        'புத்தகங்கள், பாடல்கள், புகைப்படங்கள், குறியீடு போன்ற மூலப் '
            'படைப்புகள் உறுதியான வடிவில் பதிவானவுடன் பதிப்புரிமை தானாகவே '
            'பாதுகாக்கிறது. நகலெடுத்தல், பகிர்தல், நிகழ்த்துதல், '
            'மாற்றியமைத்தல் ஆகியவற்றைப் பொதுவாக உருவாக்குநரே கட்டுப்படுத்தலாம். '
            'பெரும்பாலான நாடுகளில் பதிவோ © அறிவிப்போ கட்டாயமில்லை; '
            'எனினும் உரிமையை நிரூபிக்க அவை உதவலாம்.',
      ),
      actions: [
        AssistantAction(
          AssistantActionType.lesson,
          'copyright-what-it-protects',
        ),
        AssistantAction(AssistantActionType.glossary, 'copyright'),
        AssistantAction(AssistantActionType.faq, 'faq-what-is-copyright'),
      ],
    );
  }

  AssistantReply _accountPrivacyReply() {
    return const AssistantReply(
      intent: AssistantIntent.accountPrivacy,
      message: LocalizedText(
        'LICENSIA is free, works offline and is available in English and '
            'Tamil. Your account, progress and certificates stay on this '
            'device, and passwords are stored as a salted hash. The learning '
            'assistant and FAQs give educational guidance, not legal advice.',
        'LICENSIA இலவசம், ஆஃப்லைனில் இயங்குகிறது, ஆங்கிலம் மற்றும் '
            'தமிழில் கிடைக்கிறது. உங்கள் கணக்கு, முன்னேற்றம் மற்றும் '
            'சான்றிதழ்கள் இந்தச் சாதனத்திலேயே இருக்கின்றன; கடவுச்சொற்கள் '
            'உப்பு சேர்க்கப்பட்ட ஹாஷ் ஆகச் சேமிக்கப்படுகின்றன. கற்றல் '
            'உதவியாளரும் அடிக்கடி கேட்கப்படும் கேள்விகளும் கல்வி '
            'வழிகாட்டல் மட்டுமே தருகின்றன; சட்ட ஆலோசனை அல்ல.',
      ),
      actions: [
        AssistantAction(AssistantActionType.faq, 'faq-offline-tamil-account'),
        AssistantAction(
          AssistantActionType.faq,
          'faq-learning-path-certificates',
        ),
        AssistantAction(AssistantActionType.faq, 'faq-is-it-legal-advice'),
      ],
    );
  }

  AssistantReply _fallbackReply() {
    return const AssistantReply(
      intent: AssistantIntent.fallback,
      message: LocalizedText(
        'I can help with copyright basics, fair use, Creative Commons, '
            'attribution, public domain, choosing a licence, study planning '
            'and your learning progress. Try a suggested question or '
            'rephrase your question with a topic keyword.',
        'பதிப்புரிமை அடிப்படைகள், நியாயமான பயன்பாடு, கிரியேட்டிவ் காமன்ஸ், '
            'நன்றி கூறுதல், பொது உரிமை, உரிமம் தேர்வு, படிப்புத் திட்டம் '
            'மற்றும் உங்கள் கற்றல் முன்னேற்றம் ஆகியவற்றில் என்னால் '
            'உதவமுடியும். பரிந்துரைக்கப்பட்ட கேள்வியை முயற்சிக்கவும் அல்லது '
            'ஒரு தலைப்புச் சொல்லுடன் கேள்வியை மாற்றிச் சொல்லுங்கள்.',
      ),
    );
  }

  Lesson? _nextLesson(AssistantContext context) {
    final result = context.assessment;
    if (result != null) {
      for (final topic in result.nextTopics(context.completedTopics)) {
        final module = moduleForTopic(topic);
        for (final lesson in module.lessons) {
          if (!context.completedLessons.contains(lesson.id)) return lesson;
        }
      }
    }
    for (final module in kLearningModules) {
      for (final lesson in module.lessons) {
        if (!context.completedLessons.contains(lesson.id)) return lesson;
      }
    }
    return null;
  }

  Quiz? _weakQuiz(AssistantContext context) {
    for (final attempt in context.weakTopics) {
      for (final quiz in kQuizzes) {
        if (quiz.moduleId == attempt.moduleId) return quiz;
      }
    }
    return null;
  }

  String _levelName(AssessmentLevel level, String language) {
    switch (level) {
      case AssessmentLevel.beginner:
        return language == 'ta' ? 'தொடக்கநிலை' : 'beginner';
      case AssessmentLevel.intermediate:
        return language == 'ta' ? 'இடைநிலை' : 'intermediate';
      case AssessmentLevel.advanced:
        return language == 'ta' ? 'மேம்பட்ட நிலை' : 'advanced';
    }
  }
}
