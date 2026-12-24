import '../models/copyright_basics.dart';
import '../models/learning.dart';

/// Four short rules that summarise copyright basics.
const List<LocalizedText> kCopyrightBasicsRules = [
  LocalizedText(
    'Copyright starts automatically when an original work is fixed in a '
        'tangible form.',
    'ஒரு அசல் படைப்பு உறுதியான வடிவில் சேமிக்கப்பட்டவுடன் பதிப்புரிமை '
        'தானாகவே தொடங்குகிறது.',
  ),
  LocalizedText(
    'It protects the expression, not the ideas, facts or styles behind it.',
    'அது கருத்துகள், உண்மைகள் அல்லது பாணிகளை அல்ல, வெளிப்பாட்டைப் '
        'பாதுகாக்கிறது.',
  ),
  LocalizedText(
    'The owner controls copying, sharing, performing, displaying and adapting '
        'the work.',
    'நகலெடுத்தல், பகிர்தல், நிகழ்த்துதல், காட்சிப்படுத்துதல் மற்றும் '
        'மாற்றியமைத்தலை உரிமையாளர் கட்டுப்படுத்துகிறார்.',
  ),
  LocalizedText(
    'Others may use it with permission, under a licence, or because an '
        'exception or the public domain applies.',
    'மற்றவர்கள் அனுமதி, உரிமம், சட்ட விதிவிலக்கு அல்லது பொது உரிமை மூலம் '
        'படைப்பைப் பயன்படுத்தலாம்.',
  ),
];

