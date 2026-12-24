import '../models/learning.dart';
import '../models/quiz.dart';

/// Six bundled practice quizzes, one for each learning module. Every question
/// has four options, one correct answer and a short explanation for instant
/// feedback.
const List<Quiz> kBundledQuizzes = [
  Quiz(
    id: 'copyright-basics',
    moduleId: LearningModuleId.copyrightBasics,
    title: LocalizedText('Copyright Basics', 'பதிப்புரிமை அடிப்படைகள்'),
    description: LocalizedText(
      'What copyright protects, how it starts and how long it lasts.',
      'பதிப்புரிமை எதைப் பாதுகாக்கிறது, எப்படித் தொடங்குகிறது, எவ்வளவு '
          'காலம் நீடிக்கிறது.',
    ),
    questions: [
      QuizQuestion(
        id: 'cb-q1',
        prompt: LocalizedText(
          'When does copyright usually start for an original work?',
          'ஒரு அசல் படைப்புக்குப் பதிப்புரிமை பொதுவாக எப்போது தொடங்குகிறது?',
        ),
        options: [
          LocalizedText(
            'Only after you register it with a government office',
            'அரசு அலுவலகத்தில் பதிவு செய்த பிறகு மட்டும்',
          ),
          LocalizedText(
            'Automatically when it is fixed in a tangible form',
            'உறுதியான வடிவில் சேமிக்கப்பட்டவுடன் தானாகவே',
          ),
          LocalizedText(
            'Only when it is published online',
            'இணையத்தில் வெளியிடப்பட்ட பிறகு மட்டும்',
          ),
          LocalizedText(
            'When you add a © symbol',
            '© குறியீட்டைச் சேர்த்த பிறகு',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Copyright arises automatically once original expression is recorded '
              'in a fixed form. Registration and © notices can help, but they '
              'are not required for protection.',
          'அசல் வெளிப்பாடு உறுதியான வடிவில் பதிவு செய்யப்பட்டவுடன் பதிப்புரிமை '
              'தானாகவே எழுகிறது. பதிவும் © அறிவிப்பும் உதவலாம்; ஆனால் '
              'பாதுகாப்புக்கு அவை கட்டாயமில்லை.',
        ),
      ),
      QuizQuestion(
        id: 'cb-q2',
        prompt: LocalizedText(
          'Which of these can copyright protect?',
          'இவற்றில் எதைப் பதிப்புரிமை பாதுகாக்க முடியும்?',
        ),
        options: [
          LocalizedText('The idea for a new app', 'புதிய செயலிக்கான கருத்து'),
          LocalizedText(
            'A factual list of train times',
            'ரயில்வே நேரங்களின் உண்மைப் பட்டியல்',
          ),
          LocalizedText(
            'The exact wording of a poem',
            'ஒரு கவிதையின் அச்சுச் சொற்கள்',
          ),
          LocalizedText('A basic dance move', 'ஒரு அடிப்படை நடன அசைவு'),
        ],
        correctIndex: 2,
        explanation: LocalizedText(
          'Copyright protects the way an idea is expressed, not the idea, facts '
              'or basic techniques themselves. The wording of the poem is an '
              'original expression.',
          'பதிப்புரிமை கருத்தையோ, உண்மைகளையோ, அடிப்படை முறைகளையோ அல்ல, '
              'கருத்து வெளிப்படும் விதத்தைப் பாதுகாக்கிறது. கவிதையின் '
              'சொற்கள் அசல் வெளிப்பாடாகும்.',
        ),
      ),
      QuizQuestion(
        id: 'cb-q3',
        prompt: LocalizedText(
          'A café plays a commercial music album in its dining area without a '
              'licence. What is the main issue?',
          'ஒரு கஃபே அனுமதியின்றி வணிக இசைத் தொகுப்பைத் தன் உணவுப் '
              'பகுதியில் ஒலிக்கிறது. முக்கியப் பிரச்சினை என்ன?',
        ),
        options: [
          LocalizedText(
            'Nothing — buying the CD covers public playing',
            'எதுவுமில்லை — குறுவட்டை வாங்கியிருந்தால் பொது ஒலிபரப்பு '
                'அனுமதி கிடைத்துவிடும்',
          ),
          LocalizedText(
            'It is copyright infringement because public performance needs '
                'permission',
            'இது பதிப்புரிமை மீறல்; ஏனெனில் பொது ஒலிபரப்புக்கு அனுமதி தேவை',
          ),
          LocalizedText(
            'It is always fair use because customers are buying food',
            'வாடிக்கையாளர்கள் உணவு வாங்குவதால் இது எப்போதும் நியாயமான '
                'பயனாட்சி',
          ),
          LocalizedText(
            'Copyright does not apply to music',
            'இசைக்குப் பதிப்புரிமை பொருந்தாது',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Playing music in public generally needs permission or a licence. '
              'Buying a CD does not give public performance rights, and '
              'commercial background music is rarely fair use.',
          'பொது இடத்தில் இசை ஒலிப்பதற்குப் பொதுவாக அனுமதியோ உரிமமோ தேவை. '
              'குறுவட்டு வாங்குவது பொது ஒலிபரப்பு உரிமையைத் தராது; வணிக '
              'பின்னணி இசை அரிதாகவே நியாயமான பயனாட்சியாகும்.',
        ),
      ),
      QuizQuestion(
        id: 'cb-q4',
        prompt: LocalizedText(
          'Which statement about copyright duration is correct?',
          'பதிப்புரிமைக் காலம் பற்றிய எந்தக் கூற்று சரியானது?',
        ),
        options: [
          LocalizedText(
            'Copyright lasts forever in every country',
            'எல்லா நாடுகளிலும் பதிப்புரிமை நிரந்தரமாக நீடிக்கும்',
          ),
          LocalizedText(
            'Copyright never expires once a work is online',
            'படைப்பு இணையத்தில் வந்தவுடன் பதிப்புரிமை காலாவதியாகாது',
          ),
          LocalizedText(
            'In many countries it lasts the creator’s lifetime plus 70 years, '
                'but rules vary',
            'பல நாடுகளில் உருவாக்குநரின் வாழ்நாள் மற்றும் 70 ஆண்டுகள் '
                'நீடிக்கும்; ஆனால் விதிகள் மாறுபடும்',
          ),
          LocalizedText(
            'Copyright lasts exactly 10 years everywhere',
            'எல்லா இடங்களிலும் பதிப்புரிமை சரியாக 10 ஆண்டுகள் மட்டுமே',
          ),
        ],
        correctIndex: 2,
        explanation: LocalizedText(
          'The term depends on the country and the type of work. Lifetime plus '
              '70 years is common, after which the work enters the public '
              'domain.',
          'காலம் நாட்டையும் படைப்பின் வகையையும் பொறுத்தது. “வாழ்நாள் + 70 '
              'ஆண்டுகள்” பொதுவான விதி; அதன் பின் படைப்பு பொது உரிமைக்கு வரும்.',
        ),
      ),
    ],
  ),
  Quiz(
    id: 'fair-use',
    moduleId: LearningModuleId.fairUse,
    title: LocalizedText(
      'Fair Use and Fair Dealing',
      'நியாயமான பயனாட்சி மற்றும் கையாளுகை',
    ),
    description: LocalizedText(
      'How to judge whether a limited use of someone else’s work is fair.',
      'மற்றவரின் படைப்பைக் குறுகிய அளவில் பயன்படுத்துவது நியாயமா என '
          'எப்படி மதிப்பிடுவது.',
    ),
    questions: [
      QuizQuestion(
        id: 'fu-q1',
        prompt: LocalizedText(
          'Which situation is the best example of a fair use or fair dealing '
              'purpose?',
          'நியாயமான பயனாட்சி அல்லது கையாளுகை நோக்குக்கு சிறந்த எடுத்துக்காட்டு '
              'எது?',
        ),
        options: [
          LocalizedText(
            'Copying a textbook chapter to sell in your shop',
            'ஒரு பாடநூல் அத்தியாயத்தை நகலெடுத்து கடையில் விற்பது',
          ),
          LocalizedText(
            'Quoting a few lines of a poem in a book review',
            'நூல் விமர்சனத்தில் ஒரு கவிதையின் சில வரிகளை மேற்கோள் காட்டுவது',
          ),
          LocalizedText(
            'Uploading a full movie for free streaming',
            'முழுத் திரைப்படத்தையும் இலவசமாகப் பதிவேற்றுவது',
          ),
          LocalizedText(
            'Using a song in an advert without a licence',
            'உரிமமின்றி விளம்பரத்தில் பாடலைப் பயன்படுத்துவது',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Exceptions such as fair use and fair dealing are meant for purposes '
              'like criticism, review, news, teaching and research. Quoting a '
              'few lines in a review fits those purposes.',
          'நியாயமான பயனாட்சி, கையாளுகை போன்ற விதிவிலக்குகள் விமர்சனம், '
              'மீள்பார்வை, செய்தி, கற்பித்தல் மற்றும் ஆராய்ச்சி போன்ற '
              'நோக்கங்களுக்கானவை. விமர்சனத்தில் சில வரிகளை மேற்கோள் காட்டுவது '
              'அதற்குப் பொருந்தும்.',
        ),
      ),
      QuizQuestion(
        id: 'fu-q2',
        prompt: LocalizedText(
          'What should you consider when deciding whether a short quotation is '
              'fair?',
          'ஒரு குறுகிய மேற்கோள் நியாயமா என முடிவு செய்யும்போது எதைக் '
              'கருத்தில் கொள்ள வேண்டும்?',
        ),
        options: [
          LocalizedText(
            'Only whether the quote is less than 100 words',
            'மேற்கோள் 100 சொற்களுக்குள் உள்ளதா என்பதை மட்டும்',
          ),
          LocalizedText(
            'Only whether you found it online',
            'அதை இணையத்தில் கண்டீர்களா என்பதை மட்டும்',
          ),
          LocalizedText(
            'The purpose, how much you use and the effect on the original '
                'market',
            'நோக்கம், எவ்வளவு பயன்படுத்துகிறீர்கள் மற்றும் அசல் சந்தையில் '
                'அதன் விளைவு',
          ),
          LocalizedText(
            'Whether you gave credit — credit makes any use fair',
            'நன்றி கூறினீர்களா — நன்றி கூறினால் எந்தப் பயன்பாடும் நியாயம்',
          ),
        ],
        correctIndex: 2,
        explanation: LocalizedText(
          'Fair use looks at the purpose, the nature of the work, the amount '
              'used and the market effect. There is no fixed word limit, and '
              'credit alone does not make a use fair.',
          'நியாயமான பயனாட்சி நோக்கம், படைப்பின் தன்மை, பயன்படுத்திய அளவு '
              'மற்றும் சந்தை விளைவைக் கருதுகிறது. நிலையான சொல் வரம்பு இல்லை; '
              'நன்றி கூறுவது மட்டும் பயன்பாட்டை நியாயமாக்காது.',
        ),
      ),
      QuizQuestion(
        id: 'fu-q3',
        prompt: LocalizedText(
          'A teacher copies a worksheet for a one-off class activity. Which '
              'fact supports fair use or fair dealing the most?',
          'ஒரு ஆசிரியர் ஒருமுறை வகுப்புச் செயல்பாட்டுக்காக பணித்தாளை '
              'நகலெடுக்கிறார். எந்தத் தகவல் நியாயமான பயனாட்சியை அதிகம் '
              'ஆதரிக்கிறது?',
        ),
        options: [
          LocalizedText(
            'It is for non-profit teaching and only a small part is used',
            'இது லாப நோக்கமற்ற கற்பித்தலுக்கு; சிறிய பகுதி மட்டுமே '
                'பயன்படுத்தப்படுகிறது',
          ),
          LocalizedText(
            'The teacher plans to sell copies after class',
            'வகுப்புக்குப் பிறகு நகல்களை விற்க ஆசிரியர் திட்டமிட்டுள்ளார்',
          ),
          LocalizedText(
            'The whole workbook is copied for every class every year',
            'ஒவ்வொரு ஆண்டும் ஒவ்வொரு வகுப்புக்கும் முழுப் பணிப்புத்தகமும் '
                'நகலெடுக்கப்படுகிறது',
          ),
          LocalizedText(
            'The teacher credits the publisher',
            'ஆசிரியர் வெளியீட்டாளருக்கு நன்றி கூறுகிறார்',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'Non-profit teaching and using only a small part weigh in favour of '
              'fair use. Selling copies or repeatedly copying a whole workbook '
              'weighs strongly against it.',
          'லாப நோக்கமற்ற கற்பித்தலும் சிறிய பகுதி பயன்பாடும் நியாயமான '
              'பயனாட்சிக்கு ஆதரவாக இருக்கும். நகல்களை விற்பதோ முழுப் '
              'பணிப்புத்தகத்தைத் தொடர்ந்து நகலெடுப்பதோ அதற்கு எதிரானது.',
        ),
      ),
      QuizQuestion(
        id: 'fu-q4',
        prompt: LocalizedText(
          'A film reviewer includes a 20-second clip while criticising a scene. '
              'Why is this likely fair use?',
          'ஒரு திரைப்பட விமர்சகர் ஒரு காட்சியை விமர்சிக்கும்போது 20 வினாடி '
              'காட்சியைச் சேர்க்கிறார். இது ஏன் நியாயமான பயனாட்சியாக '
              'வாய்ப்புள்ளது?',
        ),
        options: [
          LocalizedText(
            'Because reviews are always exempt from copyright',
            'விமர்சனங்கள் எப்போதும் பதிப்புரிமையிலிருந்து விலக்கு என்று '
                'இருப்பதால்',
          ),
          LocalizedText(
            'Because it is transformative criticism using only a small part',
            'இது மாற்றமளிக்கும் விமர்சனம்; சிறிய பகுதியை மட்டுமே '
                'பயன்படுத்துகிறது',
          ),
          LocalizedText(
            'Because the clip is online',
            'அந்தக் காட்சி இணையத்தில் இருப்பதால்',
          ),
          LocalizedText(
            'Because the reviewer bought a ticket',
            'விமர்சகர் டிக்கெட் வாங்கியிருப்பதால்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Using a short clip to comment on and criticise the film is '
              'transformative and does not replace the original. Reviews are '
              'not automatically exempt, so context still matters.',
          'திரைப்படத்தைப் பற்றி விமர்சிக்க ஒரு சிறிய காட்சியைப் பயன்படுத்துவது '
              'மாற்றமளிக்கும்; அசலை மாற்றீடு செய்யாது. விமர்சனங்கள் தானாகவே '
              'விலக்கு அல்ல; எனவே சூழல் இன்னும் முக்கியம்.',
        ),
      ),
    ],
  ),
  Quiz(
    id: 'creative-commons',
    moduleId: LearningModuleId.creativeCommons,
    title: LocalizedText(
      'Creative Commons Licences',
      'கிரியேட்டிவ் காமன்ஸ் உரிமங்கள்',
    ),
    description: LocalizedText(
      'What BY, NC, ND and SA mean, and how the six licences differ.',
      'BY, NC, ND, SA என்றால் என்ன; ஆறு உரிமங்கள் எப்படி வேறுபடுகின்றன.',
    ),
    questions: [
      QuizQuestion(
        id: 'cc-q1',
        prompt: LocalizedText(
          'Which of the six main CC licences is the most open — allowing '
              'commercial use, adaptations and requiring only credit?',
          'ஆறு முக்கிய CC உரிமங்களில் மிகவும் திறந்தது எது — வணிகப் '
              'பயன்பாடு, மாற்றியமைப்பு அனுமதி, நன்றி மட்டுமே கோருவது?',
        ),
        options: [
          LocalizedText('CC BY', 'CC BY'),
          LocalizedText('CC BY-NC', 'CC BY-NC'),
          LocalizedText('CC BY-ND', 'CC BY-ND'),
          LocalizedText('CC BY-NC-ND', 'CC BY-NC-ND'),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'CC BY has only the Attribution condition. Others add NC '
              '(non-commercial) or ND (no derivatives), making them less open.',
          'CC BY-வில் நன்றி (Attribution) நிபந்தனை மட்டுமே. மற்றவை NC '
              '(வணிகமற்றது) அல்லது ND (மாற்றியமைக்கக்கூடாது) சேர்க்கின்றன; '
              'எனவே அவை குறைவான திறந்தவை.',
        ),
      ),
      QuizQuestion(
        id: 'cc-q2',
        prompt: LocalizedText(
          'What does the ND condition mean?',
          'ND நிபந்தனையின் பொருள் என்ன?',
        ),
        options: [
          LocalizedText('No credit required', 'நன்றி தேவையில்லை'),
          LocalizedText('No commercial use', 'வணிகப் பயன்பாடு கூடாது'),
          LocalizedText(
            'No sharing of adaptations',
            'மாற்றியமைப்புகளைப் பகிரக்கூடாது',
          ),
          LocalizedText(
            'No public domain works',
            'பொது உரிமைப் படைப்புகள் கூடாது',
          ),
        ],
        correctIndex: 2,
        explanation: LocalizedText(
          'ND stands for NoDerivatives: you may share unchanged copies with '
              'credit, but you may not share adaptations of the work.',
          'ND என்பது NoDerivatives: நன்றி கூறி மாற்றமில்லாத நகல்களைப் '
              'பகிரலாம்; ஆனால் படைப்பின் மாற்றியமைப்புகளைப் பகிர முடியாது.',
        ),
      ),
      QuizQuestion(
        id: 'cc-q3',
        prompt: LocalizedText(
          'An artist wants others to remix her work for non-commercial '
              'projects, and any remixes must use the same licence. Which '
              'licence fits?',
          'ஒரு கலைஞர் தம் படைப்பை மற்றவர்கள் வணிகமற்ற திட்டங்களுக்கு '
              'மறுகலவை செய்ய வேண்டும்; மறுகலவைகள் அதே உரிமத்தில் இருக்க '
              'வேண்டும். எந்த உரிமம் பொருந்தும்?',
        ),
        options: [
          LocalizedText('CC BY', 'CC BY'),
          LocalizedText('CC BY-SA', 'CC BY-SA'),
          LocalizedText('CC BY-NC-SA', 'CC BY-NC-SA'),
          LocalizedText('CC BY-ND', 'CC BY-ND'),
        ],
        correctIndex: 2,
        explanation: LocalizedText(
          'NC keeps uses non-commercial; SA requires adaptations to stay under '
              'the same licence. Together they give CC BY-NC-SA.',
          'NC வணிகமற்ற பயன்பாட்டை உறுதி செய்கிறது; SA மாற்றியமைப்புகள் அதே '
              'உரிமத்தில் இருக்க வேண்டும் எனக் கோருகிறது. இரண்டும் சேர்ந்து '
              'CC BY-NC-SA ஆகும்.',
        ),
      ),
      QuizQuestion(
        id: 'cc-q4',
        prompt: LocalizedText(
          'Why is CC0 different from the six CC licences?',
          'CC0 ஆறு CC உரிமங்களிலிருந்து ஏன் வேறுபடுகிறது?',
        ),
        options: [
          LocalizedText(
            'It is a public domain dedication, not a licence, so no credit is '
                'required',
            'இது உரிமம் அல்ல, பொது உரிமை அர்ப்பணிப்பு; எனவே நன்றி '
                'தேவையில்லை',
          ),
          LocalizedText(
            'It only allows non-commercial use',
            'இது வணிகமற்ற பயன்பாட்டை மட்டுமே அனுமதிக்கிறது',
          ),
          LocalizedText(
            'It requires ShareAlike',
            'இது ShareAlike-வைக் கோருகிறது',
          ),
          LocalizedText(
            'It lasts only one year',
            'இது ஒருமட்டும் ஒரு ஆண்டு மட்டுமே நீடிக்கிறது',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'CC0 lets a creator give up copyright as far as the law allows. It '
              'does not require credit, unlike every one of the six CC '
              'licences.',
          'CC0 சட்டம் அனுமதிக்கும் அளவுக்கு உருவாக்குநர் பதிப்புரிமையைத் '
              'துறக்க உதவுகிறது. ஆறு CC உரிமங்களைப் போலல்லாமல் அது நன்றி '
              'கூறக் கோருவதில்லை.',
        ),
      ),
    ],
  ),
  Quiz(
    id: 'attribution',
    moduleId: LearningModuleId.attribution,
    title: LocalizedText('Giving Credit', 'நன்றி கூறுதல்'),
    description: LocalizedText(
      'Use TASL — Title, Author, Source and License — to credit creators.',
      'தலைப்பு, ஆசிரியர், மூலம் மற்றும் உரிமம் (TASL) மூலம் உருவாக்குநர்களுக்கு '
          'நன்றி கூறுங்கள்.',
    ),
    questions: [
      QuizQuestion(
        id: 'at-q1',
        prompt: LocalizedText(
          'What does TASL stand for?',
          'TASL என்பதன் விரிவு என்ன?',
        ),
        options: [
          LocalizedText(
            'Title, Author, Source, License',
            'தலைப்பு, ஆசிரியர், மூலம், உரிமம்',
          ),
          LocalizedText(
            'Topic, Author, Site, Link',
            'தலைப்பு, ஆசிரியர், தளம், இணைப்பு',
          ),
          LocalizedText(
            'Title, Article, Summary, Law',
            'தலைப்பு, கட்டுரை, சுருக்கம், சட்டம்',
          ),
          LocalizedText(
            'Terms, Access, Sharing, Licence',
            'விதிமுறைகள், அணுகல், பகிர்வு, உரிமம்',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'TASL stands for Title, Author, Source and License — the four '
              'pieces of information that make an attribution complete.',
          'TASL என்பது தலைப்பு (Title), ஆசிரியர் (Author), மூலம் (Source) '
              'மற்றும் உரிமம் (License) — நன்றி உரையை முழுமையாக்கும் நான்கு '
              'தகவல்கள்.',
        ),
      ),
      QuizQuestion(
        id: 'at-q2',
        prompt: LocalizedText(
          'You use a CC BY photo. What must your credit include?',
          'CC BY புகைப்படத்தைப் பயன்படுத்துகிறீர்கள். உங்கள் நன்றி உரையில் '
              'என்ன இருக்க வேண்டும்?',
        ),
        options: [
          LocalizedText(
            'Only the photographer’s name',
            'புகைப்படக் கலைஞரின் பெயர் மட்டும்',
          ),
          LocalizedText(
            'Title, author, source and licence, plus any changes you made',
            'தலைப்பு, ஆசிரியர், மூலம், உரிமம் மற்றும் நீங்கள் செய்த '
                'மாற்றங்கள்',
          ),
          LocalizedText(
            'Just “Creative Commons”',
            '“கிரியேட்டிவ் காமன்ஸ்” என்று மட்டும்',
          ),
          LocalizedText('Only the website link', 'வலைத்தள இணைப்பு மட்டும்'),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'A complete CC BY credit gives the title, author, source and exact '
              'licence, and notes changes such as cropping or translating.',
          'முழுமையான CC BY நன்றி உரை தலைப்பு, ஆசிரியர், மூலம் மற்றும் சரியான '
              'உரிமத்தைத் தருகிறது; வெட்டியது அல்லது மொழிபெயர்த்தது போன்ற '
              'மாற்றங்களையும் குறிப்பிடுகிறது.',
        ),
      ),
      QuizQuestion(
        id: 'at-q3',
        prompt: LocalizedText(
          'What is the best Source element for a diagram you found on a blog?',
          'வலைப்பதிவில் கண்ட வரைபடத்திற்குச் சிறந்த மூலம் (Source) எது?',
        ),
        options: [
          LocalizedText(
            'A link to a search results page for the diagram',
            'வரைபடத்திற்கான தேடல் முடிவுப் பக்கத்திற்கு இணைப்பு',
          ),
          LocalizedText(
            'A link to the original blog post where the creator published it',
            'உருவாக்குநர் அதை வெளியிட்ட அசல் வலைப்பதிவுப் பதிவிற்கு இணைப்பு',
          ),
          LocalizedText(
            'A screenshot of the diagram without a link',
            'இணைப்பில்லாத வரைபடத்தின் ஸ்கிரீன்ஷாட்',
          ),
          LocalizedText(
            'The words “found online”',
            '“இணையத்தில் கிடைத்தது” என்ற சொற்கள்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'The source should take readers to the original page where the work '
              'and its licence are published, not to a search page or copy.',
          'மூலம் வாசகர்களை படைப்பும் அதன் உரிமமும் வெளியிடப்பட்ட அசல் '
              'பக்கத்திற்கு அழைத்துச் செல்ல வேண்டும்; தேடல் பக்கத்திற்கோ '
              'நகலுக்கோ அல்ல.',
        ),
      ),
      QuizQuestion(
        id: 'at-q4',
        prompt: LocalizedText(
          'You translate a CC BY-SA story into Tamil and post it. What should '
              'you do?',
          'CC BY-SA கதையைத் தமிழில் மொழிபெயர்த்து வெளியிடுகிறீர்கள். என்ன '
              'செய்ய வேண்டும்?',
        ),
        options: [
          LocalizedText(
            'Credit the original author and licence, say you translated it, and '
                'release your translation under CC BY-SA',
            'அசல் ஆசிரியருக்கும் உரிமத்திற்கும் நன்றி கூறி, மொழிபெயர்த்ததைக் '
                'குறிப்பிட்டு, உங்கள் மொழிபெயர்ப்பை CC BY-SA-வின் கீழ் '
                'வெளியிடுங்கள்',
          ),
          LocalizedText(
            'Credit yourself only because the translation is yours',
            'மொழிபெயர்ப்பு உங்களுடையது என்பதால் உங்களுக்கு மட்டும் நன்றி '
                'கூறுங்கள்',
          ),
          LocalizedText(
            'Use CC BY-NC-ND for your translation',
            'உங்கள் மொழிபெயர்ப்புக்கு CC BY-NC-ND-வைப் பயன்படுத்துங்கள்',
          ),
          LocalizedText(
            'Remove the original author’s name to avoid confusion',
            'குழப்பம் தவிர்க்க அசல் ஆசிரியரின் பெயரை நீக்குங்கள்',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'A translation is an adaptation, so ShareAlike requires the new '
              'version to use CC BY-SA. Credit the original, note the change '
              'and keep the same licence.',
          'மொழிபெயர்ப்பு ஒரு மாற்றியமைப்பு; எனவே ShareAlike புதிய பதிப்பு CC '
              'BY-SA-வைப் பயன்படுத்த வேண்டும். அசலை மதித்து, மாற்றத்தைக் '
              'குறிப்பிட்டு, அதே உரிமத்தைத் தொடருங்கள்.',
        ),
      ),
    ],
  ),
  Quiz(
    id: 'public-domain',
    moduleId: LearningModuleId.publicDomain,
    title: LocalizedText('Public Domain and CC0', 'பொது உரிமை மற்றும் CC0'),
    description: LocalizedText(
      'Free-to-use works, how copyright ends and what CC0 does.',
      'இலவசப் படைப்புகள், பதிப்புரிமை எப்படி முடிகிறது மற்றும் CC0 என்ன '
          'செய்கிறது.',
    ),
    questions: [
      QuizQuestion(
        id: 'pd-q1',
        prompt: LocalizedText(
          'What does it mean when a work is in the public domain?',
          'ஒரு படைப்பு பொது உரிமையில் உள்ளது என்றால் என்ன அர்த்தம்?',
        ),
        options: [
          LocalizedText(
            'It is free to use only for schools',
            'இது பள்ளிகளுக்கு மட்டுமே இலவசம்',
          ),
          LocalizedText(
            'Its copyright has expired, never applied, or was waived, so anyone '
                'may use it without permission',
            'பதிப்புரிமை முடிந்தது, ஒருபோதும் பொருந்தவில்லை அல்லது துறக்கப்பட்டது; '
                'எனவே யாரும் அனுமதியின்றிப் பயன்படுத்தலாம்',
          ),
          LocalizedText(
            'It is on a public website, so copyright does not apply',
            'இது பொது வலைத்தளத்தில் உள்ளது; எனவே பதிப்புரிமை பொருந்தாது',
          ),
          LocalizedText(
            'It can be used only if you give credit',
            'நன்றி கூறினால் மட்டுமே பயன்படுத்தலாம்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Public domain is a legal status: copyright has ended, never covered '
              'the work, or was given up. Anyone may use the work without '
              'permission.',
          'பொது உரிமை ஒரு சட்ட நிலை: பதிப்புரிமை முடிந்தது, படைப்பை '
              'ஒருபோதும் பாதுகாக்கவில்லை அல்லது துறக்கப்பட்டது. யாரும் '
              'அனுமதியின்றிப் பயன்படுத்தலாம்.',
        ),
      ),
      QuizQuestion(
        id: 'pd-q2',
        prompt: LocalizedText(
          'Which work is most likely in the public domain in many countries?',
          'பல நாடுகளில் எந்தப் படைப்பு பொது உரிமையில் இருப்பதற்கு அதிக '
              'வாய்ப்புள்ளது?',
        ),
        options: [
          LocalizedText(
            'A best-selling novel published last year',
            'கடந்த ஆண்டு வெளியான அதிக விற்பனையான நாவல்',
          ),
          LocalizedText(
            'A novel whose author died more than 70 years ago and whose term '
                'has expired',
            'ஆசிரியர் 70 ஆண்டுகளுக்கு முன் இறந்து, பதிப்புரிமைக் காலம் '
                'முடிந்த நாவல்',
          ),
          LocalizedText(
            'A modern translation of an ancient play',
            'பழங்கால நாடகத்தின் நவீன மொழிபெயர்ப்பு',
          ),
          LocalizedText(
            'A new photograph of an old painting',
            'பழைய ஓவியத்தின் புதிய புகைப்படம்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'When the copyright term expires, the work enters the public domain. '
              'New translations and photographs are separate works with their '
              'own copyright.',
          'பதிப்புரிமைக் காலம் முடிந்ததும் படைப்பு பொது உரிமைக்கு வரும். புதிய '
              'மொழிபெயர்ப்புகளும் புகைப்படங்களும் தனித் தனிப் படைப்புகள்; '
              'அவற்றுக்குச் சொந்த பதிப்புரிமை உண்டு.',
        ),
      ),
      QuizQuestion(
        id: 'pd-q3',
        prompt: LocalizedText('What is CC0?', 'CC0 என்றால் என்ன?'),
        options: [
          LocalizedText(
            'A voluntary public domain dedication that waives copyright as far '
                'as the law allows',
            'சட்டம் அனுமதிக்கும் அளவுக்குப் பதிப்புரிமையைத் துறக்கும் விருப்ப '
                'பொது உரிமை அர்ப்பணிப்பு',
          ),
          LocalizedText(
            'A licence that requires ShareAlike',
            'ShareAlike-வைக் கோரும் உரிமம்',
          ),
          LocalizedText(
            'A rule that only applies to government works',
            'அரசுப் படைப்புகளுக்கு மட்டும் பொருந்தும் விதி',
          ),
          LocalizedText(
            'A paid subscription for Creative Commons',
            'கிரியேட்டிவ் காமன்ஸிற்கான கட்டண சந்தா',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'CC0 is a public domain dedication, not a licence. Creators use it to '
              'give up copyright and related rights as far as the law allows.',
          'CC0 ஒரு உரிமம் அல்ல, பொது உரிமை அர்ப்பணிப்பு. சட்டம் அனுமதிக்கும் '
              'அளவுக்குப் பதிப்புரிமையையும் தொடர்புடைய உரிமைகளையும் துறக்க '
              'உருவாக்குநர்கள் இதைப் பயன்படுத்துகிறார்கள்.',
        ),
      ),
      QuizQuestion(
        id: 'pd-q4',
        prompt: LocalizedText(
          'A public domain novel includes a new introduction and cover design. '
              'What can the publisher claim copyright over?',
          'பொது உரிமையில் உள்ள நாவலின் புதிய பதிப்பில் புதிய முன்னுரையும் '
              'அட்டை வடிவமைப்பும் உள்ளன. வெளியீட்டாளர் எதற்குப் பதிப்புரிமை '
              'கோரலாம்?',
        ),
        options: [
          LocalizedText('The original novel’s text', 'அசல் நாவலின் உரை'),
          LocalizedText('Nothing in the book', 'புத்தகத்தில் எதற்கும் இல்லை'),
          LocalizedText(
            'The new introduction and cover design',
            'புதிய முன்னுரை மற்றும் அட்டை வடிவமைப்பு',
          ),
          LocalizedText('The original author’s name', 'அசல் ஆசிரியரின் பெயர்'),
        ],
        correctIndex: 2,
        explanation: LocalizedText(
          'New contributions such as an introduction or cover design can be '
              'protected, but copyright in the public domain novel itself '
              'stays expired.',
          'முன்னுரை அல்லது அட்டை வடிவமைப்பு போன்ற புதிய பங்களிப்புகள் '
              'பாதுகாக்கப்படலாம்; ஆனால் பொது உரிமையில் உள்ள நாவலின் '
              'பதிப்புரிமை முடிந்த நிலையிலேயே இருக்கும்.',
        ),
      ),
    ],
  ),
  Quiz(
    id: 'sharing-your-work',
    moduleId: LearningModuleId.sharingYourWork,
    title: LocalizedText('Sharing Your Own Work', 'உங்கள் படைப்பைப் பகிர்வது'),
    description: LocalizedText(
      'Choose a licence, check ownership and publish your work openly.',
      'உரிமத்தைத் தேர்ந்தெடுத்து, உரிமையைச் சரிபார்த்து, உங்கள் படைப்பைத் '
          'திறந்ததாக வெளியிடுங்கள்.',
    ),
    questions: [
      QuizQuestion(
        id: 'sh-q1',
        prompt: LocalizedText(
          'Before sharing your work under a CC licence, what should you check?',
          'CC உரிமத்தின் கீழ் உங்கள் படைப்பைப் பகிர்வதற்கு முன் என்ன '
              'சரிபார்க்க வேண்டும்?',
        ),
        options: [
          LocalizedText(
            'That you own the rights or have permission from everyone whose '
                'work is included',
            'உரிமை உங்களிடம் உள்ளதா அல்லது அதில் உள்ள அனைவரின் படைப்புகளுக்கும் '
                'அனுமதி உள்ளதா',
          ),
          LocalizedText(
            'That the work is already in the public domain',
            'படைப்பு ஏற்கனவே பொது உரிமையில் உள்ளதா',
          ),
          LocalizedText(
            'That you have registered it in every country',
            'எல்லா நாடுகளிலும் பதிவு செய்துள்ளீர்களா',
          ),
          LocalizedText(
            'Nothing — CC licences give you extra rights',
            'எதுவுமில்லை — CC உரிமங்கள் உங்களுக்குக் கூடுதல் உரிமை தருகின்றன',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'You can only license what you own or have permission to share. '
              'Check third-party music, images, fonts and people appearing in '
              'the work.',
          'உங்களுக்குச் சொந்தமான அல்லது பகிர அனுமதி உள்ள படைப்பையே உரிமமாக்க '
              'முடியும். பிறரின் இசை, படங்கள், எழுத்துருக்கள் மற்றும் '
              'படைப்பில் உள்ள மனிதர்களைச் சரிபாருங்கள்.',
        ),
      ),
      QuizQuestion(
        id: 'sh-q2',
        prompt: LocalizedText(
          'You want others to use your work commercially, but any adaptations '
              'must stay open under the same licence. Which licence fits?',
          'மற்றவர்கள் உங்கள் படைப்பை வணிக ரீதியாகப் பயன்படுத்த வேண்டும்; ஆனால் '
              'மாற்றியமைப்புகள் அதே உரிமத்தில் திறந்ததாக இருக்க வேண்டும். எந்த '
              'உரிமம் பொருந்தும்?',
        ),
        options: [
          LocalizedText('CC BY-ND', 'CC BY-ND'),
          LocalizedText('CC BY-SA', 'CC BY-SA'),
          LocalizedText('CC BY-NC', 'CC BY-NC'),
          LocalizedText('CC BY-NC-ND', 'CC BY-NC-ND'),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'CC BY-SA allows commercial use, adaptations and sharing, and '
              'requires any adaptation to use the same licence.',
          'CC BY-SA வணிகப் பயன்பாடு, மாற்றியமைப்பு மற்றும் பகிர்வை '
              'அனுமதிக்கிறது; மாற்றியமைப்பு அதே உரிமத்தில் இருக்க வேண்டும் எனக் '
              'கோருகிறது.',
        ),
      ),
      QuizQuestion(
        id: 'sh-q3',
        prompt: LocalizedText(
          'Where should you put the licence notice so people can find it?',
          'மக்கள் கண்டுபிடிக்கும் வகையில் உரிம அறிவிப்பை எங்கு வைக்க வேண்டும்?',
        ),
        options: [
          LocalizedText(
            'Only in a private message to friends',
            'நண்பர்களுக்கான தனிப்பட்ட செய்தியில் மட்டும்',
          ),
          LocalizedText(
            'Right next to the work or in its usual description, with a link to '
                'the licence',
            'படைப்பிற்கு அருகிலோ வழக்கமான விளக்கத்திலோ, உரிமத்திற்கான '
                'இணைப்புடன்',
          ),
          LocalizedText(
            'Hidden in the file metadata only',
            'கோப்பு மெட்டாடேட்டாவில் மட்டும் மறைத்து',
          ),
          LocalizedText(
            'Nowhere — CC licences apply automatically to everything you post',
            'எங்கும் இல்லை — பதிவிடும் எல்லாவற்றுக்கும் CC உரிமம் தானாகவே '
                'பொருந்தும்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Put the licence where people naturally look: beside the image, in '
              'the video description or on the page, with a link to the deed.',
          'மக்கள் இயல்பாகப் பார்க்கும் இடத்தில் உரிமத்தை வையுங்கள்: படத்திற்கு '
              'அருகில், வீடியோ விளக்கத்தில் அல்லது பக்கத்தில், உரிமப் '
              'பக்கத்திற்கான இணைப்புடன்.',
        ),
      ),
      QuizQuestion(
        id: 'sh-q4',
        prompt: LocalizedText(
          'You change your mind after releasing a work under CC BY. What can '
              'you do?',
          'ஒரு படைப்பை CC BY-வின் கீழ் வெளியிட்ட பிறகு மனதை மாற்றிக்கொள்கிறீர்கள். '
              'என்ன செய்யலாம்?',
        ),
        options: [
          LocalizedText(
            'Stop everyone from using the copies already shared under CC BY',
            'CC BY-வின் கீழ் ஏற்கனவே பகிரப்பட்ட நகல்களை யாரும் பயன்படுத்துவதைத் '
                'தடுக்கலாம்',
          ),
          LocalizedText(
            'Apply a more restrictive licence to future versions, but copies '
                'already released stay under CC BY',
            'வரும் பதிப்புகளுக்குக் கடுமையான உரிமத்தைப் பயன்படுத்தலாம்; ஆனால் '
                'ஏற்கனவே வெளியிடப்பட்ட நகல்கள் CC BY-விலேயே இருக்கும்',
          ),
          LocalizedText(
            'Delete the licence from old copies and make all reuse illegal',
            'பழைய நகல்களிலிருந்து உரிமத்தை நீக்கி, எல்லா மறுபயன்பாட்டையும் '
                'சட்டவிரோதமாக்கலாம்',
          ),
          LocalizedText(
            'Ask every user to sign a new contract',
            'ஒவ்வொரு பயனரையும் புதிய ஒப்பந்தத்தில் கையெழுத்திடச் சொல்லலாம்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'A CC licence cannot be revoked for copies already shared under it. '
              'You may choose a different licence for later versions.',
          'ஏற்கனவே பகிரப்பட்ட நகல்களுக்கான CC உரிமத்தைத் திரும்பப் பெற முடியாது. '
              'பின்வரும் பதிப்புகளுக்கு வேறு உரிமத்தைத் தேர்வு செய்யலாம்.',
        ),
      ),
    ],
  ),
];

/// Active quizzes shown to learners; the admin panel edits this list through
/// [ContentService].
final List<Quiz> kQuizzes = List<Quiz>.of(kBundledQuizzes);

/// Replaces the active quizzes.
void syncQuizContent(List<Quiz> quizzes) {
  kQuizzes
    ..clear()
    ..addAll(quizzes);
}

/// Restores the bundled practice quizzes.
void resetQuizContent() => syncQuizContent(kBundledQuizzes);
