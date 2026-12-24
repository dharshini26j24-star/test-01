import '../models/learning.dart';
import '../models/public_domain.dart';

/// Detailed CC0 learning sections.
const List<GuideSection> kCc0Sections = [
  GuideSection(
    id: 'what-is-cc0',
    title: LocalizedText('What CC0 is', 'CC0 என்றால் என்ன'),
    summary: LocalizedText(
      'A voluntary public domain dedication for works that are still covered '
          'by copyright.',
      'பதிப்புரிமை இன்னும் உள்ள படைப்புகளைத் தானாக முழுமையாகத் துறக்கும் '
          'விருப்ப அர்ப்பணிப்பு.',
    ),
    paragraphs: [
      LocalizedText(
        'CC0 is a legal tool from Creative Commons that lets a creator give up '
            'as many of their copyright and related rights as the law allows. '
            'Unlike the six CC licences, it is not a licence: the creator is '
            'not granting permission while keeping rights, but stepping aside '
            'so others can use the work as if it were in the public domain.',
        'CC0 என்பது கிரியேட்டிவ் காமன்ஸின் ஒரு சட்டக் கருவி; உருவாக்குநர் '
            'சட்டம் அனுமதிக்கும் அளவுக்குத் தம் பதிப்புரிமை மற்றும் தொடர்புடைய '
            'உரிமைகளைத் துறக்க இது உதவுகிறது. ஆறு CC உரிமங்களைப் போல அல்லாமல் '
            'இது உரிமம் அல்ல: உருவாக்குநர் உரிமைகளை வைத்துக்கொண்டு அனுமதி '
            'வழங்குவதில்லை; மாறாக, படைப்பு பொது உரிமையில் இருப்பது போலவே '
            'மற்றவர்கள் பயன்படுத்த வழிவிடுகிறார்.',
      ),
      LocalizedText(
        'CC0 works in two layers. First, the creator waives copyright and '
            'related rights to the fullest extent allowed. If local law does '
            'not allow a complete waiver, a fallback licence gives everyone a '
            'free, unconditional permission to use the work. This is why CC0 '
            'is designed to work across different legal systems.',
        'CC0 இரண்டு அடுக்குகளாகச் செயல்படுகிறது. முதலில், உருவாக்குநர் சட்டம் '
            'அனுமதிக்கும் முழு அளவுக்குப் பதிப்புரிமையையும் தொடர்புடைய '
            'உரிமைகளையும் துறக்கிறார். உள்ளூர் சட்டம் முழுமையான துறப்பை '
            'அனுமதிக்காவிட்டால், மாற்று உரிமம் ஒன்று அனைவருக்கும் நிபந்தனையற்ற '
            'இலவச அனுமதியை வழங்குகிறது. இதனால்தான் CC0 வெவ்வேறு சட்ட '
            'முறைகளிலும் செயல்படும் வகையில் வடிவமைக்கப்பட்டுள்ளது.',
      ),
    ],
    example: LocalizedText(
      'A photographer uploads a high-resolution photo of a city street and '
          'marks it CC0. A small shop can print it on a poster, edit the '
          'colours and sell the poster without asking permission or paying a '
          'fee.',
      'ஒரு புகைப்படக் கலைஞர் நகரத் தெருவின் உயர்தரப் படத்தைப் பதிவேற்றி '
          'அதை CC0 எனக் குறிக்கிறார். ஒரு சிறு கடை அனுமதி கேட்காமலோ கட்டணம் '
          'செலுத்தாமலோ அதைச் சுவரொட்டியாக அச்சிட்டு, நிறங்களை மாற்றி, '
          'அந்தச் சுவரொட்டியை விற்கலாம்.',
    ),
    tips: [
      LocalizedText(
        'CC0 is not one of the six Creative Commons licences.',
        'CC0 ஆறு கிரியேட்டிவ் காமன்ஸ் உரிமங்களில் ஒன்று அல்ல.',
      ),
      LocalizedText(
        'It is irrevocable: once applied, the creator cannot take it back.',
        'இது திரும்பப் பெற முடியாதது: ஒருமுறை பயன்படுத்திய பின் '
            'உருவாக்குநர் அதைத் திரும்பப் பெற முடியாது.',
      ),
      LocalizedText(
        'It covers copyright and related rights, not every other law.',
        'இது பதிப்புரிமை மற்றும் தொடர்புடைய உரிமைகளை மட்டுமே உள்ளடக்குகிறது; '
            'மற்ற எல்லாச் சட்டங்களையும் அல்ல.',
      ),
    ],
  ),
  GuideSection(
    id: 'using-cc0-works',
    title: LocalizedText('Using CC0 works', 'CC0 படைப்புகளைப் பயன்படுத்துதல்'),
    summary: LocalizedText(
      'You can copy, change, share and sell CC0 works without asking for '
          'permission.',
      'அனுமதி கேட்காமலேயே CC0 படைப்புகளை நகலெடுக்கலாம், மாற்றலாம், '
          'பகிரலாம், விற்கலாம்.',
    ),
    paragraphs: [
      LocalizedText(
        'Because the creator has waived their rights, CC0 works are the most '
            'open of all Creative Commons tools. You may copy them, publish '
            'them, adapt them, include them in commercial products and '
            'combine them with your own work. No credit is legally required '
            'and no royalty or fee is owed.',
        'உருவாக்குநர் தம் உரிமைகளைத் துறந்திருப்பதால், CC0 படைப்புகள் '
            'கிரியேட்டிவ் காமன்ஸ் கருவிகளில் மிகவும் திறந்தவை. அவற்றை '
            'நகலெடுக்கலாம், வெளியிடலாம், மாற்றியமைக்கலாம், வணிகப் '
            'பொருட்களில் சேர்க்கலாம், உங்கள் படைப்புடன் இணைக்கலாம். '
            'நன்றி கூறுதல் சட்டப்படி அவசியமில்லை; ராயல்டியோ கட்டணமோ '
            'செலுத்த வேண்டியதில்லை.',
      ),
      LocalizedText(
        'Good practice still matters. Crediting the source is courteous and '
            'helps others find the original, especially if you adapt the '
            'work. Do not suggest that the original creator endorses your '
            'project when they have not, and do not claim you created a work '
            'that you copied unchanged.',
        'நல்ல நடைமுறை இன்னும் முக்கியம். மூலத்திற்கு நன்றி கூறுவது '
            'நாகரிகமானது; குறிப்பாக மாற்றியமைத்தால் அது அசலைக் கண்டறிய '
            'உதவும். அசல் உருவாக்குநர் உங்கள் திட்டத்தை ஆதரிக்கிறார் என்ற '
            'தோற்றத்தை உருவாக்காதீர்கள்; மாற்றமின்றி நகலெடுத்த படைப்பைத் '
            'தாங்களே உருவாக்கியதாகக் கூறாதீர்கள்.',
      ),
    ],
    example: LocalizedText(
      'A teacher finds a CC0 diagram of the water cycle. She translates the '
          'labels into Tamil, redraws it in her own style and shares it in a '
          'free workbook. She adds “adapted from a CC0 diagram” as a helpful '
          'note, even though the licence does not require it.',
      'ஒரு ஆசிரியர் நீர்ச்சுழற்சியின் CC0 வரைபடத்தைக் கண்டுபிடிக்கிறார். '
          'அதன் குறிச்சொற்களைத் தமிழில் மொழிபெயர்த்து, தம் பாணியில் '
          'மீண்டும் வரைந்து, இலவசப் பணிப்புத்தகத்தில் பகிர்கிறார். உரிமம் '
          'கோராவிட்டாலும், “CC0 வரைபடத்திலிருந்து மாற்றியமைக்கப்பட்டது” '
          'என்று உதவிகரமான குறிப்பைச் சேர்க்கிறார்.',
    ),
    tips: [
      LocalizedText(
        'Credit is not required, but it is a good habit.',
        'நன்றி கூறுதல் கட்டாயமில்லை; ஆனால் அது நல்ல பழக்கம்.',
      ),
      LocalizedText(
        'Commercial use and adaptations are allowed.',
        'வணிகப் பயன்பாடும் மாற்றியமைப்பும் அனுமதிக்கப்படுகின்றன.',
      ),
      LocalizedText(
        'Check other rights before using a person’s image or a logo.',
        'ஒருவரின் படத்தையோ சின்னத்தையோ பயன்படுத்தும்முன் மற்ற உரிமைகளைச் '
            'சரிபாருங்கள்.',
      ),
    ],
  ),
  GuideSection(
    id: 'applying-cc0',
    title: LocalizedText(
      'Applying CC0 to your own work',
      'உங்கள் படைப்புக்கு CC0-வைப் பயன்படுத்துதல்',
    ),
    summary: LocalizedText(
      'CC0 is best for work you want anyone to reuse freely and without '
          'conditions.',
      'யாரும் எந்த நிபந்தனையும் இன்றி இலவசமாக மீண்டும் பயன்படுத்த '
          'வேண்டிய படைப்புகளுக்கே CC0 சிறந்தது.',
    ),
    paragraphs: [
      LocalizedText(
        'To apply CC0, add a clear statement to your work, such as “CC0 1.0 '
            'Universal Public Domain Dedication”, and link to the deed at '
            'creativecommons.org/publicdomain/zero/1.0. Make sure you own '
            'the rights or have permission to dedicate the work. The tool is '
            'designed for final, intentional releases, so do not use it if '
            'you might later want to restrict reuse or earn money from the '
            'work.',
        'CC0-வைப் பயன்படுத்த, “CC0 1.0 Universal Public Domain Dedication” '
            'என்ற தெளிவான அறிக்கையை உங்கள் படைப்பில் சேர்த்து, '
            'creativecommons.org/publicdomain/zero/1.0 என்ற பக்கத்திற்கு '
            'இணைப்பு வழங்குங்கள். படைப்பின் உரிமை உங்களிடம் உள்ளதா அல்லது '
            'அதை அர்ப்பணிக்க அனுமதி உள்ளதா என்பதை உறுதிப்படுத்துங்கள். '
            'பின்னர் பயன்பாட்டைக் கட்டுப்படுத்தவோ பணம் சம்பாதிக்கவோ '
            'விரும்பினால் CC0-வைப் பயன்படுத்த வேண்டாம்; ஏனெனில் இது '
            'இறுதியான, வேண்டுமென்றே செய்யும் வெளியீட்டுக்கானது.',
      ),
      LocalizedText(
        'If you want to keep some control, CC0 is not the right choice. '
            'Choose a CC licence instead: CC BY still lets others reuse and '
            'sell your work but requires credit, while NC or ND conditions '
            'can limit commercial use or adaptations. CC0 says, in effect, '
            '“this work belongs to everyone now”.',
        'சில கட்டுப்பாடுகளை வைத்திருக்க விரும்பினால் CC0 சரியான தேர்வு அல்ல. '
            'அதற்குப் பதிலாக CC உரிமத்தைத் தேர்வு செய்யுங்கள்: CC BY '
            'மற்றவர்கள் மீண்டும் பயன்படுத்தவும் விற்கவும் அனுமதிக்கும்; '
            'ஆனால் நன்றி கூற வேண்டும். NC அல்லது ND நிபந்தனைகள் வணிகப் '
            'பயன்பாட்டையோ மாற்றியமைப்பையோ கட்டுப்படுத்தலாம். CC0 என்பது '
            'நடைமுறையில் “இந்தப் படைப்பு இப்போது அனைவருக்கும் சொந்தம்” '
            'என்பதாகும்.',
      ),
    ],
    example: LocalizedText(
      'A developer builds a small Tamil keyboard layout and wants schools to '
          'use it however they like. She publishes the code with a CC0 '
          'statement so schools can copy, change and distribute it without '
          'tracking her down for permission.',
      'ஒரு உருவாக்குநர் சிறிய தமிழ் விசைப்பலகை அமைப்பை உருவாக்கி, பள்ளிகள் '
          'அதை விரும்பியவாறு பயன்படுத்த வேண்டும் என விரும்புகிறார். '
          'பள்ளிகள் அனுமதிக்காக அவரைத் தேடாமலேயே நகலெடுக்க, மாற்ற, '
          'விநியோகிக்க வசதியாக அவர் அதை CC0 அறிக்கையுடன் வெளியிடுகிறார்.',
    ),
    tips: [
      LocalizedText(
        'Add the CC0 statement and a link to the official deed.',
        'CC0 அறிக்கையையும் அதிகாரப்பூர்வப் பக்கத்திற்கான இணைப்பையும் '
            'சேருங்கள்.',
      ),
      LocalizedText(
        'Only dedicate work you created or have rights to share.',
        'நீங்கள் உருவாக்கிய அல்லது பகிர உரிமை உள்ள படைப்புகளை மட்டுமே '
            'அர்ப்பணிக்கவும்.',
      ),
      LocalizedText(
        'Use CC0 for final, unconditional sharing, not for works you may '
            'want to sell later.',
        'இறுதியான, நிபந்தனையற்ற பகிர்வுக்கே CC0-வைப் பயன்படுத்துங்கள்; '
            'பின்னர் விற்க விரும்பும் படைப்புகளுக்கு அல்ல.',
      ),
    ],
  ),
  GuideSection(
    id: 'cc0-limits',
    title: LocalizedText('Limits of CC0', 'CC0-வின் வரம்புகள்'),
    summary: LocalizedText(
      'CC0 removes copyright, but other laws and third-party rights still '
          'apply.',
      'CC0 பதிப்புரிமையை நீக்குகிறது; ஆனால் மற்ற சட்டங்களும் மூன்றாம் '
          'தரப்பு உரிமைகளும் இன்னும் பொருந்தும்.',
    ),
    paragraphs: [
      LocalizedText(
        'CC0 does not cover trademarks, patents, design rights or the '
            'publicity and privacy rights of people shown in a work. If a '
            'CC0 photo shows a recognisable person, a brand logo or a '
            'private building, you may still need permission for the way you '
            'use it. CC0 also does not grant rights the creator did not '
            'own, such as a song sample or a photo taken from someone else.',
        'CC0 வணிகச் சின்னங்கள், காப்புரிமைகள், வடிவமைப்பு உரிமைகள் அல்லது '
            'படைப்பில் உள்ளவர்களின் பொதுவான தோற்றம் மற்றும் தனியுரிமை '
            'உரிமைகளை உள்ளடக்காது. CC0 புகைப்படத்தில் அடையாளம் காணக்கூடிய '
            'ஒருவர், நிறுவனச் சின்னம் அல்லது தனிப்பட்ட கட்டிடம் இருந்தால், '
            'அதைப் பயன்படுத்தும் விதத்திற்கு அனுமதி தேவைப்படலாம். '
            'உருவாக்குநருக்குச் சொந்தமில்லாத உரிமைகளையும் — பாடலின் '
            'ஒலிப்பகுதி அல்லது மற்றவர் எடுத்த புகைப்படம் போல — CC0 '
            'வழங்காது.',
      ),
      LocalizedText(
        'The dedication is provided “as is”, with no warranty that the work '
            'is accurate, safe or free of other claims. Some countries do '
            'not allow authors to waive certain moral rights, so a creator '
            'may still be identified as the author. If you use CC0 material '
            'in a risky way, check the law where you plan to publish it.',
        'இந்த அர்ப்பணிப்பு “உள்ளபடியே” வழங்கப்படுகிறது; படைப்பு துல்லியமானது, '
            'பாதுகாப்பானது அல்லது பிற உரிமைக் கோரல்கள் அற்றது என்ற '
            'உத்தரவாதம் இல்லை. சில நாடுகளில் ஆசிரியர்கள் தம் சில ஒழுக்க '
            'உரிமைகளைத் துறக்க அனுமதிக்கப்படுவதில்லை; எனவே உருவாக்குநர் '
            'ஆசிரியராக அடையாளம் காணப்படலாம். ஆபத்தான முறையில் CC0 '
            'பொருளைப் பயன்படுத்தினால், வெளியிடும் நாட்டின் சட்டத்தைச் '
            'சரிபாருங்கள்.',
      ),
    ],
    example: LocalizedText(
      'A CC0 street photo captures a famous mural and a passer-by’s face. A '
          'tourism company may use the photo freely for copyright purposes, '
          'but should still consider the mural artist’s moral rights and the '
          'person’s privacy before using it in a large advertisement.',
      'CC0 தெரு புகைப்படத்தில் புகழ்பெற்ற சுவரோவியமும் ஒரு கடந்து '
          'செல்பவரின் முகமும் இடம்பெறுகின்றன. சுற்றுலா நிறுவனம் '
          'பதிப்புரிமை நோக்கில் அதைச் சுதந்திரமாகப் பயன்படுத்தலாம்; '
          'ஆனால் பெரிய விளம்பரத்தில் பயன்படுத்தும்முன் சுவரோவியக் '
          'கலைஞரின் ஒழுக்க உரிமைகளையும் நபரின் தனியுரிமையையும் '
          'கருத்தில் கொள்ள வேண்டும்.',
    ),
    tips: [
      LocalizedText(
        'CC0 is not a warranty that a work is free of all claims.',
        'CC0 ஒரு படைப்பு அனைத்துக் கோரல்களிலிருந்தும் விடுபட்டது என்பதற்கான '
            'உத்தரவாதம் அல்ல.',
      ),
      LocalizedText(
        'Watch for people, logos, trademarks and third-party content.',
        'மனிதர்கள், சின்னங்கள், வணிக முத்திரைகள் மற்றும் மூன்றாம் தரப்பு '
            'உள்ளடக்கத்தைக் கவனியுங்கள்.',
      ),
      LocalizedText(
        'When in doubt, seek permission or choose a safer source.',
        'சந்தேகம் இருந்தால் அனுமதி பெறுங்கள் அல்லது பாதுகாப்பான மூலத்தைத் '
            'தேர்ந்தெடுங்கள்.',
      ),
    ],
  ),
];

