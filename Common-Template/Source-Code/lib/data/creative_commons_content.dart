import '../models/creative_commons.dart';
import '../models/learning.dart';

/// The four building blocks used to construct the six Creative Commons
/// licences.
const List<CcCondition> kCcConditions = [
  CcCondition(
    code: 'BY',
    name: LocalizedText('Attribution', 'நன்றி'),
    description: LocalizedText(
      'Give appropriate credit, link to the licence and note any changes.',
      'முறையாக நன்றி கூறி, உரிமத்திற்கு இணைப்பு வழங்கி, செய்த மாற்றங்களைக் '
          'குறிப்பிடுங்கள்.',
    ),
  ),
  CcCondition(
    code: 'NC',
    name: LocalizedText('NonCommercial', 'வணிகமற்றது'),
    description: LocalizedText(
      'Use the work only for non-commercial purposes.',
      'படைப்பை வணிகமற்ற நோக்கங்களுக்கு மட்டுமே பயன்படுத்துங்கள்.',
    ),
  ),
  CcCondition(
    code: 'ND',
    name: LocalizedText('NoDerivatives', 'மாற்றியமைக்கக்கூடாது'),
    description: LocalizedText(
      'Share unchanged copies only; do not share adaptations.',
      'மாற்றமில்லாத நகல்களை மட்டும் பகிருங்கள்; மாற்றியமைப்புகளைப் பகிர '
          'வேண்டாம்.',
    ),
  ),
  CcCondition(
    code: 'SA',
    name: LocalizedText('ShareAlike', 'அதே உரிமத்தில் பகிர்'),
    description: LocalizedText(
      'Release adaptations under the same or a compatible licence.',
      'மாற்றியமைப்புகளை அதே அல்லது பொருந்தக்கூடிய உரிமத்தில் வெளியிடுங்கள்.',
    ),
  ),
];

