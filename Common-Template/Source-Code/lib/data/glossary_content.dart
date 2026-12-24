import '../models/copyright_basics.dart';
import '../models/glossary.dart';
import '../models/learning.dart';
import 'copyright_basics_content.dart';

/// Classification and cross-references for the twelve terms that also appear
/// in the short copyright basics guide.
class _LegacyGlossaryMeta {
  const _LegacyGlossaryMeta(
    this.category,
    this.relatedIds, {
    this.aliases = const [],
  });

  final GlossaryCategory category;
  final List<String> relatedIds;
  final List<String> aliases;
}

const Map<String, _LegacyGlossaryMeta> _legacyMeta = {
  'copyright': _LegacyGlossaryMeta(
    GlossaryCategory.fundamentals,
    ['original-work', 'fixation', 'exclusive-rights'],
    aliases: ['author right', 'intellectual property', 'protected work'],
  ),
  'original-work': _LegacyGlossaryMeta(
    GlossaryCategory.fundamentals,
    ['copyright', 'fixation', 'idea-expression'],
    aliases: ['originality', 'new work'],
  ),
  'fixation': _LegacyGlossaryMeta(
    GlossaryCategory.fundamentals,
    ['original-work', 'copyright'],
    aliases: ['tangible form', 'fixed', 'recorded'],
  ),
  'idea-expression': _LegacyGlossaryMeta(
    GlossaryCategory.fundamentals,
    ['original-work', 'copyright', 'derivative-work'],
    aliases: ['idea expression', 'idea/expression', 'expression'],
  ),
  'exclusive-rights': _LegacyGlossaryMeta(
    GlossaryCategory.rightsAndOwnership,
    ['copyright-owner', 'distribution', 'public-performance'],
    aliases: ['economic rights', 'owner rights'],
  ),
  'copyright-owner': _LegacyGlossaryMeta(
    GlossaryCategory.rightsAndOwnership,
    ['exclusive-rights', 'license', 'attribution'],
    aliases: ['rights holder', 'copyright holder', 'owner'],
  ),
  'infringement': _LegacyGlossaryMeta(
    GlossaryCategory.usingAndSharing,
    ['copyright-exception', 'fair-use', 'notice-and-takedown'],
    aliases: ['piracy', 'unauthorised use', 'infringe'],
  ),
  'fair-use': _LegacyGlossaryMeta(
    GlossaryCategory.usingAndSharing,
    ['copyright-exception', 'infringement', 'public-domain'],
    aliases: ['fair dealing', 'fair use'],
  ),
  'public-domain': _LegacyGlossaryMeta(
    GlossaryCategory.usingAndSharing,
    ['cc0', 'copyright-term', 'orphan-work'],
    aliases: ['expired copyright', 'public domain'],
  ),
  'creative-commons': _LegacyGlossaryMeta(
    GlossaryCategory.licensing,
    ['license', 'attribution', 'cc0'],
    aliases: ['creative commons', 'cc license', 'cc licence'],
  ),
  'attribution': _LegacyGlossaryMeta(
    GlossaryCategory.licensing,
    ['creative-commons', 'license', 'moral-rights'],
    aliases: ['credit', 'giving credit', 'by'],
  ),
  'copyright-term': _LegacyGlossaryMeta(
    GlossaryCategory.fundamentals,
    ['public-domain', 'copyright', 'orphan-work'],
    aliases: ['duration', 'life plus 70', 'expiry'],
  ),
};