/// Detailed public domain learning sections.
const List<GuideSection> kPublicDomainSections = [
  GuideSection(
    id: 'public-domain-meaning',
    title: LocalizedText('What public domain means', 'பொது உரிமை என்றால் என்ன'),
    summary: LocalizedText(
      'A work in the public domain is free of copyright, so anyone may use '
          'it without permission.',
      'பொது உரிமையில் உள்ள படைப்பு பதிப்புரிமையற்றது; எனவே யாரும் அனுமதி '
          'இன்றி அதைப் பயன்படுத்தலாம்.',
    ),
    paragraphs: [
      LocalizedText(
        'The public domain is not a place or an organisation. It is the '
            'status of works that copyright does not protect: either the '
            'term has expired, the work never qualified for copyright, or '
            'the creator gave up their rights. Because no one owns the '
            'copyright, no one can demand credit, payment or permission.',
        'பொது உரிமை என்பது ஒரு இடமோ அமைப்போ அல்ல. பதிப்புரிமை பாதுகாக்காத '
            'படைப்புகளின் நிலைதான் அது: பதிப்புரிமைக் காலம் முடிந்திருக்கலாம், '
            'படைப்பு ஒருபோதும் பதிப்புரிமைக்குத் தகுதி பெறாமல் இருக்கலாம், '
            'அல்லது உருவாக்குநர் தம் உரிமைகளைத் துறந்திருக்கலாம். '
            'பதிப்புரிமையை யாரும் கொண்டிராததால், நன்றியோ பணமோ அனுமதியோ '
            'யாரும் கோர முடியாது.',
      ),
      LocalizedText(
        'Public domain does not mean “no rules at all”. A public domain '
            'novel can be reprinted, translated or filmed by anyone, but a '
            'particular new translation, audiobook recording or cover '
            'design may still be protected. The story may be free while a '
            'specific edition is not.',
        'பொது உரிமை என்பது “எந்த விதியும் இல்லை” என்று அர்த்தமல்ல. பொது '
            'உரிமையில் உள்ள நாவலை யாரும் மறுபிரசுரிக்கலாம், '
            'மொழிபெயர்க்கலாம், திரைப்படமாக்கலாம்; ஆனால் ஒரு புதிய '
            'மொழிபெயர்ப்பு, ஒலிப்புத்தகப் பதிவு அல்லது அட்டை வடிவமைப்பு '
            'இன்னும் பாதுகாக்கப்படலாம். கதை இலவசமாக இருக்கலாம்; ஆனால் '
            'குறிப்பிட்ட பதிப்பு அல்ல.',
      ),
    ],
    example: LocalizedText(
      'Shakespeare’s plays are in the public domain. Anyone can publish the '
          'text, stage the play or make a film version. But a modern '
          'translation, a director’s screenplay or a new film soundtrack has '
          'its own copyright owned by its creators.',
      'ஷேக்ஸ்பியரின் நாடகங்கள் பொது உரிமையில் உள்ளன. அவற்றின் உரையை யாரும் '
          'வெளியிடலாம், நாடகத்தை அரங்கேற்றலாம், திரைப்படமாக்கலாம். ஆனால் '
          'நவீன மொழிபெயர்ப்பு, இயக்குநரின் திரைக்கதை அல்லது புதிய '
          'திரைப்பட இசைக்கு அதன் உருவாக்குநர்களின் தனிப் பதிப்புரிமை '
          'உண்டு.',
    ),
    tips: [
      LocalizedText(
        'Public domain is a status, not a licence or a contract.',
        'பொது உரிமை ஒரு நிலை; உரிமமோ ஒப்பந்தமோ அல்ல.',
      ),
      LocalizedText(
        'A free story does not always mean a free edition.',
        'இலவசக் கதை எப்போதும் இலவசப் பதிப்பு என்று அர்த்தமல்ல.',
      ),
      LocalizedText(
        'Other rights, such as trademarks or privacy, can still apply.',
        'வணிக முத்திரை அல்லது தனியுரிமை போன்ற பிற உரிமைகள் இன்னும் '
            'பொருந்தலாம்.',
      ),
    ],
  ),
  GuideSection(
    id: 'entering-public-domain',
    title: LocalizedText(
      'How works enter the public domain',
      'படைப்புகள் பொது உரிமைக்கு வரும் வழிகள்',
    ),
    summary: LocalizedText(
      'Works usually become public domain through expiry, law or a '
          'creator’s dedication.',
      'படைப்புகள் பொதுவாகக் காலம் முடிதல், சட்டம் அல்லது உருவாக்குநரின் '
          'அர்ப்பணிப்பு மூலம் பொது உரிமைக்கு வருகின்றன.',
    ),
    paragraphs: [
      LocalizedText(
        'The most common route is expiry. In many countries copyright lasts '
            'for the creator’s lifetime plus 70 years, counted from the end '
            'of the year of death. Other countries use different terms, and '
            'older works or works made by organisations may follow special '
            'rules. Once the term ends, the work enters the public domain.',
        'மிகவும் பொதுவான வழி காலம் முடிவதுதான். பல நாடுகளில் பதிப்புரிமை '
            'உருவாக்குநரின் வாழ்நாள் மற்றும் இறந்த ஆண்டின் இறுதியிலிருந்து '
            '70 ஆண்டுகள் வரை நீடிக்கும். பிற நாடுகள் வேறுபட்ட காலங்களைப் '
            'பயன்படுத்துகின்றன; பழைய படைப்புகள் அல்லது அமைப்புகள் '
            'உருவாக்கிய படைப்புகளுக்குச் சிறப்பு விதிகள் இருக்கலாம். '
            'காலம் முடிந்ததும் படைப்பு பொது உரிமைக்கு வருகிறது.',
      ),
      LocalizedText(
        'Some works are never protected from the start. For example, in the '
            'United States, works of the federal government are generally '
            'not subject to copyright, and many laws, court decisions and '
            'official documents are free to use. Creators can also choose '
            'to place their own work in the public domain early, often with '
            'CC0 or a simple public domain statement where the law allows '
            'it.',
        'சில படைப்புகள் தொடக்கத்திலேயே பாதுகாப்பு பெறுவதில்லை. உதாரணமாக, '
            'ஐக்கிய அமெரிக்காவில் கூட்டாட்சி அரசின் படைப்புகள் பொதுவாகப் '
            'பதிப்புரிமைக்கு உட்பட்டவை அல்ல; பல சட்டங்கள், நீதிமன்ற '
            'தீர்ப்புகள் மற்றும் அதிகாரப்பூர்வ ஆவணங்களை இலவசமாகப் '
            'பயன்படுத்தலாம். உருவாக்குநர்கள் தம் படைப்பை முன்கூட்டியே பொது '
            'உரிமைக்குக் கொண்டு வரவும் தேர்வு செய்யலாம்; பொதுவாக CC0 '
            'அல்லது எளிய பொது உரிமை அறிக்கை மூலம் இது செய்யப்படுகிறது.',
      ),
    ],
    example: LocalizedText(
      'A novel published in 1920 by an author who died in 1950 may be in the '
          'public domain in a country with a lifetime-plus-70 term from the '
          'start of 2021, because 1950 plus 70 years ended on 31 December '
          '2020. The same novel may still be protected in a country with a '
          'longer term.',
      '1950-ல் இறந்த எழுத்தாளர் 1920-ல் வெளியிட்ட நாவல், “வாழ்நாள் + 70” '
          'விதி கொண்ட நாட்டில் 2021 தொடக்கத்தில் பொது உரிமைக்கு வரலாம்; '
          'ஏனெனில் 1950-டன் 70 ஆண்டுகள் சேர்ந்து 2020 டிசம்பர் 31-ல் '
          'முடிவடைகிறது. அதே நாவல் நீண்ட காலம் கொண்ட நாட்டில் இன்னும் '
          'பாதுகாக்கப்படலாம்.',
    ),
    tips: [
      LocalizedText(
        'Expiry depends on the country and the type of work.',
        'காலம் முடிவது நாட்டையும் படைப்பின் வகையையும் பொறுத்தது.',
      ),
      LocalizedText(
        'Government works are treated differently around the world.',
        'அரசுப் படைப்புகள் உலகம் முழுவதும் வேறுபட்ட முறையில் கையாளப்படுகின்றன.',
      ),
      LocalizedText(
        'Creators can dedicate their own work early with CC0.',
        'உருவாக்குநர்கள் CC0 மூலம் தம் படைப்பை முன்கூட்டியே அர்ப்பணிக்கலாம்.',
      ),
    ],
  ),
  GuideSection(
    id: 'checking-public-domain',
    title: LocalizedText(
      'Checking if a work is in the public domain',
      'ஒரு படைப்பு பொது உரிமையில் உள்ளதா எனச் சரிபார்த்தல்',
    ),
    summary: LocalizedText(
      'Do not assume a work is free just because it is old or easy to find '
          'online.',
      'படைப்பு பழமையானது அல்லது இணையத்தில் எளிதில் கிடைப்பது என்ற '
          'காரணத்தால் மட்டும் அது இலவசம் என்று எண்ணாதீர்கள்.',
    ),
    paragraphs: [
      LocalizedText(
        'To check, identify the creator, the date and place of publication '
            'and the type of work. Then apply the copyright term of the '
            'country where you plan to use it. Different countries have '
            'different rules, so a work that is free in one place may still '
            'be protected in another. If the creator is unknown, the work '
            'may have a special term, but it is not automatically free.',
        'சரிபார்க்க, உருவாக்குநர், வெளியீட்டு ஆண்டு மற்றும் இடம், '
            'படைப்பின் வகை ஆகியவற்றைக் கண்டறியுங்கள். பின்னர் நீங்கள் '
            'பயன்படுத்த விரும்பும் நாட்டின் பதிப்புரிமைக் காலத்தைப் '
            'பயன்படுத்துங்கள். நாடுகளுக்கு விதிகள் வேறுபடுவதால், ஒரு '
            'நாட்டில் இலவசமாக இருக்கும் படைப்பு மற்றொரு நாட்டில் '
            'பாதுகாக்கப்படலாம். உருவாக்குநர் தெரியாவிட்டால் சிறப்புக் '
            'காலம் இருக்கலாம்; ஆனால் அது தானாகவே இலவசமாகாது.',
      ),
      LocalizedText(
        'Be careful with editions and collections. A public domain poem '
            'republished with new notes, illustrations or a new translation '
            'can contain fresh copyright in those added parts. A scan of an '
            'old book may be free, while the website’s description or '
            'layout is not. Record where you found the work and keep a link '
            'or screenshot of the evidence.',
        'பதிப்புகள் மற்றும் தொகுப்புகளில் கவனமாக இருங்கள். பொது உரிமையில் '
            'உள்ள கவிதையைப் புதிய குறிப்புகள், விளக்கப் படங்கள் அல்லது '
            'புதிய மொழிபெயர்ப்புடன் மறுபிரசுரித்தால், அந்தச் சேர்க்கைகளுக்குப் '
            'புதிய பதிப்புரிமை இருக்கலாம். பழைய புத்தகத்தின் ஸ்கேன் '
            'இலவசமாக இருக்கலாம்; ஆனால் வலைத்தளத்தின் விளக்கம் அல்லது '
            'வடிவமைப்பு அல்ல. படைப்பை எங்கு கண்டீர்கள் என்று பதிவு செய்து, '
            'ஆதாரத்தின் இணைப்பையோ ஸ்கிரீன்ஷாட்டையோ வைத்திருங்கள்.',
      ),
    ],
    example: LocalizedText(
      'A blogger finds an old poem from 1890 on a website. The poem itself is '
          'in the public domain, but the website’s modern Tamil translation '
          'and explanatory notes are new works. The blogger uses the '
          'original English poem and writes her own translation instead of '
          'copying the website’s version.',
      'ஒரு வலைப்பதிவர் 1890-ஆம் ஆண்டின் பழைய கவிதையை ஒரு வலைத்தளத்தில் '
          'காண்கிறார். கவிதை பொது உரிமையில் உள்ளது; ஆனால் வலைத்தளத்தின் '
          'நவீன தமிழ் மொழிபெயர்ப்பும் விளக்கக் குறிப்புகளும் புதிய '
          'படைப்புகள். வலைப்பதிவர் வலைத்தளத்தின் பதிப்பை நகலெடுக்காமல் '
          'அசல் ஆங்கிலக் கவிதையைப் பயன்படுத்தி, தமக்கான மொழிபெயர்ப்பை '
          'எழுதுகிறார்.',
    ),
    tips: [
      LocalizedText(
        'Check the creator, date, place and type of work.',
        'உருவாக்குநர், ஆண்டு, இடம் மற்றும் படைப்பின் வகையைச் சரிபாருங்கள்.',
      ),
      LocalizedText(
        'Look out for new translations, notes, covers and editions.',
        'புதிய மொழிபெயர்ப்புகள், குறிப்புகள், அட்டைகள் மற்றும் பதிப்புகளைக் '
            'கவனியுங்கள்.',
      ),
      LocalizedText(
        'When unsure, treat the work as protected or get permission.',
        'உறுதியாகத் தெரியாவிட்டால் படைப்பைப் பாதுகாக்கப்பட்டதாகக் கருதுங்கள் '
            'அல்லது அனுமதி பெறுங்கள்.',
      ),
    ],
  ),
  GuideSection(
    id: 'using-public-domain',
    title: LocalizedText(
      'Using public domain works responsibly',
      'பொது உரிமைப் படைப்புகளைப் பொறுப்புடன் பயன்படுத்துதல்',
    ),
    summary: LocalizedText(
      'No permission is needed, but accuracy, courtesy and other laws still '
          'matter.',
      'அனுமதி தேவையில்லை; ஆனால் துல்லியம், நாகரிகம் மற்றும் பிற சட்டங்கள் '
          'இன்னும் முக்கியம்.',
    ),
    paragraphs: [
      LocalizedText(
        'You do not need to ask permission to copy, adapt or sell a public '
            'domain work. You may claim copyright in your own new '
            'contribution — such as a translation, illustration or '
            'annotation — but not in the original work itself. Do not use '
            'copyright notices or “all rights reserved” labels to stop '
            'others from using the underlying public domain material.',
        'பொது உரிமைப் படைப்பை நகலெடுக்கவோ மாற்றியமைக்கவோ விற்கவோ அனுமதி '
            'கேட்க வேண்டியதில்லை. உங்கள் புதிய பங்களிப்புக்கு — மொழிபெயர்ப்பு, '
            'விளக்கப்படம் அல்லது குறிப்பு போல — பதிப்புரிமையைக் கோரலாம்; '
            'ஆனால் அசல் படைப்புக்கு அல்ல. அடிப்படைப் பொது உரிமைப் பொருளை '
            'மற்றவர்கள் பயன்படுத்துவதைத் தடுக்க பதிப்புரிமை அறிவிப்புகளையோ '
            '“எல்லா உரிமைகளும் பாதுகாக்கப்பட்டவை” என்ற குறியையோ '
            'பயன்படுத்தாதீர்கள்.',
      ),
      LocalizedText(
        'Even free works deserve care. Respect trademarks, privacy and '
            'cultural sensitivities; do not present a modified classic as an '
            'authentic historical text; and credit the source as a courtesy, '
            'especially in education. If a work carries the Public Domain '
            'Mark, remember that the mark is only a label — it does not '
            'create rights, and someone might have applied it wrongly.',
        'இலவசப் படைப்புகளையும் கவனமாகக் கையாள வேண்டும். வணிக '
            'முத்திரைகள், தனியுரிமை மற்றும் பண்பாட்டு உணர்வுகளை '
            'மதிக்கவும்; மாற்றியமைத்த பழங்கதையை உண்மையான வரலாற்று '
            'உரையாகக் காட்டாதீர்கள்; குறிப்பாகக் கல்வியில் மூலத்திற்கு '
            'நன்றி கூறுவது நல்லது. ஒரு படைப்பில் பொது உரிமைக் குறி '
            'இருந்தால், அது வெறும் குறியீடே — உரிமைகளை உருவாக்காது; '
            'யாராவது அதைத் தவறாகப் பயன்படுத்தியிருக்கவும் வாய்ப்புள்ளது.',
      ),
    ],
    example: LocalizedText(
      'A publisher reprints a public domain Tamil classic and adds new '
          'introduction notes and illustrations. The publisher owns the new '
          'notes and drawings, but cannot stop another publisher from '
          'printing the original text. The book clearly states which parts '
          'are new and keeps the original text faithful.',
      'ஒரு வெளியீட்டாளர் பொது உரிமையில் உள்ள தமிழ்ப் பழங்கதையை '
          'மறுபிரசுரித்து, புதிய முன்னுரைக் குறிப்புகளையும் '
          'விளக்கப்படங்களையும் சேர்க்கிறார். புதிய குறிப்புகளும் '
          'வரைபடங்களும் வெளியீட்டாளருக்குச் சொந்தம்; ஆனால் அசல் '
          'உரையை மற்றொரு வெளியீட்டாளர் அச்சிடுவதைத் தடுக்க முடியாது. '
          'எந்தப் பகுதிகள் புதியவை என்பதைப் புத்தகம் தெளிவாகக் '
          'குறிப்பிடுகிறது; அசல் உரையை உண்மையாகவே வைத்திருக்கிறது.',
    ),
    tips: [
      LocalizedText(
        'You can own new additions without owning the original.',
        'அசலை உரிமையாக்காமலேயே புதிய சேர்க்கைகளை உரிமையாக்கலாம்.',
      ),
      LocalizedText(
        'The Public Domain Mark is a label, not a legal dedication.',
        'பொது உரிமைக் குறி ஒரு குறியீடு; சட்ட அர்ப்பணிப்பு அல்ல.',
      ),
      LocalizedText(
        'Credit the source as a courtesy and keep your edition accurate.',
        'நாகரிகமாக மூலத்திற்கு நன்றி கூறுங்கள்; பதிப்பைத் துல்லியமாக '
            'வைத்திருங்கள்.',
      ),
    ],
  ),
];

