import '../models/learning.dart';
import '../models/tasl.dart';

/// The four TASL elements: Title, Author, Source and License.
const List<TaslElement> kTaslElements = [
  TaslElement(
    letter: 'T',
    name: LocalizedText('Title', 'தலைப்பு'),
    question: LocalizedText(
      'What is the work called?',
      'படைப்பின் பெயர் என்ன?',
    ),
    description: LocalizedText(
      'The name the creator gave the work. If there is no title, use a short '
          'description or the filename from the original page.',
      'உருவாக்குநர் படைப்பிற்கு வழங்கிய பெயர். தலைப்பு இல்லையெனில், சுருக்கமான '
          'விளக்கத்தையோ அசல் பக்கத்தில் உள்ள கோப்புப் பெயரையோ '
          'பயன்படுத்துங்கள்.',
    ),
    example: LocalizedText(
      '“Sunrise over the Lake”',
      '“ஏரியின் மேல் சூரிய உதயம்”',
    ),
    tip: LocalizedText(
      'Put titles in quotation marks so readers can see where the name starts '
          'and ends.',
      'பெயர் எங்கு தொடங்கி முடிகிறது என்பதை வாசகர்கள் அறிய, தலைப்பை '
          'மேற்கோள் குறிகளுக்குள் வையுங்கள்.',
    ),
  ),
  TaslElement(
    letter: 'A',
    name: LocalizedText('Author', 'ஆசிரியர்'),
    question: LocalizedText(
      'Who created the work?',
      'படைப்பை உருவாக்கியவர் யார்?',
    ),
    description: LocalizedText(
      'The creator’s name as they present it. For a company or organisation, '
          'use the organisation name. Include a link to the creator’s profile '
          'when you can.',
      'உருவாக்குநர் தம்மை அறிமுகப்படுத்தும் பெயர். நிறுவனம் அல்லது அமைப்பின் '
          'பெயரில் வெளியிடப்பட்டால் அதன் பெயரைப் பயன்படுத்துங்கள். '
          'முடிந்தால் உருவாக்குநரின் சுயவிவரத்திற்கு இணைப்பு வழங்குங்கள்.',
    ),
    example: LocalizedText('Meera Kumar', 'மீரா குமார்'),
    tip: LocalizedText(
      'For a pseudonym or anonymous creator, use the name given on the source '
          'page — do not guess a real name.',
      'புனைப்பெயர் அல்லது பெயர் கூறாத உருவாக்குநருக்கு, மூலப் பக்கத்தில் உள்ள '
          'பெயரையே பயன்படுத்துங்கள் — உண்மையான பெயரை ஊகிக்காதீர்கள்.',
    ),
  ),
  TaslElement(
    letter: 'S',
    name: LocalizedText('Source', 'மூலம்'),
    question: LocalizedText(
      'Where did you find the work?',
      'படைப்பை நீங்கள் எங்கு கண்டீர்கள்?',
    ),
    description: LocalizedText(
      'A link to the original page where the work is published, not a search '
          'result or a copy on another site. If the work is offline, name the '
          'book, exhibition or publication.',
      'படைப்பு வெளியிடப்பட்ட அசல் பக்கத்திற்கான இணைப்பு; தேடல் முடிவு அல்லது '
          'பிற தளத்தில் உள்ள நகல் அல்ல. படைப்பு இணையத்தில் இல்லையெனில், '
          'புத்தகம், கண்காட்சி அல்லது வெளியீட்டின் பெயரைக் குறிப்பிடுங்கள்.',
    ),
    example: LocalizedText(
      'The original Wikimedia Commons page',
      'விக்கிமீடியா காமன்ஸின் அசல் பக்கம்',
    ),
    tip: LocalizedText(
      'Link to the page where the creator published the work — that page also '
          'shows the licence.',
      'உருவாக்குநர் படைப்பை வெளியிட்ட பக்கத்திற்கு இணைப்பு வழங்குங்கள் — '
          'அந்தப் பக்கத்தில்தான் உரிமத்தகவலும் இருக்கும்.',
    ),
  ),
  TaslElement(
    letter: 'L',
    name: LocalizedText('License', 'உரிமம்'),
    question: LocalizedText(
      'What may others do with it?',
      'மற்றவர்கள் அதை எப்படிப் பயன்படுத்தலாம்?',
    ),
    description: LocalizedText(
      'The exact licence name and version, such as CC BY-SA 4.0, linked to '
          'its deed. If you adapted the work, say what you changed — for '
          'example, cropped, translated or remixed.',
      'CC BY-SA 4.0 போல சரியான உரிமப் பெயரும் அதன் பதிப்பும், உரிமப் '
          'பக்கத்திற்கு இணைக்கப்பட்டிருக்க வேண்டும். படைப்பை '
          'மாற்றியமைத்திருந்தால், என்ன மாற்றினீர்கள் — வெட்டியது, '
          'மொழிபெயர்த்தது அல்லது மறுகலவை செய்தது போல — குறிப்பிடுங்கள்.',
    ),
    example: LocalizedText('CC BY 4.0', 'CC BY 4.0'),
    tip: LocalizedText(
      'Do not shorten CC BY-SA 4.0 to “Creative Commons” — the version and '
          'conditions matter.',
      'CC BY-SA 4.0-வை “கிரியேட்டிவ் காமன்ஸ்” எனச் சுருக்காதீர்கள் — பதிப்பும் '
          'நிபந்தனைகளும் முக்கியம்.',
    ),
  ),
];

