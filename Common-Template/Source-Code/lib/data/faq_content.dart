import '../models/faq.dart';
import '../models/learning.dart';

/// Common questions about copyright, Creative Commons, sharing work and using
/// LICENSIA. Answers are general education, not legal advice.
const List<FaqItem> kFaqItems = [
  // Copyright basics
  FaqItem(
    id: 'faq-what-is-copyright',
    category: FaqCategory.basics,
    question: LocalizedText('What is copyright?', 'பதிப்புரிமை என்றால் என்ன?'),
    answer: LocalizedText(
      'Copyright is a legal right that protects original creative works such '
          'as books, songs, photos, software and videos. It usually gives the '
          'creator exclusive rights to copy, share, perform and adapt the '
          'work, and it applies automatically once the work is fixed in a '
          'tangible form.',
      'புத்தகங்கள், பாடல்கள், புகைப்படங்கள், மென்பொருள் மற்றும் காணொளிகள் '
          'போன்ற மூலப் படைப்புகளைப் பாதுகாக்கும் சட்ட உரிமையே பதிப்புரிமை. '
          'பொதுவாகப் படைப்பை நகலெடுக்கும், பகிரும், நிகழ்த்தும், '
          'மாற்றியமைக்கும் தனிச்சிறப்பு உரிமைகளை இது உருவாக்குநருக்கு '
          'வழங்குகிறது; படைப்பு உறுதியான வடிவில் பதிவானவுடன் இது '
          'தானாகவே பொருந்தும்.',
    ),
    resources: [
      FaqResource(FaqResourceType.lesson, 'copyright-what-it-protects'),
      FaqResource(FaqResourceType.legalTerm, 'copyright'),
    ],
  ),
  FaqItem(
    id: 'faq-registration-notice',
    category: FaqCategory.basics,
    question: LocalizedText(
      'Do I need to register my work or add a © notice?',
      'என் படைப்பைப் பதிவு செய்ய வேண்டுமா அல்லது © அறிவிப்பு சேர்க்க வேண்டுமா?',
    ),
    answer: LocalizedText(
      'In most countries that follow the Berne Convention, copyright '
          'protection is automatic and does not require registration or a '
          'copyright notice. A © notice and registration can still be useful '
          'evidence of ownership and may unlock extra legal remedies, but '
          'rules differ from country to country.',
      'பெர்ன் ஒப்பந்தத்தைப் பின்பற்றும் பெரும்பாலான நாடுகளில் பதிப்புரிமைப் '
          'பாதுகாப்பு தானாகவே கிடைக்கும்; பதிவோ © அறிவிப்போ கட்டாயமில்லை. '
          'எனினும் உரிமையை நிரூபிக்க © அறிவிப்பும் பதிவும் சான்றாக உதவலாம்; '
          'சில நாடுகளில் கூடுதல் சட்டத் தீர்வுகளையும் பெறலாம். விதிகள் '
          'ஒவ்வொரு நாட்டிலும் வேறுபடும்.',
    ),
    resources: [
      FaqResource(FaqResourceType.legalTerm, 'copyright-registration'),
      FaqResource(FaqResourceType.legalTerm, 'copyright-notice'),
      FaqResource(FaqResourceType.legalTerm, 'berne-convention'),
    ],
  ),
  FaqItem(
    id: 'faq-infringement-vs-plagiarism',
    category: FaqCategory.basics,
    question: LocalizedText(
      'Is copyright infringement the same as plagiarism?',
      'பதிப்புரிமை மீறலும் கல்விச் சுருட்டும் ஒன்றா?',
    ),
    answer: LocalizedText(
      'No. Plagiarism is an ethical and academic issue: presenting someone '
          'else’s work or ideas as your own. Copyright infringement is a '
          'legal issue: using a protected work without permission or an '
          'exception such as fair use. Giving credit does not automatically '
          'make an unauthorised use lawful.',
      'இல்லை. கல்விச் சுருட்டு (plagiarism) என்பது ஒழுக்கம் மற்றும் கல்வி '
          'சார்ந்த பிரச்சினை: பிறரின் படைப்பையோ கருத்தையோ தமது என்று '
          'காட்டுவது. பதிப்புரிமை மீறல் என்பது சட்டப் பிரச்சினை: அனுமதியின்றி '
          'அல்லது நியாயமான பயன்பாடு போன்ற விதிவிலக்கின்றிப் பாதுகாக்கப்பட்ட '
          'படைப்பைப் பயன்படுத்துவது. நன்றி கூறினால் மட்டும் அனுமதியற்ற '
          'பயன்பாடு சட்டப்படி சரியாகிவிடாது.',
    ),
    resources: [
      FaqResource(FaqResourceType.legalTerm, 'infringement'),
      FaqResource(FaqResourceType.lesson, 'attribution-in-practice'),
    ],
  ),

  // Licensing
  FaqItem(
    id: 'faq-what-is-creative-commons',
    category: FaqCategory.licensing,
    question: LocalizedText(
      'What is Creative Commons?',
      'கிரியேட்டிவ் காமன்ஸ் என்றால் என்ன?',
    ),
    answer: LocalizedText(
      'Creative Commons is a non-profit organisation that provides free, '
          'standard licence tools. With a Creative Commons licence, a creator '
          'keeps copyright but gives everyone permission to use the work '
          'under clear conditions such as giving credit (BY), sharing '
          'adaptations alike (SA), limiting commercial use (NC) or banning '
          'adaptations (ND). CC0 goes further and dedicates a work to the '
          'public domain as far as the law allows.',
      'கிரியேட்டிவ் காமன்ஸ் என்பது இலவச, பொதுவான உரிமக் கருவிகளை வழங்கும் '
          'லாபநோக்கமற்ற அமைப்பு. கிரியேட்டிவ் காமன்ஸ் உரிமத்தின் கீழ் '
          'உருவாக்குநர் பதிப்புரிமையை வைத்துக்கொண்டே, நன்றி கூறுதல் (BY), '
          'மாற்றியமைப்புகளை அதே உரிமத்தில் பகிர்வது (SA), வணிகப் '
          'பயன்பாட்டைக் கட்டுப்படுத்துவது (NC) அல்லது மாற்றியமைப்பைத் '
          'தடுப்பது (ND) போன்ற தெளிவான நிபந்தனைகளுடன் படைப்பைப் '
          'பயன்படுத்த அனைவருக்கும் அனுமதி அளிக்கிறார். CC0 சட்டம் '
          'அனுமதிக்கும் அளவுக்குப் படைப்பைப் பொது உரிமைக்கு அர்ப்பணிக்கிறது.',
    ),
    resources: [
      FaqResource(FaqResourceType.legalTerm, 'creative-commons'),
      FaqResource(FaqResourceType.lesson, 'cc-license-building-blocks'),
    ],
  ),
  FaqItem(
    id: 'faq-cc0-vs-public-domain',
    category: FaqCategory.licensing,
    question: LocalizedText(
      'What is the difference between CC0 and the public domain?',
      'CC0-வுக்கும் பொது உரிமைக்கும் உள்ள வேறுபாடு என்ன?',
    ),
    answer: LocalizedText(
      'The public domain means a work is no longer protected by copyright, '
          'for example because the copyright expired or the work never '
          'qualified for protection. CC0 is a public domain dedication: the '
          'creator gives up copyright and related rights as far as the law '
          'allows. Both can be reused without asking permission, though '
          'credit is still good practice.',
      'பதிப்புரிமைக் காலம் முடிந்ததாலோ அல்லது படைப்பு பாதுகாப்புக்கு '
          'தகுதிபெறாததாலோ ஒரு படைப்பு பதிப்புரிமையின் கட்டுப்பாட்டில் '
          'இல்லாவிட்டால் அது பொது உரிமையில் உள்ளது. CC0 என்பது பொது '
          'உரிமைக்கான அர்ப்பணிப்பு: சட்டம் அனுமதிக்கும் அளவுக்கு '
          'உருவாக்குநர் பதிப்புரிமையையும் தொடர்புடைய உரிமைகளையும் '
          'துறக்கிறார். இரண்டையும் அனுமதி கேட்காமல் பயன்படுத்தலாம்; '
          'எனினும் நன்றி கூறுவது நல்ல நடைமுறை.',
    ),
    resources: [
      FaqResource(FaqResourceType.legalTerm, 'cc0'),
      FaqResource(FaqResourceType.legalTerm, 'public-domain'),
      FaqResource(FaqResourceType.lesson, 'public-domain-finding-and-using'),
    ],
  ),
  FaqItem(
    id: 'faq-choose-cc-license',
    category: FaqCategory.licensing,
    question: LocalizedText(
      'Which Creative Commons licence should I choose?',
      'நான் எந்தக் கிரியேட்டிவ் காமன்ஸ் உரிமத்தைத் தேர்ந்தெடுக்க வேண்டும்?',
    ),
    answer: LocalizedText(
      'Decide three things: whether commercial use is allowed, whether '
          'adaptations are allowed, and whether adaptations must use the same '
          'licence. CC BY is the most open licence with credit; add NC to '
          'limit commercial use, ND to forbid adaptations, or SA to require '
          'share-alike terms. Choose CC0 only if you want no conditions at '
          'all.',
      'மூன்று விஷயங்களை முடிவு செய்யுங்கள்: வணிகப் பயன்பாடு அனுமதிக்கப்படுகிறதா, '
          'மாற்றியமைப்பு அனுமதிக்கப்படுகிறதா, மாற்றியமைப்புகள் அதே உரிமத்தில் '
          'இருக்க வேண்டுமா. நன்றி கூறுதலுடன் மிகத் திறந்த உரிமம் CC BY; '
          'வணிகப் பயன்பாட்டைக் கட்டுப்படுத்த NC, மாற்றியமைப்பைத் தடுக்க ND, '
          'அதே உரிமத்தில் பகிரக் கோர SA சேர்க்கவும். எந்த நிபந்தனையும் '
          'வேண்டாம் என்றால் மட்டுமே CC0-வைத் தேர்ந்தெடுக்கவும்.',
    ),
    resources: [
      FaqResource(FaqResourceType.lesson, 'cc-choosing-and-reusing'),
      FaqResource(FaqResourceType.legalTerm, 'share-alike'),
      FaqResource(FaqResourceType.legalTerm, 'no-derivatives'),
    ],
  ),

  // Using content
  FaqItem(
    id: 'faq-how-to-attribute',
    category: FaqCategory.usingContent,
    question: LocalizedText(
      'How do I give credit for a Creative Commons work?',
      'கிரியேட்டிவ் காமன்ஸ் படைப்புக்கு எப்படி நன்றி கூறுவது?',
    ),
    answer: LocalizedText(
      'Use the TASL checklist: Title, Author, Source and License. Name the '
          'work and its creator, link to where you found it, name the licence '
          'with a link to its deed, and note if you made changes. Keep the '
          'credit clear and close to the work you reused.',
      'TASL சரிபார்ப்புப் பட்டியலைப் பயன்படுத்துங்கள்: தலைப்பு (Title), '
          'ஆசிரியர் (Author), மூலம் (Source), உரிமம் (License). படைப்பையும் '
          'உருவாக்குநரையும் குறிப்பிடுங்கள், கண்டெடுத்த இடத்திற்கு இணைப்பு '
          'வழங்குங்கள், உரிமத்தின் பெயரையும் அதன் பக்கத்திற்கான '
          'இணைப்பையும் சேர்க்குங்கள்; மாற்றங்கள் செய்திருந்தால் '
          'குறிப்பிடுங்கள். நன்றி உரை தெளிவாகவும் பயன்படுத்திய படைப்புக்கு '
          'அருகிலும் இருக்க வேண்டும்.',
    ),
    resources: [
      FaqResource(FaqResourceType.lesson, 'attribution-tasl-formula'),
      FaqResource(FaqResourceType.legalTerm, 'attribution'),
    ],
  ),
  FaqItem(
    id: 'faq-fair-use',
    category: FaqCategory.usingContent,
    question: LocalizedText(
      'What is fair use or fair dealing?',
      'நியாயமான பயன்பாடு (fair use / fair dealing) என்றால் என்ன?',
    ),
    answer: LocalizedText(
      'Fair use (or fair dealing) is a limited legal exception that allows '
          'some use of a protected work without permission, for example for '
          'teaching, news reporting, criticism, commentary or parody. Courts '
          'weigh factors such as the purpose of the use, the nature of the '
          'work, how much was used and the effect on the market. It is not a '
          'blanket permission, and the rules vary by country.',
      'நியாயமான பயன்பாடு (அல்லது fair dealing) என்பது கற்பித்தல், செய்தி '
          'அறிக்கை, விமர்சனம், வர்ணனை அல்லது நகைச்சுவைப் பிரதி போன்ற '
          'குறுகிய பயன்பாட்டுக்கு அனுமதியின்றிப் பாதுகாக்கப்பட்ட படைப்பைப் '
          'பயன்படுத்த வழங்கும் வரம்புடைய சட்ட விதிவிலக்கு. பயன்பாட்டின் '
          'நோக்கம், படைப்பின் தன்மை, பயன்படுத்திய அளவு மற்றும் சந்தை '
          'தாக்கம் போன்ற காரணிகளை நீதிமன்றங்கள் எடைபோடும். இது '
          'எல்லாவற்றுக்குமான பொது அனுமதி அல்ல; விதிகள் நாடுகளுக்கு வேறுபடும்.',
    ),
    resources: [
      FaqResource(FaqResourceType.lesson, 'fair-use-four-factors'),
      FaqResource(FaqResourceType.legalTerm, 'fair-use'),
      FaqResource(FaqResourceType.legalTerm, 'copyright-exception'),
    ],
  ),
  FaqItem(
    id: 'faq-use-music-images',
    category: FaqCategory.usingContent,
    question: LocalizedText(
      'Can I use copyrighted music or images in my project?',
      'என் திட்டத்தில் பதிப்புரிமை உள்ள இசையையோ படங்களையோ பயன்படுத்தலாமா?',
    ),
    answer: LocalizedText(
      'Only if you have permission or a licence that covers your use, the '
          'work is in the public domain or under a suitable Creative Commons '
          'licence, or a legal exception such as fair use applies. Check each '
          'element separately, including music, images and video clips. '
          'Giving credit is good practice, but it does not replace permission.',
      'உங்கள் பயன்பாட்டை உள்ளடக்கும் அனுமதியோ உரிமமோ இருந்தால், படைப்பு பொது '
          'உரிமையிலோ அல்லது பொருத்தமான கிரியேட்டிவ் காமன்ஸ் உரிமத்திலோ '
          'இருந்தால், அல்லது நியாயமான பயன்பாடு போன்ற சட்ட விதிவிலக்கு '
          'பொருந்தினால் மட்டுமே பயன்படுத்தலாம். இசை, படங்கள், காணொளித் '
          'துண்டுகள் என ஒவ்வொன்றையும் தனித்தனியாகச் சரிபார்க்கவும். நன்றி '
          'கூறுவது நல்லது; ஆனால் அது அனுமதிக்கு மாற்றல்ல.',
    ),
    resources: [
      FaqResource(
        FaqResourceType.lesson,
        'copyright-permission-and-exceptions',
      ),
      FaqResource(FaqResourceType.legalTerm, 'license'),
      FaqResource(FaqResourceType.lesson, 'fair-use-in-practice'),
    ],
  ),
  FaqItem(
    id: 'faq-check-public-domain',
    category: FaqCategory.usingContent,
    question: LocalizedText(
      'How do I check whether a work is in the public domain?',
      'ஒரு படைப்பு பொது உரிமையில் உள்ளதா என எப்படிச் சரிபார்ப்பது?',
    ),
    answer: LocalizedText(
      'Find out who created the work and when, where and how it was first '
          'published. Copyright terms vary by country, but a common rule is '
          'the creator’s lifetime plus 70 years. Works dedicated with CC0 or '
          'released by some governments are also free to use. When you are '
          'unsure, look for permission instead of guessing.',
      'படைப்பை உருவாக்கியவர் யார், எப்போது, எங்கு, எப்படி முதன்முதலில் '
          'வெளியிடப்பட்டது என்பதைக் கண்டறியுங்கள். பதிப்புரிமைக் காலம் '
          'நாடுகளுக்கு ஏற்ப மாறும்; பொதுவான விதி உருவாக்குநரின் வாழ்நாள் '
          'மற்றும் அதனுடன் 70 ஆண்டுகள். CC0-வில் அர்ப்பணிக்கப்பட்ட அல்லது '
          'சில அரசுகளால் வெளியிடப்பட்ட படைப்புகளும் இலவசமாகப் '
          'பயன்படுத்தக்கூடியவை. சந்தேகம் இருந்தால் ஊகிக்காமல் அனுமதி '
          'கேளுங்கள்.',
    ),
    resources: [
      FaqResource(FaqResourceType.lesson, 'public-domain-how-works-get-there'),
      FaqResource(FaqResourceType.legalTerm, 'copyright-term'),
    ],
  ),

  // Sharing your work
  FaqItem(
    id: 'faq-share-own-work',
    category: FaqCategory.sharingWork,
    question: LocalizedText(
      'How can I share my own work openly?',
      'என் சொந்தப் படைப்பை எப்படித் திறந்தநிலையில் பகிர்வது?',
    ),
    answer: LocalizedText(
      'You already own copyright in your original work. Choose the '
          'conditions you want, such as credit, share-alike, noncommercial '
          'use or no derivatives, then attach the matching Creative Commons '
          'licence or CC0 dedication and link to its deed. Keep copies and a '
          'record of the licence you used so you can explain it later.',
      'உங்கள் மூலப் படைப்பின் பதிப்புரிமை ஏற்கனவே உங்களுக்கே உள்ளது. '
          'நன்றி கூறுதல், அதே உரிமத்தில் பகிர்வு, வணிகமற்ற பயன்பாடு '
          'அல்லது மாற்றியமைப்பு விலக்கு போன்ற விரும்பும் நிபந்தனைகளைத் '
          'தேர்வு செய்து, அதற்கேற்ற கிரியேட்டிவ் காமன்ஸ் உரிமத்தையோ CC0 '
          'அர்ப்பணிப்பையோ இணைத்து அதன் பக்கத்திற்கு இணைப்பு வழங்குங்கள். '
          'பின்னர் விளக்குவதற்கு வசதியாக நகல்களையும் பயன்படுத்திய '
          'உரிமத்தின் பதிவையும் வைத்திருங்கள்.',
    ),
    resources: [
      FaqResource(FaqResourceType.lesson, 'sharing-your-work-open-licences'),
      FaqResource(FaqResourceType.license, 'cc-by-sa'),
    ],
  ),
  FaqItem(
    id: 'faq-revoke-cc-license',
    category: FaqCategory.sharingWork,
    question: LocalizedText(
      'Can I revoke a Creative Commons licence?',
      'கிரியேட்டிவ் காமன்ஸ் உரிமத்தைத் திரும்பப் பெறலாமா?',
    ),
    answer: LocalizedText(
      'Creative Commons licences are irrevocable once granted for copies '
          'already shared under them. You can stop distributing the work or '
          'choose a different licence for future versions, but people who '
          'received it under the earlier licence may keep using it on those '
          'terms. Moral rights, such as being named, may still apply.',
      'கிரியேட்டிவ் காமன்ஸ் உரிமங்கள் வழங்கிய பிறகு, ஏற்கனவே பகிரப்பட்ட '
          'நகல்களுக்கு அவற்றைத் திரும்பப் பெற முடியாது. படைப்பைப் '
          'பகிர்வதை நிறுத்தலாம் அல்லது வரும் பதிப்புகளுக்கு வேறு உரிமத்தைத் '
          'தேர்வு செய்யலாம்; ஆனால் முந்தைய உரிமத்தின் கீழ் பெற்றவர்கள் '
          'அதே நிபந்தனைகளில் தொடர்ந்து பயன்படுத்தலாம். பெயர் '
          'குறிப்பிடப்படும் உரிமை போன்ற தார்மீக உரிமைகள் இன்னும் '
          'பொருந்தலாம்.',
    ),
    resources: [
      FaqResource(FaqResourceType.legalTerm, 'moral-rights'),
      FaqResource(FaqResourceType.legalTerm, 'license'),
      FaqResource(FaqResourceType.legalTerm, 'derivative-work'),
    ],
  ),
  FaqItem(
    id: 'faq-work-used-without-permission',
    category: FaqCategory.sharingWork,
    question: LocalizedText(
      'What can I do if someone uses my work without permission?',
      'யாராவது என் படைப்பை அனுமதியின்றிப் பயன்படுத்தினால் என்ன செய்வது?',
    ),
    answer: LocalizedText(
      'First check whether a licence or an exception such as fair use '
          'applies. If not, save evidence of the use and the original work, '
          'contact the person or platform politely, and use a platform’s '
          'notice-and-takedown process if needed. A copyright notice or '
          'registration can help prove ownership. For serious disputes, seek '
          'advice from a qualified lawyer.',
      'முதலில் உரிமமோ நியாயமான பயன்பாடு போன்ற விதிவிலக்கோ பொருந்துகிறதா எனப் '
          'பாருங்கள். இல்லையெனில், பயன்பாட்டிற்கும் உங்கள் மூலப் '
          'படைப்பிற்கும் சான்றுகளைச் சேமித்து, அந்த நபரையோ தளத்தையோ '
          'கண்ணியமாகத் தொடர்பு கொள்ளுங்கள்; தேவைப்பட்டால் தளத்தின் '
          'அறிவிப்பு மற்றும் நீக்க நடைமுறையைப் பயன்படுத்துங்கள். '
          'பதிப்புரிமை அறிவிப்போ பதிவோ உரிமையை நிரூபிக்க உதவும். பெரிய '
          'சர்ச்சைகளுக்குத் தகுதியான வழக்கறிஞரின் ஆலோசனையை நாடுங்கள்.',
    ),
    resources: [
      FaqResource(FaqResourceType.legalTerm, 'notice-and-takedown'),
      FaqResource(FaqResourceType.legalTerm, 'infringement'),
      FaqResource(FaqResourceType.legalTerm, 'copyright-notice'),
    ],
  ),

  // Learning and account
  FaqItem(
    id: 'faq-learning-path-certificates',
    category: FaqCategory.learningAndAccount,
    question: LocalizedText(
      'How do the learning path, quizzes and certificates work?',
      'கற்றல் பாதை, வினாடி வினா மற்றும் சான்றிதழ்கள் எப்படி இயங்குகின்றன?',
    ),
    answer: LocalizedText(
      'Start with the legal awareness check to get a personalized path. '
          'Work through six modules and eleven lessons, check your '
          'understanding with practice quizzes, then try the three-level '
          'certification path. Passing a level issues a completion '
          'certificate with a unique verification code stored on this '
          'device. These certificates record your learning in LICENSIA; '
          'they are not a government or professional accreditation.',
      'தனிப்பயன் கற்றல் பாதையைப் பெற முதலில் சட்ட விழிப்புணர்வுத் தேர்வைச் '
          'செய்யுங்கள். ஆறு தொகுதிகள், பதினொரு பாடங்களைக் கற்று, பயிற்சி '
          'வினாடி வினாக்களால் புரிதலைச் சரிபார்த்து, மூன்று நிலை '
          'சான்றிதழ்ப் பாதையை முயற்சிக்கவும். ஒரு நிலையில் தேர்ச்சி '
          'பெற்றால், இந்தச் சாதனத்தில் சேமிக்கப்படும் தனித்துவமான '
          'சரிபார்ப்புக் குறியீட்டுடன் நிறைவுச் சான்றிதழ் வழங்கப்படும். '
          'இவை LICENSIA-வில் உங்கள் கற்றலைப் பதிவு செய்கின்றன; அரசு '
          'அல்லது தொழில்முறை அங்கீகாரம் அல்ல.',
    ),
  ),
  FaqItem(
    id: 'faq-offline-tamil-account',
    category: FaqCategory.learningAndAccount,
    question: LocalizedText(
      'Is LICENSIA free, offline and available in Tamil?',
      'LICENSIA இலவசமா, ஆஃப்லைனா, தமிழில் கிடைக்குமா?',
    ),
    answer: LocalizedText(
      'Yes. Lessons, guides, quizzes, search, the glossary and the learning '
          'assistant work offline from content bundled with the app, and '
          'every screen is available in English and Tamil. Your account, '
          'progress and certificates stay on this device; they are not '
          'synced to a cloud server. Passwords are stored only as a salted '
          'hash on the device.',
      'ஆம். பாடங்கள், வழிகாட்டிகள், வினாடி வினாக்கள், தேடல், அகராதி மற்றும் '
          'கற்றல் உதவியாளர் அனைத்தும் பயன்பாட்டில் இணைந்துள்ள '
          'உள்ளடக்கத்திலிருந்து ஆஃப்லைனில் இயங்குகின்றன; ஒவ்வொரு '
          'திரையும் ஆங்கிலம் மற்றும் தமிழில் உள்ளது. உங்கள் கணக்கு, '
          'முன்னேற்றம் மற்றும் சான்றிதழ்கள் இந்தச் சாதனத்திலேயே '
          'சேமிக்கப்படுகின்றன; மேக சேவையகத்துடன் ஒத்திசைக்கப்படுவதில்லை. '
          'கடவுச்சொற்கள் சாதனத்தில் உப்பு சேர்க்கப்பட்ட ஹாஷ் ஆக மட்டுமே '
          'சேமிக்கப்படுகின்றன.',
    ),
  ),
  FaqItem(
    id: 'faq-is-it-legal-advice',
    category: FaqCategory.learningAndAccount,
    question: LocalizedText(
      'Is LICENSIA a substitute for legal advice?',
      'LICENSIA சட்ட ஆலோசனைக்கு மாற்றா?',
    ),
    answer: LocalizedText(
      'No. LICENSIA and its learning assistant provide general educational '
          'guidance to build copyright and licensing awareness. Copyright '
          'law differs between countries and changes over time. For a real '
          'dispute, a commercial project or a specific permission question, '
          'consult a qualified legal professional or the rights holder.',
      'இல்லை. LICENSIA-வும் அதன் கற்றல் உதவியாளரும் பதிப்புரிமை மற்றும் '
          'உரிமமிடல் விழிப்புணர்வை வளர்க்க பொதுக் கல்வி வழிகாட்டலை மட்டுமே '
          'வழங்குகின்றன. பதிப்புரிமைச் சட்டம் நாடுகளுக்கு ஏற்ப வேறுபடும், '
          'காலத்திற்குக் காலம் மாறும். உண்மையான சர்ச்சை, வணிகத் திட்டம் '
          'அல்லது குறிப்பிட்ட அனுமதிக் கேள்விக்குத் தகுதியான சட்ட '
          'நிபுணரையோ உரிமையாளரையோ அணுகுங்கள்.',
    ),
  ),
];

FaqItem? findFaqById(String id) {
  for (final item in kFaqItems) {
    if (item.id == id) return item;
  }
  return null;
}