/// All six main Creative Commons licences, ordered from most open to most
/// restrictive.
const List<CcLicense> kCcLicenses = [
  CcLicense(
    id: 'cc-by',
    code: 'CC BY',
    fullName: LocalizedText(
      'Creative Commons Attribution',
      'கிரியேட்டிவ் காமன்ஸ் நன்றி (Attribution)',
    ),
    summary: LocalizedText(
      'The most open of the six: anyone may copy, share, adapt and use the '
          'work commercially, as long as they credit the creator.',
      'ஆறில் மிகவும் திறந்த உரிமம்: உருவாக்குநருக்கு நன்றி கூறும் வரை, '
          'யாரும் படைப்பை நகலெடுக்கலாம், பகிரலாம், மாற்றியமைக்கலாம், '
          'வணிக ரீதியாகவும் பயன்படுத்தலாம்.',
    ),
    bestFor: LocalizedText(
      'Photos, articles or teaching materials you want as many people as '
          'possible to reuse and remix.',
      'முடிந்தவரை பலர் மீண்டும் பயன்படுத்தவும் மறுகலவை செய்யவும் விரும்பும் '
          'புகைப்படங்கள், கட்டுரைகள் அல்லது கற்பித்தல் பொருட்கள்.',
    ),
    example: LocalizedText(
      'A teacher downloads a CC BY diagram, translates its labels into Tamil '
          'and adds it to a free lesson. She credits the original creator and '
          'links to the CC BY licence.',
      'ஒரு ஆசிரியர் CC BY வரைபடத்தைப் பதிவிறக்கி, அதன் குறிச்சொற்களை '
          'தமிழில் மொழிபெயர்த்து, இலவச பாடத்தில் சேர்க்கிறார். அசல் '
          'உருவாக்குநருக்கு நன்றி கூறி, CC BY உரிமத்திற்கு இணைப்பு '
          'வழங்குகிறார்.',
    ),
    remember: LocalizedText(
      'Credit is the only condition. Users must not imply that the creator '
          'endorses their project.',
      'நன்றி கூறுதல் மட்டுமே நிபந்தனை. உருவாக்குநர் தம் திட்டத்தை '
          'ஆதரிக்கிறார் என்ற தோற்றத்தைப் பயனர்கள் உருவாக்கக் கூடாது.',
    ),
    allowsCommercial: true,
    allowsAdaptations: true,
    requiresShareAlike: false,
  ),
  CcLicense(
    id: 'cc-by-sa',
    code: 'CC BY-SA',
    fullName: LocalizedText(
      'Creative Commons Attribution-ShareAlike',
      'கிரியேட்டிவ் காமன்ஸ் நன்றி–அதே உரிமத்தில் பகிர்',
    ),
    summary: LocalizedText(
      'Anyone may copy, share, adapt and use the work commercially, as long as '
          'they credit the creator and release adaptations under the same or a '
          'compatible licence.',
      'உருவாக்குநருக்கு நன்றி கூறி, மாற்றியமைப்புகளை அதே அல்லது '
          'பொருந்தக்கூடிய உரிமத்தில் வெளியிட்டால், யாரும் படைப்பை '
          'நகலெடுக்கலாம், பகிரலாம், மாற்றியமைக்கலாம், வணிக ரீதியாகவும் '
          'பயன்படுத்தலாம்.',
    ),
    bestFor: LocalizedText(
      'Encyclopaedias, open textbooks and projects that should stay open when '
          'others build on them.',
      'மற்றவர்கள் மேலும் விரிவாக்கும்போது திறந்ததாகவே இருக்க வேண்டிய '
          'கலைக்களஞ்சியங்கள், திறந்த பாடநூல்கள் மற்றும் திட்டங்கள்.',
    ),
    example: LocalizedText(
      'A community group translates a CC BY-SA handbook into Tamil and adds '
          'local contacts. The new version is published under CC BY-SA, '
          'credits the original authors and links to the licence.',
      'ஒரு சமூகக் குழு CC BY-SA கையேட்டை தமிழில் மொழிபெயர்த்து உள்ளூர் '
          'தொடர்புகளைச் சேர்க்கிறது. புதிய பதிப்பு CC BY-SA-வின் கீழ் '
          'வெளியிடப்பட்டு, அசல் ஆசிரியர்களுக்கு நன்றி கூறி, உரிமத்திற்கு '
          'இணைப்பு வழங்குகிறது.',
    ),
    remember: LocalizedText(
      'If you adapt the work, ShareAlike applies to your adaptation. You '
          'cannot lock the new version behind stricter terms.',
      'படைப்பை மாற்றியமைத்தால், உங்கள் மாற்றியமைப்புக்கு ShareAlike '
          'பொருந்தும். புதிய பதிப்பைக் கடுமையான நிபந்தனைகளுக்குள் '
          'பூட்ட முடியாது.',
    ),
    allowsCommercial: true,
    allowsAdaptations: true,
    requiresShareAlike: true,
  ),
  CcLicense(
    id: 'cc-by-nd',
    code: 'CC BY-ND',
    fullName: LocalizedText(
      'Creative Commons Attribution-NoDerivatives',
      'கிரியேட்டிவ் காமன்ஸ் நன்றி–மாற்றியமைக்கக்கூடாது',
    ),
    summary: LocalizedText(
      'Anyone may copy, share and use the work commercially, including in a '
          'collection, as long as they credit the creator and the work is '
          'shared unchanged.',
      'உருவாக்குநருக்கு நன்றி கூறி, படைப்பை மாற்றமில்லாமல் பகிர்ந்தால், '
          'தொகுப்பில் சேர்ப்பது உட்பட, யாரும் அதை நகலெடுக்கலாம், '
          'பகிரலாம், வணிக ரீதியாகவும் பயன்படுத்தலாம்.',
    ),
    bestFor: LocalizedText(
      'Official logos, complete articles or recordings where the creator wants '
          'the work shared exactly as it is.',
      'உருவாக்குநர் தம் படைப்பை அப்படியே பகிர விரும்பும் அதிகாரப்பூர்வ '
          'சின்னங்கள், முழுக் கட்டுரைகள் அல்லது ஒலிப்பதிவுகள்.',
    ),
    example: LocalizedText(
      'A choir shares a recording of its performance under CC BY-ND. A radio '
          'station may play the whole recording with credit, but cannot remix '
          'it or add new music over it.',
      'ஒரு பாடகர் குழு தம் நிகழ்ச்சியின் ஒலிப்பதிவை CC BY-ND-வின் கீழ் '
          'பகிர்கிறது. வானொலி நிலையம் நன்றி கூறி முழு ஒலிப்பதிவையும் '
          'ஒலிபரப்பலாம்; ஆனால் அதை மறுகலவை செய்யவோ புதிய இசையைச் '
          'சேர்க்கவோ முடியாது.',
    ),
    remember: LocalizedText(
      'You may share unchanged copies, but not adaptations. Changing the work '
          'and sharing the result is not allowed under this licence.',
      'மாற்றமில்லாத நகல்களைப் பகிரலாம்; ஆனால் மாற்றியமைப்புகளை அல்ல. '
          'படைப்பை மாற்றி அதன் முடிவைப் பகிர்வது இந்த உரிமத்தின் கீழ் '
          'அனுமதிக்கப்படாது.',
    ),
    allowsCommercial: true,
    allowsAdaptations: false,
    requiresShareAlike: false,
  ),
  CcLicense(
    id: 'cc-by-nc',
    code: 'CC BY-NC',
    fullName: LocalizedText(
      'Creative Commons Attribution-NonCommercial',
      'கிரியேட்டிவ் காமன்ஸ் நன்றி–வணிகமற்றது',
    ),
    summary: LocalizedText(
      'Anyone may copy, share and adapt the work for non-commercial purposes, '
          'as long as they credit the creator.',
      'உருவாக்குநருக்கு நன்றி கூறும் வரை, யாரும் படைப்பை வணிகமற்ற '
          'நோக்கங்களுக்காக நகலெடுக்கலாம், பகிரலாம், மாற்றியமைக்கலாம்.',
    ),
    bestFor: LocalizedText(
      'Classroom resources, charity campaigns or personal projects you do not '
          'want others to sell.',
      'மற்றவர்கள் விற்காமல் இருக்க வேண்டிய வகுப்பறை வளங்கள், தொண்டு '
          'இயக்கப் பிரச்சாரங்கள் அல்லது தனிப்பட்ட திட்டங்கள்.',
    ),
    example: LocalizedText(
      'A student art club shares a poster under CC BY-NC. Another school may '
          'print and adapt it for a free event with credit, but a shop cannot '
          'put it on T-shirts it sells.',
      'ஒரு மாணவர் கலைக் கழகம் சுவரொட்டியை CC BY-NC-வின் கீழ் பகிர்கிறது. '
          'மற்றொரு பள்ளி நன்றி கூறி இலவச நிகழ்வுக்காக அதை அச்சிட்டு '
          'மாற்றியமைக்கலாம்; ஆனால் ஒரு கடை அதை விற்கும் டி-ஷர்ட்டுகளில் '
          'பயன்படுத்த முடியாது.',
    ),
    remember: LocalizedText(
      'NC means the use must not be primarily intended for commercial '
          'advantage or monetary payment. A free download inside a paid course '
          'may still be commercial.',
      'NC என்பதன் பொருள், பயன்பாடு முதன்மையாக வணிக நன்மைக்கோ பணக் '
          'கொடுப்பனவுக்கோ நோக்கமாக இருக்கக் கூடாது. கட்டண பாடத்திட்டத்தில் '
          'உள்ள இலவச பதிவிறக்கம் கூட வணிகமாகக் கருதப்படலாம்.',
    ),
    allowsCommercial: false,
    allowsAdaptations: true,
    requiresShareAlike: false,
  ),
  CcLicense(
    id: 'cc-by-nc-sa',
    code: 'CC BY-NC-SA',
    fullName: LocalizedText(
      'Creative Commons Attribution-NonCommercial-ShareAlike',
      'கிரியேட்டிவ் காமன்ஸ் நன்றி–வணிகமற்றது–அதே உரிமத்தில் பகிர்',
    ),
    summary: LocalizedText(
      'Anyone may copy, share and adapt the work for non-commercial purposes, '
          'as long as they credit the creator and release adaptations under '
          'the same licence.',
      'உருவாக்குநருக்கு நன்றி கூறி, மாற்றியமைப்புகளை அதே உரிமத்தில் '
          'வெளியிட்டால், யாரும் படைப்பை வணிகமற்ற நோக்கங்களுக்காக '
          'நகலெடுக்கலாம், பகிரலாம், மாற்றியமைக்கலாம்.',
    ),
    bestFor: LocalizedText(
      'Free worksheets, community training material or research tools that '
          'should stay non-commercial and open.',
      'வணிகமற்றதாகவும் திறந்ததாகவும் இருக்க வேண்டிய இலவச பணித்தாள்கள், '
          'சமூகப் பயிற்சிப் பொருட்கள் அல்லது ஆராய்ச்சிக் கருவிகள்.',
    ),
    example: LocalizedText(
      'A non-profit publishes a CC BY-NC-SA first-aid guide. A volunteer group '
          'adapts it for a free community workshop and shares the adapted '
          'guide under CC BY-NC-SA with credit.',
      'ஒரு லாப நோக்கமற்ற அமைப்பு முதலுதவி வழிகாட்டியை CC BY-NC-SA-வின் '
          'கீழ் வெளியிடுகிறது. ஒரு தன்னார்வக் குழு அதை இலவச சமூக '
          'பயிலரங்கிற்காக மாற்றியமைத்து, நன்றி கூறி அதே CC BY-NC-SA '
          'உரிமத்தில் பகிர்கிறது.',
    ),
    remember: LocalizedText(
      'Both conditions travel together: adaptations must stay non-commercial '
          'and use the same licence.',
      'இரண்டு நிபந்தனைகளும் சேர்ந்தே செல்கின்றன: மாற்றியமைப்புகள் '
          'வணிகமற்றதாகவும் அதே உரிமத்திலும் இருக்க வேண்டும்.',
    ),
    allowsCommercial: false,
    allowsAdaptations: true,
    requiresShareAlike: true,
  ),
  CcLicense(
    id: 'cc-by-nc-nd',
    code: 'CC BY-NC-ND',
    fullName: LocalizedText(
      'Creative Commons Attribution-NonCommercial-NoDerivatives',
      'கிரியேட்டிவ் காமன்ஸ் நன்றி–வணிகமற்றது–மாற்றியமைக்கக்கூடாது',
    ),
    summary: LocalizedText(
      'The most restrictive of the six: anyone may copy and share the work '
          'unchanged for non-commercial purposes, as long as they credit the '
          'creator.',
      'ஆறில் மிகவும் கட்டுப்பாடான உரிமம்: உருவாக்குநருக்கு நன்றி கூறும் '
          'வரை, யாரும் படைப்பை மாற்றமில்லாமல், வணிகமற்ற நோக்கங்களுக்காக '
          'நகலெடுக்கலாம், பகிரலாம்.',
    ),
    bestFor: LocalizedText(
      'Sensitive or finished creative work, such as a poem or song, that may '
          'be shared freely for personal use but not changed or sold.',
      'தனிப்பட்ட பயன்பாட்டுக்காகச் சுதந்திரமாகப் பகிரலாம்; ஆனால் '
          'மாற்றியமைக்கவோ விற்கவோ கூடாத உணர்வுபூர்வமான அல்லது நிறைவடைந்த '
          'படைப்புகள், கவிதை அல்லது பாடல் போல.',
    ),
    example: LocalizedText(
      'A poet shares a poem under CC BY-NC-ND. A free community newsletter '
          'may republish the poem unchanged with credit, but a publisher '
          'cannot rework it into a song or sell it.',
      'ஒரு கவிஞர் கவிதையை CC BY-NC-ND-வின் கீழ் பகிர்கிறார். இலவச சமூக '
          'செய்திமடல் நன்றி கூறி அந்தக் கவிதையை மாற்றமில்லாமல் '
          'மறுபிரசுரிக்கலாம்; ஆனால் வெளியீட்டாளர் அதைப் பாடலாக '
          'மாற்றவோ விற்கவோ முடியாது.',
    ),
    remember: LocalizedText(
      'No commercial use and no sharing of adaptations. Unchanged copies for '
          'non-commercial purposes are allowed with credit.',
      'வணிகப் பயன்பாடு கூடாது; மாற்றியமைப்புகளைப் பகிர்வதும் கூடாது. '
          'வணிகமற்ற நோக்கங்களுக்காக நன்றி கூறி மாற்றமில்லாத நகல்களை '
          'வைத்திருக்கலாம்.',
    ),
    allowsCommercial: false,
    allowsAdaptations: false,
    requiresShareAlike: false,
  ),
];