/// Twelve copyright basics definitions, each with a real-world example.
const List<CopyrightTerm> kCopyrightTerms = [
  CopyrightTerm(
    id: 'copyright',
    term: LocalizedText('Copyright', 'பதிப்புரிமை'),
    definition: LocalizedText(
      'A set of exclusive rights that the law gives the creator of an original '
          'work, such as the right to copy, share, perform, display or adapt '
          'it.',
      'ஒரு தனித்துவமான படைப்பை உருவாக்கியவருக்குச் சட்டம் வழங்கும் '
          'தனிச்சிறப்பு உரிமைகளின் தொகுப்பு — அதை நகலெடுத்தல், பகிர்தல், '
          'நிகழ்த்துதல், காட்சிப்படுத்துதல் அல்லது மாற்றியமைத்தலைக் '
          'கட்டுப்படுத்தும் உரிமை.',
    ),
    example: LocalizedText(
      'When Anika writes and records an original song, she automatically owns '
          'the copyright in both the lyrics and the recording.',
      'அனிகா ஒரு அசல் பாடலை எழுதி பதிவு செய்தால், அதன் வரிகளுக்கும் '
          'ஒலிப்பதிவுக்கும் பதிப்புரிமை தானாகவே அவருக்குச் சேரும்.',
    ),
  ),
  CopyrightTerm(
    id: 'original-work',
    term: LocalizedText('Original work', 'அசல் படைப்பு'),
    definition: LocalizedText(
      'A creation that comes from the author’s own skill and effort and is not '
          'copied from someone else.',
      'ஆசிரியரின் சொந்த திறமையாலும் உழைப்பாலும் உருவான, '
          'வேறொன்றிலிருந்து நகலெடுக்கப்படாத படைப்பு.',
    ),
    example: LocalizedText(
      'A hand-drawn poster for a school science fair is an original work; a '
          'tracing of a famous cartoon is not.',
      'கையால் வரையப்பட்ட பள்ளி அறிவியல் கண்காட்சி சுவரொட்டி அசல் படைப்பு; '
          'புகழ்பெற்ற கார்ட்டூனை மட்டும் தேய்த்து வரைவது அல்ல.',
    ),
  ),
  CopyrightTerm(
    id: 'fixation',
    term: LocalizedText(
      'Fixation (tangible form)',
      'உறுதியான வடிவம் (Fixation)',
    ),
    definition: LocalizedText(
      'A work is “fixed” when it is saved or recorded in a form that can be '
          'seen, heard or copied — such as a file, a page, a recording or a '
          'canvas.',
      'ஒரு படைப்பு பார்க்கவோ, கேட்கவோ, நகலெடுக்கவோ கூடிய வடிவத்தில் '
          'சேமிக்கப்பட்டால் அது “நிலைநிறுத்தப்பட்டது” எனப்படும் — கோப்பு, '
          'பக்கம், ஒலிப்பதிவு அல்லது ஓவியம் போல.',
    ),
    example: LocalizedText(
      'A tune you only hum in the shower is not fixed; once you record it on '
          'your phone, that recording and the musical work can be protected.',
      'குளியலறையில் மட்டும் முணுமுணுக்கும் இசை நிலைநிறுத்தப்படவில்லை; அதை '
          'மொபைலில் பதிவு செய்தவுடன் அந்த ஒலிப்பதிவும் இசைப் படைப்பும் '
          'பதிப்புரிமை பெறலாம்.',
    ),
  ),
  CopyrightTerm(
    id: 'idea-expression',
    term: LocalizedText(
      'Idea–expression distinction',
      'கருத்து–வெளிப்பாட்டு வேறுபாடு',
    ),
    definition: LocalizedText(
      'Copyright protects the way an idea is expressed, not the idea itself. '
          'Anyone may use the same idea, fact, method or style in their own '
          'original expression.',
      'பதிப்புரிமை ஒரு கருத்தை அல்ல, அது வெளிப்படும் விதத்தைப் பாதுகாக்கிறது. '
          'அதே கருத்து, உண்மை, முறை அல்லது பாணியை யாரும் தம் சொந்த '
          'வெளிப்பாட்டில் பயன்படுத்தலாம்.',
    ),
    example: LocalizedText(
      'Two filmmakers can both make documentaries about climate change. Neither '
          'may copy the other’s script, footage or narration, but the topic '
          'itself is free to use.',
      'இரண்டு இயக்குநர்களும் பருவநிலை மாற்றம் பற்றி ஆவணப்படம் எடுக்கலாம். '
          'ஒருவரின் திரைக்கதை, காட்சிகள் அல்லது குரலை மற்றவர் நகலெடுக்க '
          'முடியாது; ஆனால் தலைப்பு யாருக்கும் சொந்தமானது அல்ல.',
    ),
  ),
  CopyrightTerm(
    id: 'exclusive-rights',
    term: LocalizedText('Exclusive rights', 'தனிச்சிறப்பு உரிமைகள்'),
    definition: LocalizedText(
      'The owner’s legal rights to control reproduction, distribution, public '
          'performance, public display and adaptation of the work.',
      'படைப்பை நகலெடுத்தல், விநியோகித்தல், பொதுவில் நிகழ்த்துதல், '
          'காட்சிப்படுத்துதல் மற்றும் மாற்றியமைத்தல் ஆகியவற்றைக் '
          'கட்டுப்படுத்த உரிமையாளருக்கு உள்ள சட்ட உரிமைகள்.',
    ),
    example: LocalizedText(
      'A novelist can decide who may print copies, translate the book, turn it '
          'into an audiobook or adapt it into a film.',
      'ஒரு நாவலாசிரியர் தம் புத்தகத்தை யார் அச்சிடலாம், மொழிபெயர்க்கலாம், '
          'ஒலிப்புத்தகமாக்கலாம் அல்லது திரைப்படமாக்கலாம் என்பதை முடிவு '
          'செய்யலாம்.',
    ),
  ),
  CopyrightTerm(
    id: 'copyright-owner',
    term: LocalizedText('Copyright owner', 'பதிப்புரிமை உரிமையாளர்'),
    definition: LocalizedText(
      'The person or organisation that holds the copyright. It is usually the '
          'creator at first, but it can be sold, transferred, licensed or, in '
          'some jobs, belong to an employer.',
      'பதிப்புரிமையைக் கொண்டிருப்பவர். முதலில் பொதுவாக உருவாக்குநரே; ஆனால் '
          'அதை விற்கலாம், மாற்றலாம், உரிமம் வழங்கலாம்; சில வேலைகளில் அது '
          'முதலாளிக்குச் சொந்தமாகலாம்.',
    ),
    example: LocalizedText(
      'A photographer keeps the copyright in a wedding photo unless their '
          'contract says the couple or the studio owns it.',
      'திருமண புகைப்படத்தின் பதிப்புரிமை புகைப்படக் கலைஞரிடமே இருக்கும்; '
          'ஒப்பந்தத்தில் அது மணமக்களுக்கோ ஸ்டூடியோவுக்கோ சொந்தம் என்று '
          'இருந்தால் மட்டுமே மாறும்.',
    ),
  ),
  CopyrightTerm(
    id: 'infringement',
    term: LocalizedText('Copyright infringement', 'பதிப்புரிமை மீறல்'),
    definition: LocalizedText(
      'Copying, sharing, performing or adapting a protected work without '
          'permission or a legal exception.',
      'அனுமதியின்றியோ சட்ட விதிவிலக்கின்றியோ பாதுகாக்கப்பட்ட படைப்பை '
          'நகலெடுத்தல், பகிர்தல், நிகழ்த்துதல் அல்லது மாற்றியமைத்தல்.',
    ),
    example: LocalizedText(
      'Uploading a full commercial movie to a video site without permission is '
          'infringement, even if the uploader bought the DVD.',
      'DVD-யை வாங்கியிருந்தாலும், வணிகத் திரைப்படம் முழுவதையும் '
          'அனுமதியின்றி வீடியோ தளத்தில் பதிவேற்றுவது பதிப்புரிமை '
          'மீறலாகும்.',
    ),
  ),
  CopyrightTerm(
    id: 'fair-use',
    term: LocalizedText(
      'Fair use / fair dealing',
      'நியாயமான பயன்பாடு / நியாயமான கையாளுகை',
    ),
    definition: LocalizedText(
      'Limited exceptions that allow short or transformative uses — such as '
          'quoting, criticism, teaching or news reporting — without permission. '
          'The exact rules differ by country.',
      'மேற்கோள் காட்டுதல், விமர்சனம், கற்பித்தல் அல்லது செய்தி அறிக்கை போன்ற '
          'குறுகிய அல்லது மாற்றமளிக்கும் பயன்பாட்டுக்கு அனுமதியின்றி '
          'வரையறுக்கப்பட்ட விதிவிலக்குகள். சரியான விதிகள் நாட்டுக்கு நாடு '
          'வேறுபடும்.',
    ),
    example: LocalizedText(
      'A reviewer may show short clips while criticising a film, but showing '
          'the whole film for free is usually not fair use.',
      'ஒரு விமர்சகர் திரைப்படத்தை விமர்சிக்கும்போது சிறு காட்சிகளைக் '
          'காட்டலாம்; ஆனால் முழுத் திரைப்படத்தையும் இலவசமாகக் காட்டுவது '
          'பொதுவாக நியாயமான பயன்பாடாகாது.',
    ),
  ),
  CopyrightTerm(
    id: 'public-domain',
    term: LocalizedText('Public domain', 'பொது உரிமை'),
    definition: LocalizedText(
      'Works that are no longer protected by copyright, or never were, so '
          'anyone may use them without permission.',
      'பதிப்புரிமை பாதுகாப்பு முடிந்துவிட்ட அல்லது எப்போதும் இல்லாத '
          'படைப்புகள்; அவற்றை யாரும் அனுமதியின்றி பயன்படுத்தலாம்.',
    ),
    example: LocalizedText(
      'A novel whose copyright term has expired can be translated and published '
          'by anyone, because the story now belongs to everyone.',
      'பதிப்புரிமைக் காலம் முடிந்த ஒரு நாவலை யாரும் மொழிபெயர்த்து '
          'வெளியிடலாம்; ஏனெனில் அந்தக் கதை இப்போது அனைவருக்கும் '
          'சொந்தமானது.',
    ),
  ),
  CopyrightTerm(
    id: 'creative-commons',
    term: LocalizedText(
      'Creative Commons licence',
      'கிரியேட்டிவ் காமன்ஸ் உரிமம்',
    ),
    definition: LocalizedText(
      'A free, standard public licence that a creator uses to let others copy, '
          'share or adapt a work under clear conditions, such as giving credit '
          'or avoiding commercial use.',
      'உருவாக்குநர் தம் படைப்பை மற்றவர்கள் நகலெடுக்க, பகிர, மாற்றியமைக்க '
          'அனுமதிக்கப் பயன்படுத்தும் இலவச, நிலையான பொது உரிமம்; நன்றி '
          'கூறுதல் அல்லது வணிகமற்ற பயன்பாடு போன்ற தெளிவான நிபந்தனைகளுடன்.',
    ),
    example: LocalizedText(
      'A teacher shares a worksheet under CC BY-NC-SA, so other teachers may '
          'adapt it for their classes with credit, without selling it and under '
          'the same licence.',
      'ஒரு ஆசிரியர் தம் பணித்தாளை CC BY-NC-SA-வின் கீழ் பகிர்ந்தால், மற்ற '
          'ஆசிரியர்கள் நன்றி கூறி, விற்காமல், அதே உரிமத்தில் அதை '
          'மாற்றியமைத்துப் பயன்படுத்தலாம்.',
    ),
  ),
  CopyrightTerm(
    id: 'attribution',
    term: LocalizedText('Attribution', 'நன்றி கூறுதல் (Attribution)'),
    definition: LocalizedText(
      'Crediting the creator, source and licence in the way the licence '
          'requires. Credit alone does not make an unauthorised copy lawful.',
      'உரிமம் கோரும் வகையில் உருவாக்குநர், மூலம் மற்றும் உரிமத்தைக் '
          'குறிப்பிடுதல். நன்றி கூறுவது மட்டும் அனுமதியற்ற நகலை '
          'சட்டப்பூர்வமாக்காது.',
    ),
    example: LocalizedText(
      'A blog post using a CC BY photo credits the photographer, links to the '
          'original page and names the licence.',
      'CC BY புகைப்படத்தைப் பயன்படுத்தும் வலைப்பதிவு புகைப்படக் கலைஞருக்கு '
          'நன்றி கூறி, அசல் பக்கத்திற்கும் உரிமத்திற்கும் இணைப்பு '
          'வழங்குகிறது.',
    ),
  ),
  CopyrightTerm(
    id: 'copyright-term',
    term: LocalizedText('Copyright term', 'பதிப்புரிமைக் காலம்'),
    definition: LocalizedText(
      'How long copyright lasts. For many works in many countries it is the '
          'creator’s lifetime plus 70 years, counted from the end of the year '
          'of death, but rules vary.',
      'பதிப்புரிமை எவ்வளவு காலம் நீடிக்கும் என்பது. பல நாடுகளில் பல '
          'படைப்புகளுக்கு இது உருவாக்குநரின் வாழ்நாள் மற்றும் இறந்த ஆண்டின் '
          'இறுதியிலிருந்து 70 ஆண்டுகள்; ஆனால் விதிகள் நாட்டுக்கு நாடு '
          'மாறும்.',
    ),
    example: LocalizedText(
      'Works by an author who died in 1950 may enter the public domain in a '
          'life-plus-70 country at the start of 2021, but may still be '
          'protected in a country with a longer term.',
      '1950-ல் இறந்த எழுத்தாளரின் படைப்புகள் “வாழ்நாள் + 70” விதி கொண்ட '
          'நாட்டில் 2021 தொடக்கத்தில் பொது உரிமைக்கு வரலாம்; நீண்ட காலம் '
          'கொண்ட நாட்டில் இன்னும் பாதுகாக்கப்படலாம்.',
    ),
  ),
];