/// The worked example used throughout the TASL guide.
const TaslWorkedExample kTaslWorkedExample = TaslWorkedExample(
  title: LocalizedText('Sunrise over the Lake', 'ஏரியின் மேல் சூரிய உதயம்'),
  author: LocalizedText('Meera Kumar', 'மீரா குமார்'),
  source: LocalizedText('Wikimedia Commons', 'விக்கிமீடியா காமன்ஸ்'),
  license: LocalizedText('CC BY 4.0', 'CC BY 4.0'),
  creditLine: LocalizedText(
    '“Sunrise over the Lake” by Meera Kumar, via Wikimedia Commons, is '
        'licensed under CC BY 4.0. Changes: cropped and colour-adjusted.',
    '“ஏரியின் மேல் சூரிய உதயம்” — மீரா குமார், விக்கிமீடியா காமன்ஸ் வழியாக, '
        'CC BY 4.0 உரிமத்தின் கீழ். மாற்றங்கள்: வெட்டப்பட்டு நிறம் '
        'சரிசெய்யப்பட்டது.',
  ),
  note: LocalizedText(
    'In a real credit, “Sunrise over the Lake”, “Meera Kumar”, “Wikimedia '
        'Commons” and “CC BY 4.0” would each be links to the original work, '
        'the creator, the source page and the licence deed.',
    'உண்மையான நன்றி உரையில் “ஏரியின் மேல் சூரிய உதயம்”, “மீரா குமார்”, '
        '“விக்கிமீடியா காமன்ஸ்” மற்றும் “CC BY 4.0” ஆகியவை முறையே அசல் '
        'படைப்பு, உருவாக்குநர், மூலப் பக்கம் மற்றும் உரிமப் பக்கத்திற்கு '
        'இணைக்கப்படும்.',
  ),
);