/// How CC0 and the public domain differ, side by side.
const List<PublicDomainComparisonRow> kCc0VsPublicDomain = [
  PublicDomainComparisonRow(
    aspect: LocalizedText('What it is', 'இது என்ன'),
    cc0: LocalizedText(
      'A voluntary legal dedication that removes copyright.',
      'பதிப்புரிமையை நீக்கும் விருப்ப சட்ட அர்ப்பணிப்பு.',
    ),
    publicDomain: LocalizedText(
      'A legal status: the work is no longer protected by copyright.',
      'ஒரு சட்ட நிலை: படைப்பு இனி பதிப்புரிமையால் பாதுகாக்கப்படுவதில்லை.',
    ),
  ),
  PublicDomainComparisonRow(
    aspect: LocalizedText('How it happens', 'எப்படி நிகழ்கிறது'),
    cc0: LocalizedText(
      'The creator chooses to apply CC0 to their own work.',
      'உருவாக்குநர் தம் படைப்புக்கு CC0-வைத் தேர்ந்தெடுத்துப் பயன்படுத்துகிறார்.',
    ),
    publicDomain: LocalizedText(
      'Copyright expires, the work never qualified, or the creator '
          'dedicates it.',
      'பதிப்புரிமைக் காலம் முடிகிறது, படைப்பு தகுதி பெறவில்லை அல்லது '
          'உருவாக்குநர் அர்ப்பணிக்கிறார்.',
    ),
  ),
  PublicDomainComparisonRow(
    aspect: LocalizedText('Credit required?', 'நன்றி தேவையா?'),
    cc0: LocalizedText(
      'Not legally required. A courtesy credit is still appreciated.',
      'சட்டப்படி தேவையில்லை. நாகரிகமாக நன்றி கூறுவது நல்லது.',
    ),
    publicDomain: LocalizedText(
      'Not required. Credit the source if you want to be helpful.',
      'தேவையில்லை. உதவும் நோக்கில் மூலத்திற்கு நன்றி கூறலாம்.',
    ),
  ),
  PublicDomainComparisonRow(
    aspect: LocalizedText(
      'Commercial use and adaptations',
      'வணிகப் பயன்பாடும் மாற்றியமைப்பும்',
    ),
    cc0: LocalizedText(
      'Allowed without permission.',
      'அனுமதி இன்றி அனுமதிக்கப்படுகின்றன.',
    ),
    publicDomain: LocalizedText(
      'Allowed without permission.',
      'அனுமதி இன்றி அனுமதிக்கப்படுகின்றன.',
    ),
  ),
  PublicDomainComparisonRow(
    aspect: LocalizedText('Works already free', 'ஏற்கனவே இலவசமான படைப்புகள்'),
    cc0: LocalizedText(
      'Not needed for works already in the public domain; use the Public '
          'Domain Mark to label them.',
      'ஏற்கனவே பொது உரிமையில் உள்ள படைப்புகளுக்கு CC0 தேவையில்லை; '
          'அவற்றைக் குறிக்க பொது உரிமைக் குறியைப் பயன்படுத்துங்கள்.',
    ),
    publicDomain: LocalizedText(
      'No application is needed. The Public Domain Mark can show that a '
          'work is free worldwide.',
      'விண்ணப்பம் தேவையில்லை. படைப்பு உலகளவில் இலவசம் என்பதைப் பொது '
          'உரிமைக் குறி காட்டலாம்.',
    ),
  ),
  PublicDomainComparisonRow(
    aspect: LocalizedText('What it covers', 'எதை உள்ளடக்குகிறது'),
    cc0: LocalizedText(
      'Copyright and related rights only, as far as the law allows.',
      'சட்டம் அனுமதிக்கும் அளவுக்குப் பதிப்புரிமை மற்றும் தொடர்புடைய '
          'உரிமைகளை மட்டும்.',
    ),
    publicDomain: LocalizedText(
      'Freedom from copyright. Trademarks, privacy and other rights may '
          'still apply.',
      'பதிப்புரிமையிலிருந்து விடுதலை. வணிக முத்திரைகள், தனியுரிமை '
          'மற்றும் பிற உரிமைகள் இன்னும் பொருந்தலாம்.',
    ),
  ),
];