/// Additional legal and licensing terms beyond the copyright basics guide.
const List<GlossaryTerm> _extraGlossaryTerms = [
  GlossaryTerm(
    id: 'license',
    term: LocalizedText('License (licence)', 'உரிமம் (License)'),
    definition: LocalizedText(
      'A permission from the copyright owner that allows others to use a work '
          'in specific ways. A license can set conditions, such as giving '
          'credit or limiting commercial use.',
      'பதிப்புரிமை உரிமையாளர், தம் படைப்பைக் குறிப்பிட்ட வழிகளில் பயன்படுத்த '
          'மற்றவர்களுக்கு வழங்கும் அனுமதி. நன்றி கூறுதல் அல்லது வணிகப் '
          'பயன்பாட்டைக் கட்டுப்படுத்துதல் போன்ற நிபந்தனைகளை உரிமம் விதிக்கலாம்.',
    ),
    example: LocalizedText(
      'A photographer shares a picture under a Creative Commons license that '
          'allows classroom use but requires credit.',
      'ஒரு புகைப்படக் கலைஞர், வகுப்பறைப் பயன்பாட்டை அனுமதிக்கும் ஆனால் '
          'நன்றி கூறுவதைக் கட்டாயமாக்கும் கிரியேட்டிவ் காமன்ஸ் உரிமத்தின் '
          'கீழ் படத்தைப் பகிர்கிறார்.',
    ),
    category: GlossaryCategory.licensing,
    relatedIds: ['exclusive-rights', 'creative-commons', 'royalty'],
    aliases: ['licence', 'licensing', 'permission'],
  ),
  GlossaryTerm(
    id: 'derivative-work',
    term: LocalizedText('Derivative work', 'மாற்றியமைக்கப்பட்ட படைப்பு'),
    definition: LocalizedText(
      'A new work created by adapting, translating, editing, remixing or '
          'otherwise building on an existing protected work. Permission is '
          'usually needed unless an exception or license allows it.',
      'ஏற்கனவே பாதுகாக்கப்பட்ட படைப்பை மாற்றியமைத்து, மொழிபெயர்த்து, '
          'தொகுத்து, ரீமிக்ஸ் செய்து அல்லது அதன் அடிப்படையில் உருவாக்கப்படும் '
          'புதிய படைப்பு. விதிவிலக்கோ உரிமமோ அனுமதிக்காத வரை பொதுவாக '
          'அனுமதி தேவை.',
    ),
    example: LocalizedText(
      'Translating a novel into Tamil or turning a song into a short film can '
          'create a derivative work.',
      'ஒரு நாவலைத் தமிழில் மொழிபெயர்ப்பது அல்லது ஒரு பாடலைச் சிறு '
          'திரைப்படமாக மாற்றுவது மாற்றியமைக்கப்பட்ட படைப்பை உருவாக்கலாம்.',
    ),
    category: GlossaryCategory.usingAndSharing,
    relatedIds: ['exclusive-rights', 'no-derivatives', 'share-alike'],
    aliases: ['adaptation', 'remix', 'translation'],
  ),
  GlossaryTerm(
    id: 'distribution',
    term: LocalizedText('Distribution', 'விநியோகம்'),
    definition: LocalizedText(
      'The right to make copies of a work available to the public, for example '
          'by selling, renting, lending or otherwise transferring them.',
      'படைப்பின் நகல்களை விற்பனை, வாடகை, கடன் அல்லது வேறு வழிகளில் '
          'பொதுமக்களுக்குக் கிடைக்கச் செய்யும் உரிமை.',
    ),
    example: LocalizedText(
      'Uploading a song to a store or printing posters to sell are forms of '
          'distribution.',
      'ஒரு பாடலை இசைக் கடையில் பதிவேற்றுவதும், விற்பனைக்காகச் '
          'சுவரொட்டிகளை அச்சிடுவதும் விநியோகத்தின் வடிவங்கள்.',
    ),
    category: GlossaryCategory.rightsAndOwnership,
    relatedIds: ['exclusive-rights', 'public-performance', 'license'],
    aliases: ['distribute', 'selling copies', 'rental'],
  ),
  GlossaryTerm(
    id: 'public-performance',
    term: LocalizedText('Public performance', 'பொது நிகழ்த்தல்'),
    definition: LocalizedText(
      'Performing a work for an audience outside a private circle, whether live '
          'on stage or through a recording, broadcast or online stream.',
      'தனிப்பட்ட வட்டத்திற்கு வெளியே உள்ள பார்வையாளர்களுக்கு, நேரடி '
          'அரங்கிலோ அல்லது பதிவு, ஒளிபரப்பு அல்லது இணைய ஸ்ட்ரீம் வழியிலோ '
          'படைப்பை நிகழ்த்துவது.',
    ),
    example: LocalizedText(
      'Playing a copyrighted song at a public concert or streaming it during a '
          'large online class can be a public performance.',
      'பொது இசை நிகழ்ச்சியில் பதிப்புரிமை உள்ள பாடலை ஒலிப்பதும், பெரிய '
          'இணைய வகுப்பில் ஸ்ட்ரீம் செய்வதும் பொது நிகழ்த்தலாகலாம்.',
    ),
    category: GlossaryCategory.rightsAndOwnership,
    relatedIds: ['exclusive-rights', 'public-display', 'distribution'],
    aliases: ['perform', 'concert', 'broadcast', 'stream'],
  ),
  GlossaryTerm(
    id: 'public-display',
    term: LocalizedText('Public display', 'பொதுக் காட்சி'),
    definition: LocalizedText(
      'Showing a work to the public, such as projecting an image, hanging a '
          'painting in a gallery or placing a poster in a shop window.',
      'ஒரு படத்தைத் திரையிடுவது, ஓவியத்தைக் காட்சியகத்தில் தொங்கவிடுவது '
          'அல்லது சுவரொட்டியைக் கடை ஜன்னலில் வைப்பது போல, படைப்பைப் '
          'பொதுமக்களுக்குக் காட்டுவது.',
    ),
    example: LocalizedText(
      'Showing a copyrighted photograph on a large screen at a community event '
          'is a public display.',
      'சமூக நிகழ்வில் பெரிய திரையில் பதிப்புரிமை உள்ள புகைப்படத்தைக் '
          'காட்டுவது பொதுக் காட்சியாகும்.',
    ),
    category: GlossaryCategory.rightsAndOwnership,
    relatedIds: ['exclusive-rights', 'public-performance', 'distribution'],
    aliases: ['display', 'exhibition', 'project'],
  ),
  GlossaryTerm(
    id: 'moral-rights',
    term: LocalizedText('Moral rights', 'தார்மீக உரிமைகள்'),
    definition: LocalizedText(
      'Rights that protect the personal link between a creator and the work, '
          'such as the right to be named and the right to object to harmful '
          'changes. They may last even after the copyright is sold.',
      'படைப்பாளருக்கும் படைப்புக்கும் உள்ள தனிப்பட்ட தொடர்பைப் பாதுகாக்கும் '
          'உரிமைகள்; பெயர் குறிப்பிடப்படும் உரிமை, படைப்பைச் சேதப்படுத்தும் '
          'மாற்றங்களை எதிர்க்கும் உரிமை போன்றவை. பதிப்புரிமை விற்கப்பட்ட '
          'பிறகும் இவை நீடிக்கலாம்.',
    ),
    example: LocalizedText(
      'An author may still object if a publisher changes the work so much that '
          'it harms the author\'s reputation.',
      'பதிப்பகம் படைப்பை மிகவும் மாற்றி ஆசிரியரின் நற்பெயருக்குக் கேடு '
          'விளைவித்தால், ஆசிரியர் அதை எதிர்க்கலாம்.',
    ),
    category: GlossaryCategory.rightsAndOwnership,
    relatedIds: ['attribution', 'copyright-owner', 'infringement'],
    aliases: ['integrity right', 'paternity right', 'droit moral'],
  ),
  GlossaryTerm(
    id: 'copyright-notice',
    term: LocalizedText('Copyright notice', 'பதிப்புரிமை அறிவிப்பு'),
    definition: LocalizedText(
      'A statement such as "© 2026 Asha Rao" that names the copyright owner '
          'and year. It reminds users that the work is protected, but in most '
          'countries protection does not depend on adding a notice.',
      '“© 2026 ஆசிரியர் பெயர்” போல உரிமையாளரையும் ஆண்டையும் குறிப்பிடும் '
          'அறிவிப்பு. படைப்பு பாதுகாக்கப்பட்டுள்ளது என்பதை இது நினைவூட்டுகிறது; '
          'ஆனால் பெரும்பாலான நாடுகளில் அறிவிப்பு இல்லாமலும் பாதுகாப்பு கிடைக்கும்.',
    ),
    example: LocalizedText(
      'A photographer adds "© 2026 Asha Rao" to a website footer so visitors '
          'can see who owns the image.',
      'ஒரு புகைப்படக் கலைஞர் தளத்தின் அடிப்பகுதியில் “© 2026 ஆசா ராவ்” என்று '
          'சேர்த்து, படத்தின் உரிமையாளர் யார் என்பதைப் பார்வையாளர்களுக்குக் '
          'காட்டுகிறார்.',
    ),
    category: GlossaryCategory.fundamentals,
    relatedIds: ['copyright', 'copyright-registration', 'license'],
    aliases: ['copyright symbol', '©', 'all rights reserved'],
  ),
  GlossaryTerm(
    id: 'copyright-registration',
    term: LocalizedText('Copyright registration', 'பதிப்புரிமைப் பதிவு'),
    definition: LocalizedText(
      'The formal step of recording a copyright claim with a national '
          'copyright office. Registration is not required for protection in '
          'most countries, but it can provide stronger evidence and extra '
          'legal remedies.',
      'தேசிய பதிப்புரிமை அலுவலகத்தில் பதிப்புரிமை உரிமைக் கோரிக்கையைப் பதிவு '
          'செய்யும் முறையான நடைமுறை. பெரும்பாலான நாடுகளில் பாதுகாப்பிற்குப் '
          'பதிவு கட்டாயமில்லை; ஆனால் அது வலுவான சான்றும் கூடுதல் சட்டத் '
          'தீர்வுகளும் தரக்கூடும்.',
    ),
    example: LocalizedText(
      'Before suing for infringement in a country that requires it, an author '
          'may need to register the work with that country\'s copyright office.',
      'பதிவைக் கட்டாயமாக்கும் நாட்டில் பதிப்புரிமை மீறலுக்கு வழக்குத் '
          'தொடர்வதற்கு முன், ஆசிரியர் அந்நாட்டின் பதிப்புரிமை அலுவலகத்தில் '
          'படைப்பைப் பதிவு செய்ய வேண்டியிருக்கலாம்.',
    ),
    category: GlossaryCategory.fundamentals,
    relatedIds: ['copyright', 'copyright-notice', 'orphan-work'],
    aliases: ['register', 'copyright office', 'registration'],
  ),
  GlossaryTerm(
    id: 'copyright-exception',
    term: LocalizedText('Copyright exception', 'பதிப்புரிமை விதிவிலக்கு'),
    definition: LocalizedText(
      'A rule in law that allows limited use of a protected work without '
          'permission, for example for teaching, news reporting, libraries or '
          'parody. Each country defines its own exceptions.',
      'கற்பித்தல், செய்தி அறிக்கை, நூலகங்கள் அல்லது நகைச்சுவைப் பிரதி போன்ற '
          'குறுகிய பயன்பாட்டுக்கு அனுமதியின்றி பாதுகாக்கப்பட்ட படைப்பைப் '
          'பயன்படுத்தச் சட்டம் வழங்கும் விதிவிலக்கு. ஒவ்வொரு நாடும் தன் '
          'விதிவிலக்குகளைத் தானே வரையறுக்கிறது.',
    ),
    example: LocalizedText(
      'A teacher quoting a few lines in a lesson may rely on an educational '
          'exception, but copying a whole textbook usually needs permission.',
      'ஒரு ஆசிரியர் பாடத்தில் சில வரிகளை மேற்கோள் காட்டுவது கல்வி '
          'விதிவிலக்கின் கீழ் அமையலாம்; ஆனால் முழுப் பாடப்புத்தகத்தையும் '
          'நகலெடுக்கப் பொதுவாக அனுமதி தேவை.',
    ),
    category: GlossaryCategory.usingAndSharing,
    relatedIds: ['fair-use', 'infringement', 'license'],
    aliases: ['limitation', 'exemption', 'permitted use'],
  ),
  GlossaryTerm(
    id: 'commercial-use',
    term: LocalizedText('Commercial use', 'வணிகப் பயன்பாடு'),
    definition: LocalizedText(
      'Using a work in a way intended to make money or gain a business '
          'advantage, such as selling products, running ads or promoting a '
          'paid service.',
      'பணம் ஈட்டும் நோக்கிலோ வணிக லாபம் பெறும் நோக்கிலோ படைப்பைப் '
          'பயன்படுத்துவது; பொருட்களை விற்பது, விளம்பரங்களை இயக்குவது அல்லது '
          'கட்டணச் சேவையை விளம்பரப்படுத்துவது போன்றவை.',
    ),
    example: LocalizedText(
      'Putting a CC BY-NC illustration on a paid course page is commercial use, '
          'even if the creator is a small charity.',
      'சிறிய தொண்டு நிறுவனமாக இருந்தாலும், CC BY-NC விளக்கப்படத்தைக் '
          'கட்டணப் பாடப் பக்கத்தில் வைப்பது வணிகப் பயன்பாடாகும்.',
    ),
    category: GlossaryCategory.licensing,
    relatedIds: ['noncommercial-use', 'license', 'creative-commons'],
    aliases: ['commercial', 'profit', 'business use'],
  ),
  GlossaryTerm(
    id: 'noncommercial-use',
    term: LocalizedText('NonCommercial use', 'வணிகமற்ற பயன்பாடு'),
    definition: LocalizedText(
      'Using a work without intending to make money or gain a commercial '
          'advantage. Licenses marked NC allow noncommercial use but not '
          'commercial use.',
      'பணம் ஈட்டும் அல்லது வணிக லாபம் பெறும் நோக்கம் இல்லாமல் படைப்பைப் '
          'பயன்படுத்துவது. NC எனக் குறிக்கப்பட்ட உரிமங்கள் வணிகமற்ற '
          'பயன்பாட்டை அனுமதிக்கின்றன; வணிகப் பயன்பாட்டை அல்ல.',
    ),
    example: LocalizedText(
      'A community group may share a CC BY-NC poster for a free workshop, but '
          'not sell it.',
      'ஒரு சமூகக் குழு CC BY-NC சுவரொட்டியை இலவசப் பயிலரங்கிற்குப் '
          'பகிரலாம்; ஆனால் அதை விற்கக் கூடாது.',
    ),
    category: GlossaryCategory.licensing,
    relatedIds: ['commercial-use', 'creative-commons', 'license'],
    aliases: ['noncommercial', 'nc', 'not for profit'],
  ),
  GlossaryTerm(
    id: 'share-alike',
    term: LocalizedText('ShareAlike', 'பங்களிப்பு உரிமம் (ShareAlike)'),
    definition: LocalizedText(
      'A Creative Commons condition that requires adaptations of a work to be '
          'released under the same or a compatible license. It keeps later '
          'versions open.',
      'படைப்பை மாற்றியமைத்து உருவாக்கும் புதிய படைப்புகள் அதே அல்லது ஒத்த '
          'உரிமத்தின் கீழ் வெளியிடப்பட வேண்டும் எனக் கோரும் கிரியேட்டிவ் '
          'காமன்ஸ் நிபந்தனை. பின்வரும் பதிப்புகளும் திறந்தநிலையில் இருக்க '
          'இது உதவுகிறது.',
    ),
    example: LocalizedText(
      'If you remix a CC BY-SA song, your new version must also be shared '
          'under CC BY-SA or a compatible license.',
      'CC BY-SA பாடலை நீங்கள் ரீமிக்ஸ் செய்தால், உங்கள் புதிய பதிப்பையும் '
          'CC BY-SA அல்லது ஒத்த உரிமத்தின் கீழ் பகிர வேண்டும்.',
    ),
    category: GlossaryCategory.licensing,
    relatedIds: ['derivative-work', 'creative-commons', 'license'],
    aliases: ['share alike', 'sa', 'same license'],
  ),
  GlossaryTerm(
    id: 'no-derivatives',
    term: LocalizedText(
      'NoDerivatives',
      'மாற்றியமைக்க விலக்கு (NoDerivatives)',
    ),
    definition: LocalizedText(
      'A Creative Commons condition that lets people copy and share a work '
          'only unchanged. Adaptations or remixes are not allowed.',
      'படைப்பை மாற்றாமல் அப்படியே நகலெடுத்துப் பகிர மட்டுமே அனுமதிக்கும் '
          'கிரியேட்டிவ் காமன்ஸ் நிபந்தனை. மாற்றியமைத்தலோ ரீமிக்ஸ் செய்வதோ '
          'அனுமதிக்கப்படாது.',
    ),
    example: LocalizedText(
      'A recording released under CC BY-ND can be shared in full with credit, '
          'but not remixed into a new song.',
      'CC BY-ND-யின் கீழ் வெளியிடப்பட்ட பதிவை நன்றி கூறி முழுமையாகப் '
          'பகிரலாம்; ஆனால் அதை ரீமிக்ஸ் செய்து புதிய பாடலாக மாற்றக் கூடாது.',
    ),
    category: GlossaryCategory.licensing,
    relatedIds: ['derivative-work', 'creative-commons', 'license'],
    aliases: ['no derivatives', 'nd', 'no adaptation'],
  ),
  GlossaryTerm(
    id: 'cc0',
    term: LocalizedText(
      'CC0 (public domain dedication)',
      'CC0 (பொது உரிமைக்கு அர்ப்பணிப்பு)',
    ),
    definition: LocalizedText(
      'A Creative Commons tool that lets a creator give up copyright and '
          'related rights as far as the law allows. CC0 works can be reused '
          'freely without asking for credit, though credit is still good '
          'practice.',
      'சட்டம் அனுமதிக்கும் அளவுக்கு உருவாக்குநர் தம் பதிப்புரிமையையும் '
          'தொடர்புடைய உரிமைகளையும் துறப்பதற்கு உதவும் கிரியேட்டிவ் காமன்ஸ் '
          'கருவி. CC0 படைப்புகளை நன்றி கேட்காமலேயே சுதந்திரமாக மீண்டும் '
          'பயன்படுத்தலாம்; எனினும் நன்றி கூறுவது நல்ல நடைமுறை.',
    ),
    example: LocalizedText(
      'A museum may publish high-quality images of old paintings under CC0 so '
          'anyone can reuse them for any purpose.',
      'ஒரு அருங்காட்சியகம் பழைய ஓவியங்களின் உயர்தரப் படங்களை CC0-வின் கீழ் '
          'வெளியிட்டால், யாரும் அவற்றை எந்த நோக்கத்திற்கும் மீண்டும் '
          'பயன்படுத்தலாம்.',
    ),
    category: GlossaryCategory.licensing,
    relatedIds: ['public-domain', 'creative-commons', 'license'],
    aliases: ['cc zero', 'public domain dedication', 'cc0 1.0'],
  ),
  GlossaryTerm(
    id: 'royalty',
    term: LocalizedText('Royalty', 'ராயல்டி (உரிமக் கட்டணம்)'),
    definition: LocalizedText(
      'A payment made to a copyright owner for permission to use or sell a '
          'work, often calculated as a percentage of sales or a fee per copy.',
      'படைப்பைப் பயன்படுத்தவோ விற்கவோ அனுமதிக்கும் பொருட்டு பதிப்புரிமை '
          'உரிமையாளருக்குச் செலுத்தப்படும் தொகை; பெரும்பாலும் விற்பனையின் '
          'சதவீதமாகவோ ஒரு நகலுக்கான கட்டணமாகவோ கணக்கிடப்படும்.',
    ),
    example: LocalizedText(
      'An author may receive a royalty each time a publisher sells a copy of '
          'that book.',
      'பதிப்பகம் அந்தப் புத்தகத்தின் ஒரு நகலை விற்கும் ஒவ்வொரு முறையும் '
          'ஆசிரியருக்கு ராயல்டி கிடைக்கலாம்.',
    ),
    category: GlossaryCategory.licensing,
    relatedIds: ['license', 'commercial-use', 'copyright-owner'],
    aliases: ['royalties', 'licensing fee', 'payment'],
  ),
  GlossaryTerm(
    id: 'orphan-work',
    term: LocalizedText('Orphan work', 'அனாதைப் படைப்பு'),
    definition: LocalizedText(
      'A protected work whose copyright owner cannot be found or contacted to '
          'ask for permission. Special rules may allow some uses, but using it '
          'without checking the law is risky.',
      'பதிப்புரிமை உரிமையாளரைக் கண்டுபிடிக்கவோ அனுமதி கேட்கத் தொடர்பு '
          'கொள்ளவோ முடியாத பாதுகாக்கப்பட்ட படைப்பு. சிறப்புச் சட்டங்கள் சில '
          'பயன்பாடுகளை அனுமதிக்கலாம்; ஆனால் சட்டத்தைச் சரிபார்க்காமல் '
          'பயன்படுத்துவது ஆபத்தானது.',
    ),
    example: LocalizedText(
      'An old photograph from a defunct newspaper archive may be an orphan work '
          'if no one can trace who owns the rights.',
      'செயலிழந்த செய்தித்தாள் காப்பகத்திலுள்ள பழைய புகைப்படம், உரிமையை யார் '
          'வைத்திருக்கிறார் எனக் கண்டறிய முடியாவிட்டால் அனாதைப் படைப்பாக '
          'இருக்கலாம்.',
    ),
    category: GlossaryCategory.usingAndSharing,
    relatedIds: ['copyright-term', 'public-domain', 'copyright-exception'],
    aliases: ['unknown owner', 'missing owner', 'unlocatable owner'],
  ),
  GlossaryTerm(
    id: 'notice-and-takedown',
    term: LocalizedText('Notice and takedown', 'அறிவிப்பும் நீக்கமும்'),
    definition: LocalizedText(
      'A process where a rights holder tells an online platform that content '
          'infringes copyright and asks for it to be removed. The platform '
          'usually removes or blocks the item while the uploader may respond.',
      'ஒரு உள்ளடக்கம் பதிப்புரிமையை மீறுகிறது என உரிமையாளர் இணையத் '
          'தளத்திற்குத் தெரிவித்து, அதை நீக்கக் கோரும் நடைமுறை. பொதுவாகத் '
          'தளம் அதை நீக்கும் அல்லது தடுக்கும்; பதிவேற்றியவர் பதிலளிக்க '
          'வாய்ப்புள்ளது.',
    ),
    example: LocalizedText(
      'A photographer sends a notice and takedown request when a shop uses that '
          'photo without permission.',
      'ஒரு கடை அனுமதியின்றிப் பயன்படுத்தும் தம் புகைப்படம் குறித்து '
          'புகைப்படக் கலைஞர் அறிவிப்பு மற்றும் நீக்கக் கோரிக்கையை அனுப்புகிறார்.',
    ),
    category: GlossaryCategory.usingAndSharing,
    relatedIds: ['infringement', 'copyright-exception', 'fair-use'],
    aliases: ['takedown', 'dmca', 'report infringement'],
  ),
  GlossaryTerm(
    id: 'berne-convention',
    term: LocalizedText('Berne Convention', 'பெர்ன் ஒப்பந்தம்'),
    definition: LocalizedText(
      'An international treaty that gives creators automatic copyright '
          'protection in member countries without registration or a copyright '
          'notice. It also sets minimum rights and common rules for how long '
          'protection lasts.',
      'பதிவு அல்லது பதிப்புரிமை அறிவிப்பு இல்லாமலேயே உறுப்பு நாடுகளில் '
          'உருவாக்குநர்களுக்குத் தானாகவே பதிப்புரிமைப் பாதுகாப்பை வழங்கும் '
          'சர்வதேச ஒப்பந்தம். குறைந்தபட்ச உரிமைகளையும் பாதுகாப்புக் '
          'காலத்திற்கான பொதுவான விதிகளையும் இது நிர்ணயிக்கிறது.',
    ),
    example: LocalizedText(
      'Because India and many other countries are Berne Convention members, a '
          'book first published in one member country is protected in the '
          'others without separate registration.',
      'இந்தியா உட்படப் பல நாடுகள் பெர்ன் ஒப்பந்தத்தின் உறுப்பினர்களாக '
          'இருப்பதால், ஒரு உறுப்பு நாட்டில் முதன்முதலில் வெளியிடப்பட்ட '
          'புத்தகம் மற்ற உறுப்பு நாடுகளிலும் தனியாகப் பதிவு செய்யாமலேயே '
          'பாதுகாக்கப்படும்.',
    ),
    category: GlossaryCategory.fundamentals,
    relatedIds: ['copyright', 'copyright-term', 'copyright-notice'],
    aliases: ['berne', 'international copyright treaty', 'wipo'],
  ),
];

/// All glossary terms in English and Tamil, including the twelve essentials
/// from the copyright basics guide plus additional legal and licensing terms.
final List<GlossaryTerm> kGlossaryTerms = [
  for (final CopyrightTerm term in kCopyrightTerms)
    GlossaryTerm(
      id: term.id,
      term: term.term,
      definition: term.definition,
      example: term.example,
      category: _legacyMeta[term.id]!.category,
      relatedIds: _legacyMeta[term.id]!.relatedIds,
      aliases: _legacyMeta[term.id]!.aliases,
    ),
  ..._extraGlossaryTerms,
];

GlossaryTerm? findGlossaryTermById(String id) {
  for (final term in kGlossaryTerms) {
    if (term.id == id) return term;
  }
  return null;
}