/// Copy-ready credit sentences for common situations.
const List<TaslTemplate> kTaslTemplates = [
  TaslTemplate(
    id: 'image',
    title: LocalizedText(
      'Photo or image on a page',
      'பக்கத்தில் புகைப்படம் அல்லது படம்',
    ),
    template: LocalizedText(
      '“Title” by Author, via Source, is licensed under License.',
      '“தலைப்பு” — ஆசிரியர், மூலம் வழியாக, உரிமம் உரிமத்தின் கீழ்.',
    ),
    note: LocalizedText(
      'Link the title, author, source and licence wherever possible.',
      'முடிந்தவரை தலைப்பு, ஆசிரியர், மூலம் மற்றும் உரிமத்திற்கு இணைப்பு '
          'வழங்குங்கள்.',
    ),
  ),
  TaslTemplate(
    id: 'video',
    title: LocalizedText(
      'Video, audio or presentation',
      'வீடியோ, ஒலி அல்லது விளக்கக்காட்சி',
    ),
    template: LocalizedText(
      'Title by Author is licensed under License. Source: link.',
      'தலைப்பு — ஆசிரியர், உரிமம் உரிமத்தின் கீழ். மூலம்: இணைப்பு.',
    ),
    note: LocalizedText(
      'Put the credit in the description and, if possible, on screen.',
      'நன்றி உரையை விளக்கத்திலும், முடிந்தால் திரையிலும் இடுங்கள்.',
    ),
  ),
  TaslTemplate(
    id: 'adapted',
    title: LocalizedText(
      'Adapted or remixed work',
      'மாற்றியமைத்த அல்லது மறுகலவை செய்த படைப்பு',
    ),
    template: LocalizedText(
      'Adapted from “Title” by Author (Source), licensed under License. '
          'Changes: describe what you changed.',
      '“தலைப்பு” — ஆசிரியர் (மூலம்) படைப்பிலிருந்து மாற்றியமைக்கப்பட்டது; '
          'உரிமம் உரிமத்தின் கீழ். மாற்றங்கள்: நீங்கள் மாற்றியதை '
          'விவரிக்கவும்.',
    ),
    note: LocalizedText(
      'Note your changes, and use the same licence if the original has a '
          'ShareAlike condition.',
      'உங்கள் மாற்றங்களைக் குறிப்பிடுங்கள்; அசலில் ShareAlike நிபந்தனை '
          'இருந்தால் அதே உரிமத்தைப் பயன்படுத்துங்கள்.',
    ),
  ),
];

/// Incomplete credits and how to improve them.
const List<TaslMistake> kTaslMistakes = [
  TaslMistake(
    wrong: LocalizedText(
      '“Photo: Internet” or “Credit: Google”',
      '“படம்: இணையம்” அல்லது “நன்றி: கூகுள்”',
    ),
    better: LocalizedText(
      'Name the actual creator and link to the original page.',
      'உண்மையான உருவாக்குநரின் பெயரைக் கூறி, அசல் பக்கத்திற்கு இணைப்பு '
          'வழங்குங்கள்.',
    ),
  ),
  TaslMistake(
    wrong: LocalizedText(
      'Writing only “Creative Commons” without the licence code or version.',
      'உரிமக் குறியீடோ பதிப்போ இல்லாமல் “கிரியேட்டிவ் காமன்ஸ்” என்று மட்டும் '
          'எழுதுவது.',
    ),
    better: LocalizedText(
      'Write the exact licence and version, such as CC BY-SA 4.0, and link to '
          'its deed.',
      'CC BY-SA 4.0 போல சரியான உரிமத்தையும் பதிப்பையும் எழுதி, அதன் '
          'பக்கத்திற்கு இணைப்பு வழங்குங்கள்.',
    ),
  ),
  TaslMistake(
    wrong: LocalizedText(
      'Linking to a search results page or an image file with no context.',
      'தேடல் முடிவுப் பக்கத்திற்கோ சூழல் இல்லாத படக் கோப்பிற்கோ இணைப்பு '
          'வழங்குவது.',
    ),
    better: LocalizedText(
      'Link to the original page where the creator published the work and '
          'licence.',
      'உருவாக்குநர் படைப்பையும் உரிமத்தையும் வெளியிட்ட அசல் பக்கத்திற்கு '
          'இணைப்பு வழங்குங்கள்.',
    ),
  ),
  TaslMistake(
    wrong: LocalizedText(
      'Sharing an adaptation without saying that you changed the work.',
      'படைப்பை மாற்றியமைத்ததைக் குறிப்பிடாமல் அதைப் பகிர்வது.',
    ),
    better: LocalizedText(
      'Add a short “Changes:” note, especially for CC BY and CC BY-SA works.',
      'குறுகிய “மாற்றங்கள்:” குறிப்பைச் சேருங்கள்; குறிப்பாக CC BY மற்றும் '
          'CC BY-SA படைப்புகளுக்கு.',
    ),
  ),
];
