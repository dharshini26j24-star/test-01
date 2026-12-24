import '../models/assessment.dart';
import '../models/learning.dart';

/// Modules 1–3: Copyright Basics, Fair Use and Creative Commons.
const List<LearningModule> kLearningModulesPartOne = [
  LearningModule(
    id: LearningModuleId.copyrightBasics,
    topic: AssessmentTopic.copyrightBasics,
    title: LocalizedText('Copyright Basics', 'பதிப்புரிமை அடிப்படைகள்'),
    description: LocalizedText(
      'What copyright protects, how it starts and when you need permission.',
      'பதிப்புரிமை எதைப் பாதுகாக்கிறது, எப்படித் தொடங்குகிறது, எப்போது அனுமதி தேவை என்பதை அறிக.',
    ),
    lessons: [
      Lesson(
        id: 'copyright-what-it-protects',
        title: LocalizedText(
          'What Copyright Protects',
          'பதிப்புரிமை எதைப் பாதுகாக்கிறது',
        ),
        summary: LocalizedText(
          'Learn which creations copyright covers, what it does not protect, '
              'and how protection begins.',
          'பதிப்புரிமை எந்தப் படைப்புகளைப் பாதுகாக்கிறது, எதைப் பாதுகாக்கவில்லை, '
              'பாதுகாப்பு எப்படித் தொடங்குகிறது என்பதை அறியுங்கள்.',
        ),
        minutes: 6,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Original expression, not ideas',
              'கருத்துகள் அல்ல, தனித்துவமான வெளிப்பாடு',
            ),
            paragraphs: [
              LocalizedText(
                'Copyright protects the way an idea is expressed — the words in '
                    'a book, the melody and lyrics of a song, a photograph, a '
                    'painting, a film or the code behind software. It does not '
                    'protect the idea, fact, method or style itself. Anyone may '
                    'write about the same topic or use the same technique as long '
                    'as they do not copy the protected expression.',
                'பதிப்புரிமை என்பது ஒரு கருத்து வெளிப்படும் விதத்தைப் பாதுகாக்கிறது — '
                    'ஒரு புத்தகத்தின் வார்த்தைகள், ஒரு பாடலின் இசையும் வரிகளும், ஒரு '
                    'புகைப்படம், ஓவியம், திரைப்படம் அல்லது மென்பொருளின் குறியீடு. ஆனால் '
                    'கருத்து, உண்மை, முறை அல்லது பாணியை அது பாதுகாக்கவில்லை. '
                    'பாதுகாக்கப்பட்ட வெளிப்பாட்டை நகலெடுக்காத வரை, யாரும் அதே தலைப்பில் '
                    'எழுதலாம் அல்லது அதே தொழில்நுட்பத்தைப் பயன்படுத்தலாம்.',
              ),
              LocalizedText(
                'Protection begins automatically when an original work is created '
                    'and fixed in a tangible form, such as a saved file, a '
                    'recording or a printed page. Registration, a copyright notice '
                    'or the © symbol can help prove ownership, but none of them is '
                    'required for copyright to exist.',
                'ஒரு தனித்துவமான படைப்பு உருவாக்கப்பட்டு, கோப்பு, பதிவு அல்லது அச்சிட்ட '
                    'பக்கம் போன்ற உறுதியான வடிவத்தில் சேமிக்கப்பட்டவுடன் பாதுகாப்பு '
                    'தானாகவே தொடங்குகிறது. பதிவு செய்வது, பதிப்புரிமை அறிவிப்பு அல்லது '
                    '© குறியீடு உரிமையை நிரூபிக்க உதவலாம்; ஆனால் பதிப்புரிமை இருக்க அவை '
                    'எதுவும் கட்டாயம் இல்லை.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'How long copyright lasts',
              'பதிப்புரிமை எவ்வளவு காலம் நீடிக்கும்',
            ),
            paragraphs: [
              LocalizedText(
                'Copyright gives creators a bundle of exclusive rights: to '
                    'reproduce, distribute, perform, display and adapt their work. '
                    'These rights usually last for the creator’s lifetime plus '
                    'several decades — often 70 years after death in many countries '
                    '— and the exact term depends on the law where protection is '
                    'claimed.',
                'பதிப்புரிமை உருவாக்குநருக்கு பல தனிச்சிறப்பு உரிமைகளை வழங்குகிறது: '
                    'படைப்பை நகலெடுத்தல், விநியோகித்தல், நிகழ்த்துதல், காட்சிப்படுத்துதல் '
                    'மற்றும் மாற்றியமைத்தல். இந்த உரிமைகள் பொதுவாக உருவாக்குநரின் வாழ்நாள் '
                    'முழுவதும், அதன் பின் பல பத்தாண்டுகளும் நீடிக்கும் — பல நாடுகளில் '
                    'இறந்த பிறகு 70 ஆண்டுகள் வரை — சரியான காலம் எந்த நாட்டுச் சட்டத்தின் '
                    'கீழ் உரிமை கோரப்படுகிறது என்பதைப் பொறுத்தது.',
              ),
              LocalizedText(
                'Works with several authors, films, sound recordings and works '
                    'made for an employer can follow different rules. When the '
                    'term ends, the work enters the public domain and anyone may '
                    'use it freely.',
                'பல ஆசிரியர்களைக் கொண்ட படைப்புகள், திரைப்படங்கள், ஒலிப்பதிவுகள் மற்றும் '
                    'வேலைக்கு உரியவரால் உருவாக்கப்பட்ட படைப்புகளுக்கு வேறு விதிகள் '
                    'பொருந்தலாம். காலம் முடிந்ததும், படைப்பு பொது உரிமைக்கு வந்து, '
                    'யாரும் அதைச் சுதந்திரமாகப் பயன்படுத்தலாம்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'What copyright does not cover',
              'பதிப்புரிமை எதை உள்ளடக்காது',
            ),
            paragraphs: [
              LocalizedText(
                'Facts, news, common phrases and blank forms are generally not '
                    'protected. Names, logos and brand designs may be protected by '
                    'trademark law, while useful inventions may be covered by '
                    'patents. These are separate areas of intellectual property.',
                'உண்மைகள், செய்திகள், பொதுவான சொற்றொடர்கள் மற்றும் வெற்று படிவங்கள் '
                    'பொதுவாகப் பாதுகாக்கப்படுவதில்லை. பெயர்கள், சின்னங்கள் மற்றும் '
                    'பிராண்ட் வடிவமைப்புகள் வணிகச் சின்னச் சட்டத்தால் பாதுகாக்கப்படலாம்; '
                    'பயனுள்ள கண்டுபிடிப்புகள் காப்புரிமைச் சட்டத்தின் கீழ் வரலாம். இவை '
                    'அறிவுசார் சொத்தின் தனித்தனி பிரிவுகள்.',
              ),
              LocalizedText(
                'A work can also contain parts owned by different people: a film '
                    'combines the screenplay, music, performances and footage. When '
                    'you reuse a work, check every layer you actually use, not '
                    'just the final file.',
                'ஒரு படைப்பில் வெவ்வேறு நபர்களுக்குச் சொந்தமான பகுதிகள் இருக்கலாம்: ஒரு '
                    'திரைப்படத்தில் திரைக்கதை, இசை, நடிப்பு மற்றும் படப்பிடிப்பு ஆகியவை '
                    'இணைகின்றன. ஒரு படைப்பை மீண்டும் பயன்படுத்தும்போது, இறுதிக் கோப்பை '
                    'மட்டுமல்ல, நீங்கள் உண்மையில் பயன்படுத்தும் ஒவ்வொரு அடுக்கையும் '
                    'சரிபார்க்கவும்.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'Two photographers shoot the same historic building from the same angle. '
              'Each owns the copyright in their own photograph, even though the '
              'building itself is not theirs to control.',
          'இரண்டு புகைப்படக் கலைஞர்கள் ஒரே வரலாற்று கட்டிடத்தை ஒரே கோணத்தில் '
              'படம்பிடிக்கிறார்கள். கட்டிடத்தின் மீது அவர்களுக்கு உரிமை இல்லாவிட்டாலும், '
              'ஒவ்வொருவரும் தம் புகைப்படத்தின் பதிப்புரிமையைத் தனித்தனியாகக் '
              'கொண்டுள்ளனர்.',
        ),
        takeaways: [
          LocalizedText(
            'Copyright protects original expression fixed in a tangible form.',
            'உறுதியான வடிவில் சேமிக்கப்பட்ட தனித்துவமான வெளிப்பாட்டை பதிப்புரிமை '
                'பாதுகாக்கிறது.',
          ),
          LocalizedText(
            'Ideas, facts and styles are free for anyone to use.',
            'கருத்துகள், உண்மைகள் மற்றும் பாணிகள் யாரும் பயன்படுத்த சுதந்திரமானவை.',
          ),
          LocalizedText(
            'Protection is automatic, but duration and rules vary by country.',
            'பாதுகாப்பு தானாகவே கிடைக்கிறது; ஆனால் காலமும் விதிகளும் நாட்டுக்கு நாடு '
                'மாறும்.',
          ),
        ],
      ),
      Lesson(
        id: 'copyright-permission-and-exceptions',
        title: LocalizedText(
          'Permission, Licences and Exceptions',
          'அனுமதி, உரிமங்கள் மற்றும் விதிவிலக்குகள்',
        ),
        summary: LocalizedText(
          'Understand when you need permission to use someone else’s work and '
              'when the law already allows limited use.',
          'பிறரின் படைப்பைப் பயன்படுத்த எப்போது அனுமதி தேவை, எப்போது சட்டம் '
              'வரையறுக்கப்பட்ட பயன்பாட்டை அனுமதிக்கிறது என்பதைப் புரிந்து கொள்ளுங்கள்.',
        ),
        minutes: 6,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Permission and licences',
              'அனுமதி மற்றும் உரிமங்கள்',
            ),
            paragraphs: [
              LocalizedText(
                'If you want to copy, share, perform or adapt a protected work and '
                    'no exception applies, you need permission from the copyright '
                    'owner. Permission can be a written licence, a paid stock '
                    'licence, a Creative Commons licence or a clear message that '
                    'states what you may do.',
                'பாதுகாக்கப்பட்ட படைப்பை நகலெடுக்க, பகிர, நிகழ்த்த அல்லது மாற்றியமைக்க '
                    'விரும்பி, எந்த விதிவிலக்கும் பொருந்தவில்லை என்றால், பதிப்புரிமை '
                    'உரிமையாளரிடம் அனுமதி பெற வேண்டும். அனுமதி என்பது எழுத்துப் பூர்வ '
                    'உரிமம், கட்டண பட உரிமம், கிரியேட்டிவ் காமன்ஸ் உரிமம் அல்லது நீங்கள் '
                    'என்ன செய்யலாம் என்பதைத் தெளிவாகக் கூறும் செய்தியாக இருக்கலாம்.',
              ),
              LocalizedText(
                'A licence can be narrow or broad: it may cover one image for one '
                    'project, or allow worldwide reuse under certain conditions. '
                    'Keep a record of the permission and follow its limits, such as '
                    'time, format or attribution requirements.',
                'ஒரு உரிமம் குறுகியதாகவோ விரிவானதாகவோ இருக்கலாம்: ஒரு திட்டத்திற்கான ஒரு '
                    'படத்திற்கு மட்டும் இருக்கலாம், அல்லது சில நிபந்தனைகளுடன் '
                    'உலகளாவிய மீள் பயன்பாட்டை அனுமதிக்கலாம். அனுமதியின் பதிவை '
                    'வைத்துக்கொண்டு, காலம், வடிவம் அல்லது நன்றி கூறுதல் போன்ற அதன் '
                    'வரம்புகளைப் பின்பற்றுங்கள்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Exceptions and limitations',
              'விதிவிலக்குகள் மற்றும் வரம்புகள்',
            ),
            paragraphs: [
              LocalizedText(
                'Copyright law also includes exceptions that allow limited use '
                    'without permission — for example fair use or fair dealing, '
                    'classroom teaching, criticism, review, parody and quoting from '
                    'a work. These exceptions are narrower than many people expect '
                    'and differ from country to country.',
                'அனுமதி இல்லாமல் வரையறுக்கப்பட்ட பயன்பாட்டை அனுமதிக்கும் விதிவிலக்குகளும் '
                    'பதிப்புரிமைச் சட்டத்தில் உள்ளன — எடுத்துக்காட்டாக நியாயமான '
                    'பயன்பாடு அல்லது நியாயமான கையாளுகை, வகுப்பறை கற்பித்தல், விமர்சனம், '
                    'மதிப்பாய்வு, நகைச்சுவைப் பகடி மற்றும் மேற்கோள் காட்டுதல். இந்த '
                    'விதிவிலக்குகள் பலர் எதிர்பார்ப்பதை விடக் குறுகியவை; நாடுகளுக்கு '
                    'இடையே வேறுபடும்.',
              ),
              LocalizedText(
                'Giving credit is important, but credit alone is not a legal '
                    'permission. A short quotation may be allowed as an exception; '
                    'posting a full film or song with a credit is usually '
                    'infringement.',
                'நன்றி கூறுவது முக்கியம்; ஆனால் நன்றி கூறுவது மட்டுமே சட்ட அனுமதி அல்ல. '
                    'சிறு மேற்கோள் விதிவிலக்காக அனுமதிக்கப்படலாம்; முழு திரைப்படத்தையோ '
                    'பாடலையோ நன்றி கூறி பதிவேற்றுவது பொதுவாகப் பதிப்புரிமை '
                    'மீறலாகும்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'A practical checklist',
              'நடைமுறை சரிபார்ப்புப் பட்டியல்',
            ),
            paragraphs: [
              LocalizedText(
                'Before using a work, ask: Is it still protected? Is there an '
                    'exception that clearly applies? Is there a licence that covers '
                    'my use? If the answer is uncertain, look for an openly '
                    'licensed or public domain alternative, or ask the owner.',
                'ஒரு படைப்பைப் பயன்படுத்தும் முன் கேளுங்கள்: இது இன்னும் '
                    'பாதுகாக்கப்படுகிறதா? தெளிவாகப் பொருந்தும் விதிவிலக்கு ஏதேனும் '
                    'உள்ளதா? என் பயன்பாட்டை உள்ளடக்கும் உரிமம் உள்ளதா? பதில் உறுதியாக '
                    'இல்லையென்றால், திறந்த உரிமம் அல்லது பொது உரிமை மாற்றைத் தேடுங்கள், '
                    'அல்லது உரிமையாளரிடம் கேளுங்கள்.',
              ),
              LocalizedText(
                'Keep track of where each asset came from, the licence terms and '
                    'any changes you make. Good records protect your project and '
                    'make it easy to credit creators accurately.',
                'ஒவ்வொரு கோப்பும் எங்கிருந்து வந்தது, உரிமத்தின் நிபந்தனைகள் மற்றும் '
                    'நீங்கள் செய்த மாற்றங்களைப் பதிவு செய்யுங்கள். நல்ல பதிவுகள் உங்கள் '
                    'திட்டத்தைப் பாதுகாக்கும், உருவாக்குநர்களுக்கு துல்லியமாக நன்றி '
                    'கூற எளிதாக்கும்.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'A teacher may quote a few lines from a novel during a lesson, but '
              'uploading the whole audiobook to a class website is normally not '
              'covered by a teaching exception.',
          'ஒரு ஆசிரியர் பாடத்தின் போது நாவலிலிருந்து சில வரிகளை மேற்கோள் காட்டலாம்; '
              'ஆனால் முழு ஒலிப்புத்தகத்தையும் வகுப்பு இணையதளத்தில் பதிவேற்றுவது '
              'பொதுவாக கற்பித்தல் விதிவிலக்கில் வராது.',
        ),
        takeaways: [
          LocalizedText(
            'Use a licence or permission when no exception clearly applies.',
            'தெளிவான விதிவிலக்கு இல்லாதபோது உரிமம் அல்லது அனுமதியைப் பயன்படுத்துங்கள்.',
          ),
          LocalizedText(
            'Credit does not replace permission.',
            'நன்றி கூறுவது அனுமதிக்கு மாற்றல்ல.',
          ),
          LocalizedText(
            'Keep records of sources, licences and changes.',
            'மூலங்கள், உரிமங்கள் மற்றும் மாற்றங்களைப் பதிவு செய்யுங்கள்.',
          ),
        ],
      ),
    ],
  ),
  LearningModule(
    id: LearningModuleId.fairUse,
    topic: AssessmentTopic.fairUse,
    title: LocalizedText(
      'Fair Use and Fair Dealing',
      'நியாயமான பயன்பாடு மற்றும் நியாயமான கையாளுகை',
    ),
    description: LocalizedText(
      'Understand the four fair use factors and how to judge risk in real '
          'situations.',
      'நான்கு நியாயமான பயன்பாட்டு காரணிகள் மற்றும் நடைமுறை சூழல்களில் ஆபத்தை எப்படி '
          'மதிப்பிடுவது என்பதைப் புரிந்து கொள்ளுங்கள்.',
    ),
    lessons: [
      Lesson(
        id: 'fair-use-four-factors',
        title: LocalizedText(
          'The Four Fair Use Factors',
          'நியாயமான பயன்பாட்டின் நான்கு காரணிகள்',
        ),
        summary: LocalizedText(
          'See how purpose, the nature of the work, the amount used and market '
              'impact work together.',
          'நோக்கம், படைப்பின் தன்மை, பயன்படுத்திய அளவு மற்றும் சந்ததிப்பொருள் தாக்கம் '
              'எப்படி இணைந்து செயல்படுகின்றன என்பதைப் பாருங்கள்.',
        ),
        minutes: 7,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Purpose and character of the use',
              'பயன்பாட்டின் நோக்கம் மற்றும் தன்மை',
            ),
            paragraphs: [
              LocalizedText(
                'The first factor asks why and how you are using the work. '
                    'Non-profit teaching, research, criticism, commentary and news '
                    'reporting are looked on more favourably than commercial '
                    'copying. A use is stronger when it is transformative — when '
                    'you add new meaning or expression instead of simply replacing '
                    'the original.',
                'முதல் காரணி, படைப்பை ஏன், எப்படிப் பயன்படுத்துகிறீர்கள் என்பதைக் '
                    'கேட்கிறது. லாப நோக்கமற்ற கற்பித்தல், ஆராய்ச்சி, விமர்சனம், விளக்கம் '
                    'மற்றும் செய்தி அறிக்கை ஆகியவை வணிக நகலெடுப்பை விட சாதகமாகப் '
                    'பார்க்கப்படுகின்றன. அசலை மாற்றுவதற்குப் பதிலாக புதிய பொருள் அல்லது '
                    'வெளிப்பாட்டைச் சேர்க்கும்போது, அந்தப் பயன்பாடு மாற்றமளிக்கும் '
                    'தன்மை கொண்டதாக வலுவாகிறது.',
              ),
              LocalizedText(
                'Using a work for education does not automatically make it fair. '
                    'Charging fees, using a work for promotion or copying it merely '
                    'because it is convenient can weaken this factor.',
                'கல்விக்காகப் பயன்படுத்துவது மட்டுமே அதை நியாயமான பயன்பாடாக '
                    'மாற்றிவிடாது. கட்டணம் வசூலிப்பது, விளம்பரத்திற்குப் பயன்படுத்துவது '
                    'அல்லது வசதி என்பதற்காக மட்டும் நகலெடுப்பது இந்தக் காரணியைப் '
                    'பலவீனப்படுத்தலாம்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Nature of the protected work',
              'பாதுகாக்கப்பட்ட படைப்பின் தன்மை',
            ),
            paragraphs: [
              LocalizedText(
                'The second factor considers the work itself. Factual works such '
                    'as news reports, encyclopaedias and reference books receive '
                    'thinner protection than creative works such as novels, songs, '
                    'films and photographs, because facts should remain available '
                    'to everyone.',
                'இரண்டாவது காரணி படைப்பையே பரிசீலிக்கிறது. செய்தி அறிக்கைகள், '
                    'கலைக்களஞ்சியங்கள் மற்றும் மேற்கோள் நூல்கள் போன்ற உண்மைச் சார்ந்த '
                    'படைப்புகளுக்குக் கிடைக்கும் பாதுகாப்பு, நாவல்கள், பாடல்கள், '
                    'திரைப்படங்கள் மற்றும் புகைப்படங்கள் போன்ற படைப்பாற்றல் '
                    'படைப்புகளை விடக் குறைவு; ஏனெனில் உண்மைகள் அனைவருக்கும் கிடைக்க '
                    'வேண்டும்.',
              ),
              LocalizedText(
                'Unpublished works — private letters, drafts or family recordings '
                    '— are treated with special care. Using material the creator '
                    'never chose to make public is much harder to justify.',
                'வெளியிடப்படாத படைப்புகள் — தனிப்பட்ட கடிதங்கள், வரைவுகள் அல்லது '
                    'குடும்பப் பதிவுகள் — சிறப்புக் கவனத்துடன் கருதப்படுகின்றன. '
                    'உருவாக்குநர் வெளியிடத் தேர்ந்தெடுக்காத பொருளைப் பயன்படுத்துவதை '
                    'நியாயப்படுத்துவது மிகவும் கடினம்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Amount used and effect on the market',
              'பயன்படுத்திய அளவு மற்றும் சந்ததிப்பொருள் தாக்கம்',
            ),
            paragraphs: [
              LocalizedText(
                'The third factor looks at both the quantity and the quality of '
                    'what you take. A few lines that capture the heart of a song '
                    'or the key twist of a story can weigh more heavily than a '
                    'longer passage that adds little.',
                'மூன்றாவது காரணி நீங்கள் எடுக்கும் பகுதியின் அளவு மற்றும் தரம் ஆகிய '
                    'இரண்டையும் பார்க்கிறது. ஒரு பாடலின் உயிர்நாடியையோ கதையின் முக்கிய '
                    'திருப்பத்தையோ உள்ளடக்கும் சில வரிகள், சிறிய பகுதியை மட்டும் '
                    'சேர்க்கும் நீண்ட பகுதியை விட அதிக எடை கொள்ளலாம்.',
              ),
              LocalizedText(
                'The fourth factor asks whether your use harms the original’s '
                    'current or potential market, including licensing income. If '
                    'your copy could replace a sale, a rental, a ticket or a '
                    'licence, fair use is unlikely to protect you.',
                'நான்காவது காரணி, உங்கள் பயன்பாடு அசலின் தற்போதைய அல்லது எதிர்கால '
                    'சந்தையை, உரிமக் கட்டண வருமானம் உட்பட, பாதிக்கிறதா என்று '
                    'கேட்கிறது. உங்கள் நகல் ஒரு விற்பனை, வாடகை, நுழைவுச்சீட்டு அல்லது '
                    'உரிமத்திற்கு மாற்றாக அமையுமானால், நியாயமான பயன்பாடு உங்களைப் '
                    'பாதுகாக்க வாய்ப்பில்லை.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'Quoting a paragraph from a textbook in a review is usually easier to '
              'defend than scanning and sharing the whole chapter so students can '
              'skip buying the book.',
          'ஒரு மதிப்பாய்வில் பாடநூலின் ஒரு பத்தியை மேற்கோள் காட்டுவது, மாணவர்கள் '
              'புத்தகம் வாங்காமல் தவிர்க்க முழு அத்தியாயத்தையும் ஸ்கேன் செய்து '
              'பகிர்வதை விட பொதுவாக எளிதில் நியாயப்படுத்தலாம்.',
        ),
        takeaways: [
          LocalizedText(
            'Fair use is decided case by case using four factors together.',
            'நான்கு காரணிகளையும் சேர்த்து, ஒவ்வொரு சூழலையும் தனித்தனியாக மதிப்பிட்டு '
                'நியாயமான பயன்பாடு தீர்மானிக்கப்படுகிறது.',
          ),
          LocalizedText(
            'Transformative, limited use of factual works is easier to justify.',
            'உண்மைப் படைப்புகளை மாற்றியமைத்து குறைந்த அளவில் பயன்படுத்துவது எளிதில் '
                'நியாயப்படுத்தலாம்.',
          ),
          LocalizedText(
            'If the use replaces a sale or licence, it probably is not fair use.',
            'பயன்பாடு ஒரு விற்பனை அல்லது உரிமத்திற்கு மாற்றாக இருந்தால், அது '
                'நியாயமான பயன்பாடாக இருக்க வாய்ப்பில்லை.',
          ),
        ],
      ),
      Lesson(
        id: 'fair-use-in-practice',
        title: LocalizedText(
          'Fair Use in Practice',
          'நடைமுறையில் நியாயமான பயன்பாடு',
        ),
        summary: LocalizedText(
          'Apply the factors to quotations, reviews, teaching and online video, '
              'and learn when to ask for permission.',
          'மேற்கோள்கள், மதிப்பாய்வுகள், கற்பித்தல் மற்றும் இணைய வீடியோக்களுக்கு '
              'காரணிகளைப் பயன்படுத்தி, எப்போது அனுமதி கேட்பது என்பதை அறியுங்கள்.',
        ),
        minutes: 6,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Uses that often qualify',
              'பெரும்பாலும் தகுதி பெறும் பயன்பாடுகள்',
            ),
            paragraphs: [
              LocalizedText(
                'Courts have often accepted short quotations in scholarly writing, '
                    'criticism of a work with small illustrative excerpts, news '
                    'reporting and parody that comments on the original. Adding '
                    'genuine analysis, context or humour makes a use more '
                    'transformative.',
                'அறிவியல் எழுத்தில் சிறு மேற்கோள்கள், படைப்பை விமர்சிக்கும் போது சிறிய '
                    'விளக்கப் பகுதிகள், செய்தி அறிக்கை மற்றும் அசலைப் பற்றி கருத்து '
                    'தெரிவிக்கும் நகைச்சுவைப் பகடி ஆகியவற்றை நீதிமன்றங்கள் பெரும்பாலும் '
                    'ஏற்றுக்கொண்டுள்ளன. உண்மையான பகுப்பாய்வு, சூழல் அல்லது '
                    'நகைச்சுவையைச் சேர்ப்பது பயன்பாட்டை மேலும் மாற்றமளிக்கும் '
                    'தன்மையுடையதாக ஆக்குகிறது.',
              ),
              LocalizedText(
                'Using a diagram in a lesson, quoting a few lines of poetry in an '
                    'essay or showing a clip while reviewing a film can be '
                    'reasonable when the amount is limited and the purpose is '
                    'clear. The key is that the original is the subject of your '
                    'work, not a substitute for it.',
                'பாடத்தில் ஒரு படத்தைப் பயன்படுத்துவது, கட்டுரையில் சில கவிதை வரிகளை '
                    'மேற்கோள் காட்டுவது அல்லது திரைப்படத்தை மதிப்பாய்வு செய்யும்போது ஒரு '
                    'குறுகிய காட்சியைக் காட்டுவது, அளவு வரையறுக்கப்பட்டு நோக்கம் '
                    'தெளிவாக இருந்தால் நியாயமாக இருக்கலாம். முக்கிய விஷயம், அசல் '
                    'உங்கள் படைப்பின் பொருளாக இருக்க வேண்டுமே தவிர அதற்கு மாற்றாக '
                    'இருக்கக் கூடாது.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Where fair use often fails',
              'நியாயமான பயன்பாடு பெரும்பாலும் தோற்கும் இடங்கள்',
            ),
            paragraphs: [
              LocalizedText(
                'Fair use rarely covers using an entire creative work, such as a '
                    'full song, film, novel or professional photograph, without '
                    'permission. It is also weak when the copy is used for '
                    'decoration, to attract views or to avoid paying for a licence.',
                'ஒரு முழுப் பாடல், திரைப்படம், நாவல் அல்லது தொழில்முறை புகைப்படம் '
                    'போன்ற முழு படைப்பாற்றல் படைப்பையும் அனுமதியின்றி '
                    'பயன்படுத்துவதை நியாயமான பயன்பாடு அரிதாகவே உள்ளடக்கும். நகல் '
                    'அலங்காரத்திற்காக, பார்வைகளை ஈர்க்க அல்லது உரிமக் கட்டணத்தைத் '
                    'தவிர்க்கப் பயன்படுத்தப்படும்போதும் அது பலவீனமாகிறது.',
              ),
              LocalizedText(
                'The rules also differ around the world. The United States has '
                    'the four-factor fair use doctrine; many other countries use '
                    'fair dealing or specific exceptions for quotation, education '
                    'and private study, which may be narrower or more precise.',
                'விதிகள் உலகம் முழுவதும் வேறுபடுகின்றன. அமெரிக்காவில் நான்கு காரணிகள் '
                    'கொண்ட நியாயமான பயன்பாடு கோட்பாடு உள்ளது; பல நாடுகளில் நியாயமான '
                    'கையாளுகை அல்லது மேற்கோள், கல்வி, தனிப்பட்ட படிப்புக்கான குறிப்பிட்ட '
                    'விதிவிலக்குகள் உள்ளன; அவை மேலும் குறுகியதாகவோ துல்லியமாகவோ '
                    'இருக்கலாம்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Deciding and documenting',
              'முடிவெடுத்து பதிவு செய்தல்',
            ),
            paragraphs: [
              LocalizedText(
                'Before relying on fair use, write down which factors favour you '
                    'and which do not. Consider whether you can use a shorter '
                    'excerpt, link to the original, choose an openly licensed '
                    'alternative or ask for permission.',
                'நியாயமான பயன்பாட்டை நம்புவதற்கு முன், எந்தக் காரணிகள் உங்களுக்கு '
                    'ஆதரவாக உள்ளன, எவை இல்லை என்பதை எழுதி வையுங்கள். சுருக்கமான '
                    'பகுதியைப் பயன்படுத்தலாமா, அசலுக்கு இணைப்பு வழங்கலாமா, திறந்த '
                    'உரிமம் கொண்ட மாற்றைத் தேர்வு செய்யலாமா அல்லது அனுமதி கேட்கலாமா '
                    'என்று யோசியுங்கள்.',
              ),
              LocalizedText(
                'Keep your notes with the project file. If a complaint later '
                    'arises, showing that you considered the factors in good faith '
                    'is far better than having no record at all.',
                'உங்கள் குறிப்புகளை திட்டக் கோப்புடன் சேர்த்து வைத்திருங்கள். '
                    'பின்னாளில் புகார் வந்தால், காரணிகளை நேர்மையாகப் பரிசீலித்தீர்கள் '
                    'என்பதைக் காட்டுவது, எந்தப் பதிவும் இல்லாததை விட மிகச் சிறந்தது.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'A video essay that plays ten seconds of a film while analysing its '
              'camera work is stronger than a reaction video that shows the whole '
              'scene with no commentary.',
          'ஒரு திரைப்படத்தின் படப்பிடிப்பு நுட்பத்தை பகுப்பாய்வு செய்யும்போது பத்து '
              'வினாடிகள் மட்டும் காட்டும் கட்டுரை வீடியோ, எந்த விளக்கமும் இல்லாமல் '
              'முழு காட்சியையும் காட்டும் எதிர்வினை வீடியோவை விட வலுவானது.',
        ),
        takeaways: [
          LocalizedText(
            'Limited quotation with genuine commentary is easier to defend.',
            'உண்மையான விளக்கத்துடன் கூடிய வரையறுக்கப்பட்ட மேற்கோள் எளிதில் '
                'நியாயப்படுத்தலாம்.',
          ),
          LocalizedText(
            'Never assume a whole creative work is fair use just for education.',
            'கல்வி என்பதற்காக மட்டும் முழு படைப்பாற்றல் படைப்பையும் நியாயமான பயன்பாடு '
                'என்று ஒருபோதும் கருத வேண்டாம்.',
          ),
          LocalizedText(
            'Document your reasoning and prefer licensed alternatives when unsure.',
            'உங்கள் காரணத்தைப் பதிவு செய்யுங்கள்; உறுதியில்லாதபோது உரிமம் பெற்ற '
                'மாற்றுகளுக்கு முன்னுரிமை கொடுங்கள்.',
          ),
        ],
      ),
    ],
  ),
  LearningModule(
    id: LearningModuleId.creativeCommons,
    topic: AssessmentTopic.creativeCommons,
    title: LocalizedText(
      'Creative Commons Licenses',
      'கிரியேட்டிவ் காமன்ஸ் உரிமங்கள்',
    ),
    description: LocalizedText(
      'Explore the CC building blocks and learn how to choose a licence and '
          'reuse CC works correctly.',
      'கிரியேட்டிவ் காமன்ஸின் அடிப்படைக் கூறுகளை அறிந்து, உரிமத்தை எப்படித் தேர்வு '
          'செய்வது, CC படைப்புகளை எப்படி சரியாக மீண்டும் பயன்படுத்துவது '
          'என்பதைக் கற்றுக்கொள்ளுங்கள்.',
    ),
    lessons: [
      Lesson(
        id: 'cc-license-building-blocks',
        title: LocalizedText(
          'The CC License Building Blocks',
          'CC உரிமங்களின் அடிப்படைக் கூறுகள்',
        ),
        summary: LocalizedText(
          'Decode BY, NC, ND and SA, the six main licences, CC0 and the Public '
              'Domain Mark.',
          'BY, NC, ND, SA, ஆறு முக்கிய உரிமங்கள், CC0 மற்றும் பொது உரிமைக் குறி '
              'ஆகியவற்றைப் புரிந்து கொள்ளுங்கள்.',
        ),
        minutes: 6,
        sections: [
          LessonSection(
            heading: LocalizedText('The four conditions', 'நான்கு நிபந்தனைகள்'),
            paragraphs: [
              LocalizedText(
                'Creative Commons licences are built from four conditions. BY '
                    '(Attribution) requires credit to the creator. NC '
                    '(NonCommercial) limits use to non-commercial purposes. ND '
                    '(NoDerivatives) allows sharing only unchanged copies. SA '
                    '(ShareAlike) requires adaptations to carry the same licence.',
                'கிரியேட்டிவ் காமன்ஸ் உரிமங்கள் நான்கு நிபந்தனைகளால் ஆனவை. BY (நன்றி) '
                    'உருவாக்குநருக்கு நன்றி கூற வேண்டும். NC (வணிகமற்றது) வணிக '
                    'நோக்கமற்ற பயன்பாட்டுக்கு மட்டும் வரம்பிடுகிறது. ND '
                    '(மாற்றியமைக்கக்கூடாது) மாற்றமில்லாத நகல்களை மட்டும் பகிர '
                    'அனுமதிக்கிறது. SA (அதே உரிமத்தில் பகிர்) மாற்றியமைப்புகளும் அதே '
                    'உரிமத்தில் இருக்க வேண்டும்.',
              ),
              LocalizedText(
                'These conditions are combined into six main licences: CC BY, '
                    'CC BY-SA, CC BY-ND, CC BY-NC, CC BY-NC-SA and CC BY-NC-ND. '
                    'Every one of them requires attribution, and each tells users '
                    'exactly what else they must respect.',
                'இந்த நிபந்தனைகள் இணைந்து ஆறு முக்கிய உரிமங்களை உருவாக்குகின்றன: CC BY, '
                    'CC BY-SA, CC BY-ND, CC BY-NC, CC BY-NC-SA மற்றும் CC BY-NC-ND. '
                    'இவை அனைத்தும் நன்றி கூற வேண்டும்; மேலும் ஒவ்வொன்றும் பயனர்கள் '
                    'என்ன மற்ற விதிகளைப் பின்பற்ற வேண்டும் என்பதைத் தெளிவாகக் '
                    'கூறுகிறது.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'What each licence allows',
              'ஒவ்வொரு உரிமமும் எதை அனுமதிக்கிறது',
            ),
            paragraphs: [
              LocalizedText(
                'CC BY is the most open of the licence family: others may copy, '
                    'share and adapt the work, including commercially, as long as '
                    'they credit the creator. Adding SA keeps adaptations open '
                    'under the same terms, while adding NC blocks commercial use.',
                'உரிமக் குடும்பத்தில் CC BY மிகவும் திறந்ததாகும்: உருவாக்குநருக்கு நன்றி '
                    'கூறும் வரை, மற்றவர்கள் படைப்பை நகலெடுக்கலாம், பகிரலாம், வணிக '
                    'ரீதியாக உட்பட மாற்றியமைக்கலாம். SA சேர்ந்தால் மாற்றியமைப்புகளும் '
                    'அதே நிபந்தனைகளில் திறந்ததாக இருக்க வேண்டும்; NC சேர்ந்தால் வணிக '
                    'பயன்பாடு தடைப்படும்.',
              ),
              LocalizedText(
                'ND licences allow sharing but not sharing adaptations. A work '
                    'under BY-NC-ND can be reposted unchanged for non-commercial '
                    'purposes with credit, but cannot be remixed or used in a '
                    'commercial product.',
                'ND உரிமங்கள் பகிர்வை அனுமதிக்கின்றன; ஆனால் மாற்றியமைப்புகளைப் பகிர '
                    'அனுமதிக்கவில்லை. BY-NC-ND உரிமத்தின் கீழ் உள்ள படைப்பை '
                    'மாற்றமில்லாமல், வணிகமற்ற நோக்கத்திற்கு, நன்றி கூறி மீண்டும் '
                    'பதிவேற்றலாம்; ஆனால் மறுகலவை செய்யவோ வணிகப் பொருளில் '
                    'பயன்படுத்தவோ முடியாது.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'CC0, the Public Domain Mark and versions',
              'CC0, பொது உரிமைக் குறி மற்றும் பதிப்புகள்',
            ),
            paragraphs: [
              LocalizedText(
                'CC0 is a public domain dedication: the creator gives up copyright '
                    'to the extent the law allows, so you can use the work without '
                    'conditions. The Public Domain Mark is different — it is a '
                    'label for works that are already free of copyright worldwide, '
                    'not a licence.',
                'CC0 என்பது பொது உரிமைக்கான அர்ப்பணிப்பு: சட்டம் அனுமதிக்கும் '
                    'அளவுக்கு உருவாக்குநர் பதிப்புரிமையைத் துறக்கிறார்; எனவே நீங்கள் '
                    'நிபந்தனைகள் இல்லாமல் படைப்பைப் பயன்படுத்தலாம். பொது உரிமைக் குறி '
                    '(Public Domain Mark) வேறுபட்டது — அது ஏற்கனவே உலகளவில் '
                    'பதிப்புரிமை இல்லாத படைப்புகளுக்கான அடையாளம், உரிமம் அல்ல.',
              ),
              LocalizedText(
                'CC licences have versions; version 4.0 is the current '
                    'international standard and covers database rights in many '
                    'countries. Older versions such as 2.0, 2.5 and 3.0 may have '
                    'slightly different rules, so note the version shown on the '
                    'work.',
                'CC உரிமங்களுக்கு பதிப்புகள் உள்ளன; 4.0 பதிப்பு தற்போதைய சர்வதேச '
                    'தரமாகும்; பல நாடுகளில் தரவுத்தள உரிமைகளையும் அது உள்ளடக்குகிறது. '
                    '2.0, 2.5, 3.0 போன்ற பழைய பதிப்புகளுக்கு சற்று வேறுபட்ட விதிகள் '
                    'இருக்கலாம்; எனவே படைப்பில் காட்டப்பட்ட பதிப்பைக் கவனத்தில் '
                    'கொள்ளுங்கள்.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'A photo labelled CC BY-NC 4.0 may be used in a free community '
              'newsletter with credit, but not on merchandise you sell.',
          'CC BY-NC 4.0 எனக் குறிக்கப்பட்ட புகைப்படத்தை நன்றி கூறி இலவச சமூக '
              'செய்திமடலில் பயன்படுத்தலாம்; ஆனால் நீங்கள் விற்கும் பொருட்களில் '
              'பயன்படுத்த முடியாது.',
        ),
        takeaways: [
          LocalizedText(
            'BY, NC, ND and SA are mixed and matched to form six main CC '
                'licences.',
            'BY, NC, ND, SA ஆகியவை இணைந்து ஆறு முக்கிய CC உரிமங்களை உருவாக்குகின்றன.',
          ),
          LocalizedText(
            'Every CC licence requires attribution; ND also forbids sharing '
                'adaptations.',
            'எல்லா CC உரிமங்களுக்கும் நன்றி கூறுதல் அவசியம்; ND மாற்றியமைப்புகளைப் '
                'பகிரவும் தடை செய்கிறது.',
          ),
          LocalizedText(
            'CC0 is a copyright waiver, while the Public Domain Mark labels '
                'already-free works.',
            'CC0 என்பது பதிப்புரிமை துறப்பு; பொது உரிமைக் குறி ஏற்கனவே '
                'சுதந்திரமான படைப்புகளைக் குறிக்கிறது.',
          ),
        ],
      ),
      Lesson(
        id: 'cc-choosing-and-reusing',
        title: LocalizedText(
          'Choosing and Reusing CC Works',
          'CC படைப்புகளைத் தேர்ந்தெடுத்து மீண்டும் பயன்படுத்துதல்',
        ),
        summary: LocalizedText(
          'Pick the right licence for your own work and reuse CC content without '
              'breaking its conditions.',
          'உங்கள் படைப்பிற்கு சரியான உரிமத்தைத் தேர்வு செய்து, CC உள்ளடக்கத்தை அதன் '
              'நிபந்தனைகளை மீறாமல் மீண்டும் பயன்படுத்துங்கள்.',
        ),
        minutes: 6,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Choosing a licence for your work',
              'உங்கள் படைப்பிற்கு உரிமம் தேர்வு செய்தல்',
            ),
            paragraphs: [
              LocalizedText(
                'Start with your goal. If you want maximum sharing, choose CC BY '
                    'or CC0. If you want adaptations to stay open, add SA. If you '
                    'want to prevent commercial use, add NC; if you do not want '
                    'adaptations at all, add ND.',
                'உங்கள் இலக்கில் தொடங்குங்கள். அதிகபட்ச பகிர்வை விரும்பினால் CC BY '
                    'அல்லது CC0 தேர்வு செய்யுங்கள். மாற்றியமைப்புகளும் திறந்ததாக '
                    'இருக்க வேண்டுமெனில் SA சேர்க்கவும். வணிக பயன்பாட்டைத் தடுக்க '
                    'விரும்பினால் NC சேர்க்கவும்; மாற்றியமைப்புகளை அனுமதிக்க விரும்பவில்லை '
                    'என்றால் ND சேர்க்கவும்.',
              ),
              LocalizedText(
                'Remember that a CC licence cannot be revoked once granted. You '
                    'may stop distributing your work or offer it under a '
                    'different licence later, but copies already shared under the '
                    'original licence remain under those terms.',
                'வழங்கப்பட்ட CC உரிமத்தை மீண்டும் திரும்பப் பெற முடியாது என்பதை '
                    'நினைவில் கொள்ளுங்கள். உங்கள் படைப்பை விநியோகிப்பதை நிறுத்தலாம் '
                    'அல்லது பின்னர் வேறு உரிமத்தில் வழங்கலாம்; ஆனால் முந்தைய உரிமத்தின் '
                    'கீழ் ஏற்கனவே பகிரப்பட்ட நகல்கள் அதே நிபந்தனைகளிலேயே இருக்கும்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Reusing a CC-licensed work',
              'CC உரிமம் பெற்ற படைப்பை மீண்டும் பயன்படுத்துதல்',
            ),
            paragraphs: [
              LocalizedText(
                'First check the exact licence and version, then follow every '
                    'condition. Give proper credit, link to the licence, indicate '
                    'whether you changed the work and do not add legal terms or '
                    'technological locks that stop others from using it as the '
                    'licence allows.',
                'முதலில் சரியான உரிமத்தையும் பதிப்பையும் சரிபார்க்கவும்; பின்னர் '
                    'ஒவ்வொரு நிபந்தனையையும் பின்பற்றவும். முறையாக நன்றி கூறி, '
                    'உரிமத்திற்கு இணைப்பு வழங்கி, படைப்பை மாற்றியிருந்தால் அதைக் '
                    'குறிப்பிடுங்கள்; உரிமம் அனுமதிக்கும் வகையில் மற்றவர்கள் '
                    'பயன்படுத்துவதைத் தடுக்கும் கூடுதல் சட்ட நிபந்தனைகளையோ '
                    'தொழில்நுட்பப் பூட்டுகளையோ சேர்க்க வேண்டாம்.',
              ),
              LocalizedText(
                'For SA works, license your adaptation under the same or a '
                    'compatible licence. For NC works, keep the whole use '
                    'non-commercial — a free download inside a paid course or '
                    'ad-supported app may still count as commercial.',
                'SA படைப்புகளுக்கு, உங்கள் மாற்றியமைப்பை அதே அல்லது பொருந்தக்கூடிய '
                    'உரிமத்தின் கீழ் வழங்குங்கள். NC படைப்புகளுக்கு, முழுப் பயன்பாட்டையும் '
                    'வணிகமற்றதாக வைத்திருங்கள் — கட்டண பாடத்திட்டத்திலோ விளம்பரம் '
                    'கொண்ட செயலியிலோ உள்ள இலவச பதிவிறக்கம் கூட வணிகமாகக் கருதப்படலாம்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Common mistakes to avoid',
              'தவிர்க்க வேண்டிய பொதுவான தவறுகள்',
            ),
            paragraphs: [
              LocalizedText(
                'Do not assume that a work found online is CC-licensed; look for '
                    'the licence on the original source. Search results, '
                    'aggregator sites and AI-generated labels can be wrong, and a '
                    'CC licence on one page does not cover every image on that '
                    'page.',
                'இணையத்தில் காணப்படும் படைப்பு CC உரிமம் பெற்றது என்று எண்ண வேண்டாம்; '
                    'அசல் மூலத்தில் உரிமத்தைப் பாருங்கள். தேடல் முடிவுகள், தொகுப்பு '
                    'தளங்கள் மற்றும் AI உருவாக்கிய குறிச்சொற்கள் தவறாக இருக்கலாம்; ஒரு '
                    'பக்கத்தில் உள்ள CC உரிமம் அந்தப் பக்கத்தின் எல்லாப் படங்களுக்கும் '
                    'பொருந்தாது.',
              ),
              LocalizedText(
                'Also check whether the uploader had the right to apply the '
                    'licence. If someone posts a commercial film as CC BY, that '
                    'label does not make your reuse lawful. When in doubt, contact '
                    'the uploader or choose a clearly sourced alternative.',
                'உரிமத்தை வழங்கியவருக்கு அந்த உரிமையைப் பயன்படுத்த உரிமை இருந்ததா '
                    'என்பதையும் சரிபார்க்கவும். ஒருவர் வணிகத் திரைப்படத்தை CC BY எனப் '
                    'பதிவேற்றியிருந்தால், அந்தக் குறிச்சொல் உங்கள் மீள் பயன்பாட்டை '
                    'சட்டப்பூர்வமாக்காது. சந்தேகம் இருந்தால், பதிவேற்றியவரைத் தொடர்பு '
                    'கொள்ளுங்கள் அல்லது தெளிவான மூலம் உள்ள மாற்றைத் தேர்வு '
                    'செய்யுங்கள்.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'A blogger adapts a CC BY-SA infographic into Tamil. The new graphic '
              'must credit the original creator, note that it was translated, link '
              'to the licence and be released under CC BY-SA.',
          'ஒரு வலைப்பதிவர் CC BY-SA வரைபடத்தை தமிழில் மாற்றியமைக்கிறார். புதிய '
              'வரைபடத்தில் அசல் உருவாக்குநருக்கு நன்றி கூறி, மொழிபெயர்த்ததைக் '
              'குறிப்பிட்டு, உரிமத்திற்கு இணைப்பு வழங்கி, அதை CC BY-SA-வின் கீழ் '
              'வெளியிட வேண்டும்.',
        ),
        takeaways: [
          LocalizedText(
            'Pick the CC licence that matches how you want your work reused.',
            'உங்கள் படைப்பை எவ்வாறு மீண்டும் பயன்படுத்த விரும்புகிறீர்களோ அதற்கேற்ற CC '
                'உரிமத்தைத் தேர்வு செய்யுங்கள்.',
          ),
          LocalizedText(
            'Follow the exact licence version, attribute properly and flag '
                'changes.',
            'சரியான உரிமப் பதிப்பைப் பின்பற்றி, முறையாக நன்றி கூறி, மாற்றங்களைக் '
                'குறிப்பிடுங்கள்.',
          ),
          LocalizedText(
            'Verify that the uploader actually had the right to apply the '
                'licence.',
            'உரிமம் வழங்கியவருக்கு அதற்கான உரிமை இருந்ததா என்பதை உறுதிப்படுத்துங்கள்.',
          ),
        ],
      ),
    ],
  ),
];
