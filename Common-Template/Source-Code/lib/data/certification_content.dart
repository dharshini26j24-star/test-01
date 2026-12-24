import '../models/certification.dart';
import '../models/learning.dart';

/// The three certification assessments, from easiest to final.
const List<CertificationAssessment> kCertificationAssessments = [
  CertificationAssessment(
    level: CertificationLevel.beginner,
    title: LocalizedText('Beginner certification', 'தொடக்கநிலைச் சான்றிதழ்'),
    tagline: LocalizedText(
      'Start with the essentials',
      'அடிப்படைகளுடன் தொடங்குங்கள்',
    ),
    description: LocalizedText(
      'Five friendly questions on copyright basics, the public domain and '
          'Creative Commons.',
      'பதிப்புரிமை அடிப்படைகள், பொது உரிமை மற்றும் கிரியேட்டிவ் காமன்ஸ் பற்றிய '
          'ஐந்து எளிய வினாக்கள்.',
    ),
    passScore: 4,
    questions: [
      CertificationQuestion(
        id: 'beg-q1',
        prompt: LocalizedText(
          'A photographer takes an original photo and posts it online. When '
              'does copyright protect the photo?',
          'ஒரு புகைப்படக் கலைஞர் அசல் புகைப்படம் எடுத்து இணையத்தில் '
              'பதிவிடுகிறார். அந்தப் புகைப்படத்தைப் பதிப்புரிமை எப்போது '
              'பாதுகாக்கிறது?',
        ),
        options: [
          LocalizedText(
            'Only after the photographer registers it with a government office',
            'கலைஞர் அரசு அலுவலகத்தில் பதிவு செய்த பிறகு மட்டும்',
          ),
          LocalizedText(
            'Automatically, as soon as it is created and saved in a fixed form',
            'உருவாக்கப்பட்டு உறுதியான வடிவில் சேமிக்கப்பட்டவுடன் தானாகவே',
          ),
          LocalizedText(
            'Only if it includes a © symbol',
            '© குறியீடு இருந்தால் மட்டும்',
          ),
          LocalizedText(
            'Only after someone pays to use it',
            'யாராவது பயன்படுத்தப் பணம் செலுத்திய பிறகு மட்டும்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Copyright arises automatically once an original work is fixed in a '
              'tangible form. Registration and © notices can help, but they '
              'are not required for protection.',
          'அசல் படைப்பு உறுதியான வடிவில் சேமிக்கப்பட்டவுடன் பதிப்புரிமை '
              'தானாகவே எழுகிறது. பதிவும் © அறிவிப்பும் உதவலாம்; அவை '
              'பாதுகாப்புக்குக் கட்டாயமில்லை.',
        ),
      ),
      CertificationQuestion(
        id: 'beg-q2',
        prompt: LocalizedText(
          'Which of these can copyright protect?',
          'இவற்றில் எதைப் பதிப்புரிமை பாதுகாக்க முடியும்?',
        ),
        options: [
          LocalizedText(
            'The idea for a new board game',
            'புதிய பலகை விளையாட்டுக்கான கருத்து',
          ),
          LocalizedText(
            'A factual list of train departure times',
            'ரயில்வே புறப்படும் நேரங்களின் உண்மைப் பட்டியல்',
          ),
          LocalizedText(
            'The original wording of a short story',
            'ஒரு சிறுகதையின் அசல் சொற்கள்',
          ),
          LocalizedText(
            'A basic cooking technique',
            'ஒரு அடிப்படை சமையல் முறை',
          ),
        ],
        correctIndex: 2,
        explanation: LocalizedText(
          'Copyright protects the way ideas are expressed, not ideas, facts or '
              'basic techniques. The wording of a story is original '
              'expression.',
          'பதிப்புரிமை கருத்துகளையோ, உண்மைகளையோ, அடிப்படை முறைகளையோ அல்ல, '
              'கருத்து வெளிப்படும் விதத்தைப் பாதுகாக்கிறது. கதையின் சொற்கள் '
              'அசல் வெளிப்பாடாகும்.',
        ),
      ),
      CertificationQuestion(
        id: 'beg-q3',
        prompt: LocalizedText(
          'A work is in the public domain. What does that mean?',
          'ஒரு படைப்பு பொது உரிமையில் உள்ளது என்றால் என்ன அர்த்தம்?',
        ),
        options: [
          LocalizedText(
            'Anyone may use it without permission because copyright expired, '
                'never applied or was waived',
            'பதிப்புரிமை முடிந்ததால், ஒருபோதும் பொருந்தாததால் அல்லது '
                'துறக்கப்பட்டதால், யாரும் அனுமதியின்றிப் பயன்படுத்தலாம்',
          ),
          LocalizedText(
            'It is free to use only in schools and libraries',
            'பள்ளிகள் மற்றும் நூலகங்களில் மட்டுமே இலவசம்',
          ),
          LocalizedText(
            'It is on a public website, so copyright no longer applies',
            'பொது வலைத்தளத்தில் இருப்பதால் பதிப்புரிமை இனி பொருந்தாது',
          ),
          LocalizedText(
            'Anyone may use it only if they give credit',
            'நன்றி கூறினால் மட்டுமே யாரும் பயன்படுத்தலாம்',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'Public domain is a legal status: copyright has ended, never covered '
              'the work, or was given up. Anyone may use the work without '
              'permission.',
          'பொது உரிமை ஒரு சட்ட நிலை: பதிப்புரிமை முடிந்தது, படைப்பை '
              'ஒருபோதும் பாதுகாக்கவில்லை அல்லது துறக்கப்பட்டது. யாரும் '
              'அனுமதியின்றிப் பயன்படுத்தலாம்.',
        ),
      ),
      CertificationQuestion(
        id: 'beg-q4',
        prompt: LocalizedText(
          'What does the BY condition in a Creative Commons licence require?',
          'கிரியேட்டிவ் காமன்ஸ் உரிமத்தில் உள்ள BY நிபந்தனை என்ன கோருகிறது?',
        ),
        options: [
          LocalizedText(
            'You must pay the creator a fee',
            'உருவாக்குநருக்குக் கட்டணம் செலுத்த வேண்டும்',
          ),
          LocalizedText(
            'You must credit the creator and note changes where required',
            'உருவாக்குநருக்கு நன்றி கூறி, தேவைப்படும் இடங்களில் மாற்றங்களைக் '
                'குறிப்பிட வேண்டும்',
          ),
          LocalizedText(
            'You must use the work only for non-commercial purposes',
            'படைப்பை வணிகமற்ற நோக்கங்களுக்கு மட்டுமே பயன்படுத்த வேண்டும்',
          ),
          LocalizedText(
            'You must share adaptations under the same licence',
            'மாற்றியமைப்புகளை அதே உரிமத்தில் பகிர வேண்டும்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'BY stands for Attribution: give appropriate credit, link to the '
              'licence and note if you made changes. NC, ND and SA are '
              'separate conditions.',
          'BY என்பது Attribution: பொருத்தமான நன்றி கூறி, உரிமத்திற்கு '
              'இணைப்பு வழங்கி, மாற்றம் செய்திருந்தால் அதைக் குறிப்பிடுங்கள். '
              'NC, ND மற்றும் SA தனி நிபந்தனைகள்.',
        ),
      ),
      CertificationQuestion(
        id: 'beg-q5',
        prompt: LocalizedText(
          'You find a CC0 photo you want to use in a school project. Do you '
              'have to credit the creator?',
          'பள்ளித் திட்டத்தில் பயன்படுத்த விரும்பும் CC0 புகைப்படம் '
              'கிடைக்கிறது. உருவாக்குநருக்கு நன்றி கூற வேண்டுமா?',
        ),
        options: [
          LocalizedText(
            'Yes — every CC0 work requires a full TASL credit',
            'ஆம் — எந்த CC0 படைப்புக்கும் முழுமையான TASL நன்றி கட்டாயம்',
          ),
          LocalizedText(
            'No — CC0 does not require credit, though crediting is good '
                'practice',
            'இல்லை — CC0 நன்றியைக் கோருவதில்லை; என்றாலும் நன்றி கூறுவது நல்ல '
                'பழக்கம்',
          ),
          LocalizedText(
            'Yes — but only if you change the photo',
            'ஆம் — புகைப்படத்தை மாற்றினால் மட்டும்',
          ),
          LocalizedText(
            'No — but you may use it only for non-commercial projects',
            'இல்லை — வணிகமற்ற திட்டங்களுக்கு மட்டுமே பயன்படுத்தலாம்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'CC0 is a public domain dedication. It does not require '
              'attribution, although crediting the source is still a helpful '
              'habit. CC0 works may also be used commercially.',
          'CC0 ஒரு பொது உரிமை அர்ப்பணிப்பு. அது நன்றி கூறக் கோருவதில்லை; '
              'என்றாலும் மூலத்தைக் குறிப்பிடுவது நல்ல பழக்கம். CC0 '
              'படைப்புகளை வணிக ரீதியாகவும் பயன்படுத்தலாம்.',
        ),
      ),
    ],
  ),
  CertificationAssessment(
    level: CertificationLevel.intermediate,
    title: LocalizedText('Intermediate certification', 'இடைநிலைச் சான்றிதழ்'),
    tagline: LocalizedText(
      'Apply the licences',
      'உரிமங்களைப் பயன்படுத்துங்கள்',
    ),
    description: LocalizedText(
      'Six applied questions on CC conditions, TASL credit and fair use.',
      'CC நிபந்தனைகள், TASL நன்றி உரை மற்றும் நியாயமான பயனாட்சி பற்றிய ஆறு '
          'பயன்பாட்டு வினாக்கள்.',
    ),
    passScore: 5,
    questions: [
      CertificationQuestion(
        id: 'int-q1',
        prompt: LocalizedText(
          'Which statement describes the ND (NoDerivatives) condition?',
          'ND (NoDerivatives) நிபந்தனையை விவரிக்கும் கூற்று எது?',
        ),
        options: [
          LocalizedText(
            'You may share unchanged copies with credit, but you may not share '
                'adaptations',
            'நன்றி கூறி மாற்றமில்லாத நகல்களைப் பகிரலாம்; ஆனால் '
                'மாற்றியமைப்புகளைப் பகிர முடியாது',
          ),
          LocalizedText(
            'You may adapt the work freely as long as you give credit',
            'நன்றி கூறும் வரை படைப்பைச் சுதந்திரமாக மாற்றியமைக்கலாம்',
          ),
          LocalizedText(
            'You may use the work only for non-commercial purposes',
            'படைப்பை வணிகமற்ற நோக்கங்களுக்கு மட்டுமே பயன்படுத்தலாம்',
          ),
          LocalizedText(
            'You must share adaptations under the same licence',
            'மாற்றியமைப்புகளை அதே உரிமத்தில் பகிர வேண்டும்',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'ND means NoDerivatives. You can share unchanged copies under the '
              'licence with credit, but you need permission to share a remix, '
              'translation or other adaptation.',
          'ND என்பது NoDerivatives. நன்றி கூறி மாற்றமில்லாத நகல்களைப் '
              'பகிரலாம்; ஆனால் மறுகலவை, மொழிபெயர்ப்பு அல்லது பிற '
              'மாற்றியமைப்பைப் பகிர அனுமதி தேவை.',
        ),
      ),
      CertificationQuestion(
        id: 'int-q2',
        prompt: LocalizedText(
          'An online shop wants to use a CC BY-NC photo in a paid '
              'advertisement. What is the problem?',
          'ஒரு ஆன்லைன் கடை, கட்டண விளம்பரத்தில் CC BY-NC புகைப்படத்தைப் '
              'பயன்படுத்த விரும்புகிறது. என்ன பிரச்சினை?',
        ),
        options: [
          LocalizedText(
            'NC licences do not allow commercial use, so the shop needs '
                'permission or a different photo',
            'NC உரிமங்கள் வணிகப் பயன்பாட்டை அனுமதிக்காது; எனவே கடைக்கு '
                'அனுமதி அல்லது வேறு புகைப்படம் தேவை',
          ),
          LocalizedText(
            'Nothing — every CC licence allows commercial use',
            'எதுவுமில்லை — எல்லா CC உரிமங்களும் வணிகப் பயன்பாட்டை '
                'அனுமதிக்கின்றன',
          ),
          LocalizedText(
            'The shop only needs to add the creator’s name',
            'கடை உருவாக்குநரின் பெயரைச் சேர்த்தால் போதும்',
          ),
          LocalizedText(
            'The problem is the photo is not in the public domain',
            'புகைப்படம் பொது உரிமையில் இல்லாததே பிரச்சினை',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'NC means NonCommercial. A paid advertisement promotes a business '
              'and is commercial use, which CC BY-NC does not allow.',
          'NC என்பது NonCommercial. கட்டண விளம்பரம் வணிகத்தை ஊக்குவிக்கிறது; '
              'அது வணிகப் பயன்பாடு, CC BY-NC அதை அனுமதிக்காது.',
        ),
      ),
      CertificationQuestion(
        id: 'int-q3',
        prompt: LocalizedText(
          'You remix a CC BY-SA infographic and publish your version. Which '
              'licence must your remix use?',
          'CC BY-SA வரைபடத்தை மறுகலவை செய்து உங்கள் பதிப்பை '
              'வெளியிடுகிறீர்கள். உங்கள் மறுகலவை எந்த உரிமத்தைப் '
              'பயன்படுத்த வேண்டும்?',
        ),
        options: [
          LocalizedText('CC BY', 'CC BY'),
          LocalizedText('CC BY-NC', 'CC BY-NC'),
          LocalizedText(
            'CC BY-SA (or a compatible licence)',
            'CC BY-SA (அல்லது பொருந்தும் உரிமம்)',
          ),
          LocalizedText(
            'No licence is needed because you changed it',
            'நீங்கள் மாற்றியதால் உரிமம் தேவையில்லை',
          ),
        ],
        correctIndex: 2,
        explanation: LocalizedText(
          'SA means ShareAlike. Adaptations of a CC BY-SA work must be shared '
              'under the same or a compatible licence, with credit to the '
              'original.',
          'SA என்பது ShareAlike. CC BY-SA படைப்பின் மாற்றியமைப்புகள் அதே '
              'அல்லது பொருந்தும் உரிமத்தில், அசலுக்கு நன்றி கூறி '
              'பகிரப்பட வேண்டும்.',
        ),
      ),
      CertificationQuestion(
        id: 'int-q4',
        prompt: LocalizedText(
          'Which Source link is best for a TASL credit of a diagram found on a '
              'blog?',
          'வலைப்பதிவில் கண்ட வரைபடத்திற்கு TASL நன்றி உரையில் சிறந்த '
              'மூலம் (Source) இணைப்பு எது?',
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
            'A screenshot with no link',
            'இணைப்பில்லாத ஸ்கிரீன்ஷாட்',
          ),
          LocalizedText(
            'A link to your own repost of the diagram',
            'நீங்கள் மீண்டும் பதிவிட்ட வரைபடத்திற்கு இணைப்பு',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Source should lead readers to where the creator originally '
              'published the work and its licence, not to a search page, '
              'repost or screenshot.',
          'மூலம் வாசகர்களை உருவாக்குநர் படைப்பையும் அதன் உரிமத்தையும் '
              'முதலில் வெளியிட்ட இடத்திற்கு அழைத்துச் செல்ல வேண்டும்; தேடல் '
              'பக்கம், மறுபதிவு அல்லது ஸ்கிரீன்ஷாட் அல்ல.',
        ),
      ),
      CertificationQuestion(
        id: 'int-q5',
        prompt: LocalizedText(
          'A film reviewer includes a 15-second clip while criticising a '
              'scene. Which factor most supports fair use or fair dealing?',
          'ஒரு திரைப்பட விமர்சகர் ஒரு காட்சியை விமர்சிக்கும்போது 15 வினாடி '
              'காட்சியைச் சேர்க்கிறார். நியாயமான பயனாட்சியை அதிகம் '
              'ஆதரிக்கும் காரணி எது?',
        ),
        options: [
          LocalizedText(
            'The reviewer uses the clip for criticism and comment, adding new '
                'meaning',
            'விமர்சனத்திற்கும் கருத்துக்கும் காட்சியைப் பயன்படுத்துவதால் '
                'புதிய பொருள் சேர்கிறது',
          ),
          LocalizedText(
            'The reviewer bought a ticket to see the film',
            'விமர்சகர் திரைப்படத்திற்கு டிக்கெட் வாங்கியுள்ளார்',
          ),
          LocalizedText(
            'The clip is available online already',
            'காட்சி ஏற்கனவே இணையத்தில் உள்ளது',
          ),
          LocalizedText(
            'The reviewer gives credit to the film studio',
            'விமர்சகர் திரைப்பட நிறுவனத்திற்கு நன்றி கூறுகிறார்',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'Fair use and fair dealing consider the purpose of the use. Using a '
              'short clip to criticise and comment is transformative; buying '
              'a ticket or giving credit alone does not settle the question.',
          'நியாயமான பயனாட்சி பயன்பாட்டின் நோக்கத்தைக் கருதுகிறது. '
              'விமர்சிக்கச் சிறிய காட்சியைப் பயன்படுத்துவது '
              'மாற்றமளிக்கும்; டிக்கெட் வாங்குவதோ நன்றி கூறுவதோ மட்டும் '
              'முடிவைத் தீர்மானிக்காது.',
        ),
      ),
      CertificationQuestion(
        id: 'int-q6',
        prompt: LocalizedText(
          'You crop and colour-adjust a CC BY photo for your article. What '
              'should your credit include?',
          'உங்கள் கட்டுரைக்காக CC BY புகைப்படத்தை வெட்டி நிறம் '
              'சரிசெய்கிறீர்கள். உங்கள் நன்றி உரையில் என்ன இருக்க வேண்டும்?',
        ),
        options: [
          LocalizedText(
            'Only the creator’s name',
            'உருவாக்குநரின் பெயர் மட்டும்',
          ),
          LocalizedText(
            'The title, creator, source, licence and a note that you cropped '
                'and adjusted the photo',
            'தலைப்பு, உருவாக்குநர், மூலம், உரிமம் மற்றும் புகைப்படத்தை '
                'வெட்டி நிறம் சரிசெய்ததற்கான குறிப்பு',
          ),
          LocalizedText(
            'Just “Creative Commons”',
            '“கிரியேட்டிவ் காமன்ஸ்” என்று மட்டும்',
          ),
          LocalizedText(
            'Only a link to the licence',
            'உரிமத்திற்கான இணைப்பு மட்டும்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'CC BY requires a full TASL credit and a note of any changes. '
              'Because there is no SA condition, your article does not need to '
              'use the same licence.',
          'CC BY முழுமையான TASL நன்றி உரையையும் மாற்றங்களின் குறிப்பையும் '
              'கோருகிறது. SA நிபந்தனை இல்லாததால், உங்கள் கட்டுரை அதே '
              'உரிமத்தில் இருக்க வேண்டியதில்லை.',
        ),
      ),
    ],
  ),
  CertificationAssessment(
    level: CertificationLevel.finalCertification,
    title: LocalizedText('Final certification', 'இறுதிச் சான்றிதழ்'),
    tagline: LocalizedText(
      'Show that you are ready to reuse safely',
      'பாதுகாப்பாக மறுபயன்படுத்தத் தயார் என நிரூபியுங்கள்',
    ),
    description: LocalizedText(
      'Ten scenario questions covering everything you have learned.',
      'நீங்கள் கற்ற அனைத்தையும் உள்ளடக்கிய பத்து சூழல் வினாக்கள்.',
    ),
    passScore: 8,
    questions: [
      CertificationQuestion(
        id: 'fin-q1',
        prompt: LocalizedText(
          'A teacher downloads a full commercial textbook as a PDF and plans '
              'to post it on a public website for all students. What is the '
              'best step?',
          'ஒரு ஆசிரியர் வணிகப் பாடநூல் முழுவதையும் PDF ஆகப் பதிவிறக்கி, '
              'எல்லா மாணவர்களுக்குமாக பொது வலைத்தளத்தில் பதிவிட '
              'திட்டமிடுகிறார். சிறந்த செயல் எது?',
        ),
        options: [
          LocalizedText(
            'Post it without asking because education is always fair use',
            'கல்வி எப்போதும் நியாயமான பயனாட்சி என்பதால் கேட்காமல் பதிவிடுங்கள்',
          ),
          LocalizedText(
            'Check the licence and get permission, or use a library link or an '
                'openly licensed alternative instead',
            'உரிமத்தைச் சரிபார்த்து அனுமதி பெறுங்கள்; அல்லது நூலக இணைப்பையோ '
                'திறந்த உரிமப் படைப்பையோ பயன்படுத்துங்கள்',
          ),
          LocalizedText(
            'Rename the PDF and remove the publisher’s logo',
            'PDF-இன் பெயரை மாற்றி வெளியீட்டாளர் சின்னத்தை நீக்குங்கள்',
          ),
          LocalizedText(
            'Add “for education only” to the top of the page',
            'பக்கத்தின் மேலே “கல்விக்கு மட்டும்” என்று சேருங்கள்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Fair use and fair dealing do not automatically cover posting a '
              'whole commercial textbook publicly. Seek permission or use a '
              'link, licensed copy or open resource.',
          'வணிகப் பாடநூல் முழுவதையும் பொதுவில் பதிவிடுவது நியாயமான '
              'பயனாட்சியில் தானாகவே அடங்காது. அனுமதி பெறுங்கள் அல்லது '
              'இணைப்பு, உரிமம் பெற்ற நகல் அல்லது திறந்த வளத்தைப் '
              'பயன்படுத்துங்கள்.',
        ),
      ),
      CertificationQuestion(
        id: 'fin-q2',
        prompt: LocalizedText(
          'A startup puts a CC BY-NC illustration on the loading screen of its '
              'paid app. What should the startup do?',
          'ஒரு ஸ்டார்ட்அப் நிறுவனம் கட்டண செயலியின் ஏற்றுதல் திரையில் '
              'CC BY-NC விளக்கப் படத்தை வைக்கிறது. நிறுவனம் என்ன செய்ய '
              'வேண்டும்?',
        ),
        options: [
          LocalizedText(
            'Use it freely because it is not being sold separately',
            'தனியாக விற்கப்படாததால் சுதந்திரமாகப் பயன்படுத்தலாம்',
          ),
          LocalizedText(
            'Get permission from the creator or choose an illustration under a '
                'licence that allows commercial use',
            'உருவாக்குநரிடம் அனுமதி பெறுங்கள் அல்லது வணிகப் பயன்பாட்டை '
                'அனுமதிக்கும் உரிமத்தின் கீழ் உள்ள படத்தைத் தேர்வு செய்யுங்கள்',
          ),
          LocalizedText(
            'Credit the creator and keep using it — credit makes any use '
                'allowed',
            'உருவாக்குநருக்கு நன்றி கூறி தொடர்ந்து பயன்படுத்துங்கள் — நன்றி '
                'கூறினால் எந்தப் பயன்பாடும் அனுமதிக்கப்படும்',
          ),
          LocalizedText(
            'Slightly edit the illustration so NC no longer applies',
            'NC பொருந்தாதபடி படத்தைச் சற்று மாற்றுங்கள்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'NC licences prohibit commercial use. A paid app promotes a '
              'business, so the startup needs separate permission or a '
              'differently licensed image.',
          'NC உரிமங்கள் வணிகப் பயன்பாட்டைத் தடை செய்கின்றன. கட்டண செயலி '
              'வணிகத்தை ஊக்குவிக்கிறது; எனவே தனி அனுமதி அல்லது வேறு '
              'உரிமத்தில் உள்ள படம் தேவை.',
        ),
      ),
      CertificationQuestion(
        id: 'fin-q3',
        prompt: LocalizedText(
          'You translate a CC BY-SA article into Tamil and publish it. What is '
              'required?',
          'CC BY-SA கட்டுரையைத் தமிழில் மொழிபெயர்த்து வெளியிடுகிறீர்கள். '
              'என்ன தேவை?',
        ),
        options: [
          LocalizedText(
            'Credit the original creator and licence, state that you '
                'translated it, and release the translation under CC BY-SA',
            'அசல் உருவாக்குநருக்கும் உரிமத்திற்கும் நன்றி கூறி, '
                'மொழிபெயர்த்ததைக் குறிப்பிட்டு, மொழிபெயர்ப்பை CC BY-SA-வின் '
                'கீழ் வெளியிடுங்கள்',
          ),
          LocalizedText(
            'Credit yourself only, because the translation is a new work',
            'மொழிபெயர்ப்பு புதிய படைப்பு என்பதால் உங்களுக்கு மட்டும் நன்றி '
                'கூறுங்கள்',
          ),
          LocalizedText(
            'Use CC BY-NC-ND for the translation',
            'மொழிபெயர்ப்புக்கு CC BY-NC-ND-வைப் பயன்படுத்துங்கள்',
          ),
          LocalizedText(
            'Remove the original creator’s name to avoid confusion',
            'குழப்பம் தவிர்க்க அசல் உருவாக்குநரின் பெயரை நீக்குங்கள்',
          ),
        ],
        correctIndex: 0,
        explanation: LocalizedText(
          'A translation is an adaptation. Under CC BY-SA you must credit the '
              'original, note the changes and license the adaptation under the '
              'same or a compatible licence.',
          'மொழிபெயர்ப்பு ஒரு மாற்றியமைப்பு. CC BY-SA-வின் கீழ் அசலை மதித்து, '
              'மாற்றங்களைக் குறிப்பிட்டு, மாற்றியமைப்பை அதே அல்லது '
              'பொருந்தும் உரிமத்தில் வெளியிட வேண்டும்.',
        ),
      ),
      CertificationQuestion(
        id: 'fin-q4',
        prompt: LocalizedText(
          'A vlogger wants to use a popular commercial song in a monetised '
              'video. What permission is normally needed?',
          'ஒரு வீடியோ பதிவாளர் வணிக ரீதியாக வருமானம் ஈட்டும் வீடியோவில் '
              'பிரபல வணிகப் பாடலைப் பயன்படுத்த விரும்புகிறார். பொதுவாக '
              'என்ன அனுமதி தேவை?',
        ),
        options: [
          LocalizedText(
            'None — buying the song on a streaming service is enough',
            'எதுவுமில்லை — ஸ்ட்ரீமிங் சேவையில் பாடலைக் கேட்பது போதும்',
          ),
          LocalizedText(
            'A licence from the music rights holders to use the song in the '
                'video',
            'வீடியோவில் பாடலைப் பயன்படுத்த இசை உரிமையாளர்களிடமிருந்து உரிமம்',
          ),
          LocalizedText(
            'Only a note in the video description saying who sings the song',
            'வீடியோ விளக்கத்தில் பாடலைப் பாடியவர் யார் என்ற குறிப்பு மட்டும்',
          ),
          LocalizedText(
            'None — background music is always fair use',
            'எதுவுமில்லை — பின்னணி இசை எப்போதும் நியாயமான பயனாட்சி',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Using music in a video involves rights such as synchronisation and '
              'public performance. Buying or streaming a song does not grant '
              'those rights; get a licence or use royalty-free music.',
          'வீடியோவில் இசையைப் பயன்படுத்துவது ஒத்திசைவு மற்றும் பொது '
              'ஒலிபரப்பு போன்ற உரிமைகளை உள்ளடக்குகிறது. பாடலை வாங்குவதோ '
              'ஸ்ட்ரீம் செய்வதோ அந்த உரிமைகளைத் தராது; உரிமம் பெறுங்கள் '
              'அல்லது உரிமத் தொகை இல்லாத இசையைப் பயன்படுத்துங்கள்.',
        ),
      ),
      CertificationQuestion(
        id: 'fin-q5',
        prompt: LocalizedText(
          'An author died 40 years ago. In a country where copyright lasts the '
              'author’s lifetime plus 70 years, is the work in the public '
              'domain?',
          'ஒரு ஆசிரியர் 40 ஆண்டுகளுக்கு முன் இறந்தார். பதிப்புரிமை '
              'ஆசிரியரின் வாழ்நாள் மற்றும் 70 ஆண்டுகள் நீடிக்கும் நாட்டில், '
              'அந்தப் படைப்பு பொது உரிமையில் உள்ளதா?',
        ),
        options: [
          LocalizedText(
            'Yes — any work older than 25 years is in the public domain',
            'ஆம் — 25 ஆண்டுகளுக்கு மேற்பட்ட எந்தப் படைப்பும் பொது உரிமையில் '
                'உள்ளது',
          ),
          LocalizedText(
            'No — copyright lasts for 70 years after the author’s death, so it '
                'is still protected',
            'இல்லை — ஆசிரியர் இறந்த பிறகு 70 ஆண்டுகள் வரை பதிப்புரிமை '
                'நீடிக்கும்; எனவே இன்னும் பாதுகாப்பில் உள்ளது',
          ),
          LocalizedText(
            'Yes — copyright ends when the author dies',
            'ஆம் — ஆசிரியர் இறந்தவுடன் பதிப்புரிமை முடிகிறது',
          ),
          LocalizedText(
            'No — copyright lasts forever in every country',
            'இல்லை — எல்லா நாடுகளிலும் பதிப்புரிமை நிரந்தரமாக நீடிக்கும்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Where the term is the author’s lifetime plus 70 years, the clock '
              'starts at death. Forty years is not enough time under that '
              'rule, so the work is still protected.',
          'காலம் “வாழ்நாள் + 70 ஆண்டுகள்” ஆக இருந்தால், இறந்த நாளிலிருந்து '
              'கணக்கு தொடங்குகிறது. அந்த விதியில் 40 ஆண்டுகள் போதாது; '
              'எனவே படைப்பு இன்னும் பாதுகாப்பில் உள்ளது.',
        ),
      ),
      CertificationQuestion(
        id: 'fin-q6',
        prompt: LocalizedText(
          'Which four factors are used to judge fair use?',
          'நியாயமான பயனாட்சியை மதிப்பிடப் பயன்படும் நான்கு காரணிகள் எவை?',
        ),
        options: [
          LocalizedText(
            'The price of the work, the creator’s age, the country and the '
                'website',
            'படைப்பின் விலை, உருவாக்குநரின் வயது, நாடு மற்றும் வலைத்தளம்',
          ),
          LocalizedText(
            'Purpose and character, nature of the work, amount used and effect '
                'on the market',
            'நோக்கமும் தன்மையும், படைப்பின் இயல்பு, பயன்படுத்திய அளவு மற்றும் '
                'சந்தையில் விளைவு',
          ),
          LocalizedText(
            'Whether credit is given, whether the use is online, file length '
                'and date',
            'நன்றி கூறப்பட்டதா, பயன்பாடு இணையத்தில் உள்ளதா, கோப்பின் அளவு '
                'மற்றும் தேதி',
          ),
          LocalizedText(
            'Whether the work is popular, old, digital and free to download',
            'படைப்பு பிரபலமா, பழையதா, மின்னணு வடிவமா, இலவசமாகப் '
                'பதிவிறக்கக் கிடைக்கிறதா',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'Fair use looks at the purpose and character of the use, the nature '
              'of the work, the amount used and the effect on the original’s '
              'market or value. No factor alone decides.',
          'நியாயமான பயனாட்சி பயன்பாட்டின் நோக்கம், படைப்பின் இயல்பு, '
              'பயன்படுத்திய அளவு மற்றும் அசல் சந்தை அல்லது மதிப்பில் '
              'விளைவைக் கருதுகிறது. எந்த ஒரு காரணியும் மட்டும் முடிவைத் '
              'தீர்மானிக்காது.',
        ),
      ),
      CertificationQuestion(
        id: 'fin-q7',
        prompt: LocalizedText(
          'You find a CC BY-ND infographic. May you crop it, translate it and '
              'publish the modified version?',
          'CC BY-ND வரைபடம் கிடைக்கிறது. அதை வெட்டி, மொழிபெயர்த்து, '
              'மாற்றிய பதிப்பை வெளியிடலாமா?',
        ),
        options: [
          LocalizedText(
            'Yes — as long as you credit the creator and link to the licence',
            'ஆம் — உருவாக்குநருக்கு நன்றி கூறி உரிமத்திற்கு இணைப்பு '
                'வழங்கினால் போதும்',
          ),
          LocalizedText(
            'No — ND does not allow sharing adaptations; you may share '
                'unchanged copies with credit only',
            'இல்லை — ND மாற்றியமைப்புகளைப் பகிர அனுமதிக்காது; நன்றி கூறி '
                'மாற்றமில்லாத நகல்களை மட்டுமே பகிரலாம்',
          ),
          LocalizedText(
            'Yes — ND only bans commercial use',
            'ஆம் — ND வணிகப் பயன்பாட்டை மட்டுமே தடை செய்கிறது',
          ),
          LocalizedText(
            'No — you cannot share the infographic at all',
            'இல்லை — வரைபடத்தை எந்த வகையிலும் பகிர முடியாது',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'ND permits sharing unchanged copies under the licence with credit, '
              'but not sharing adaptations such as crops, translations or '
              'remixes without permission.',
          'ND நன்றி கூறி மாற்றமில்லாத நகல்களைப் பகிர அனுமதிக்கிறது; ஆனால் '
              'வெட்டுதல், மொழிபெயர்ப்பு அல்லது மறுகலவை போன்ற '
              'மாற்றியமைப்புகளை அனுமதியின்றிப் பகிர அனுமதிக்காது.',
        ),
      ),
      CertificationQuestion(
        id: 'fin-q8',
        prompt: LocalizedText(
          'A creator releases a photo under CC BY and later regrets it. Can '
              'they stop people from using copies shared under that licence?',
          'ஒரு உருவாக்குநர் புகைப்படத்தை CC BY-வின் கீழ் வெளியிட்டு பிறகு '
              'வருந்துகிறார். அந்த உரிமத்தில் பகிரப்பட்ட நகல்களை மற்றவர்கள் '
              'பயன்படுத்துவதைத் தடுக்க முடியுமா?',
        ),
        options: [
          LocalizedText(
            'Yes — the creator can revoke a CC licence at any time',
            'ஆம் — உருவாக்குநர் எப்போது வேண்டுமானாலும் CC உரிமத்தைத் '
                'திரும்பப் பெறலாம்',
          ),
          LocalizedText(
            'No — a CC licence is irrevocable for copies already shared under '
                'it, though the creator can choose another licence for future '
                'versions',
            'இல்லை — ஏற்கனவே பகிரப்பட்ட நகல்களுக்கு CC உரிமம் திரும்பப் '
                'பெற முடியாது; ஆனால் வரும் பதிப்புகளுக்கு வேறு உரிமத்தைத் '
                'தேர்வு செய்யலாம்',
          ),
          LocalizedText(
            'Yes — sending an email to everyone who downloaded it cancels the '
                'licence',
            'ஆம் — பதிவிறக்கிய அனைவருக்கும் மின்னஞ்சல் அனுப்பினால் உரிமம் '
                'ரத்தாகும்',
          ),
          LocalizedText(
            'No — but they can force others to delete all copies by changing '
                'the file',
            'இல்லை — ஆனால் கோப்பை மாற்றுவதன் மூலம் மற்றவர்களை எல்லா '
                'நகல்களையும் நீக்கக் கட்டாயப்படுத்தலாம்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'CC licences are irrevocable for copies already shared under their '
              'terms. The creator may stop offering the work under that '
              'licence or use a different licence for later versions.',
          'ஏற்கனவே பகிரப்பட்ட நகல்களுக்கு CC உரிமங்கள் திரும்பப் பெற முடியாதவை. '
              'உருவாக்குநர் அந்த உரிமத்தில் படைப்பை வழங்குவதை நிறுத்தலாம் '
              'அல்லது பின்வரும் பதிப்புகளுக்கு வேறு உரிமத்தைப் '
              'பயன்படுத்தலாம்.',
        ),
      ),
      CertificationQuestion(
        id: 'fin-q9',
        prompt: LocalizedText(
          'Which credit is a complete TASL attribution for a cropped CC BY '
              'photo?',
          'வெட்டப்பட்ட CC BY புகைப்படத்திற்கு முழுமையான TASL நன்றி உரை எது?',
        ),
        options: [
          LocalizedText('“Photo: Internet”', '“படம்: இணையம்”'),
          LocalizedText(
            '“Credit: Creative Commons”',
            '“நன்றி: கிரியேட்டிவ் காமன்ஸ்”',
          ),
          LocalizedText(
            '“River at Dawn” by Asha Rao, via Open Media Library, CC BY 4.0. '
                'Changes: cropped.',
            '“விடியலில் ஆறு” — ஆஷா ராவ், ஓபன் மீடியா நூலகம் வழியாக, CC BY '
                '4.0. மாற்றங்கள்: வெட்டப்பட்டது.',
          ),
          LocalizedText(
            '“Asha Rao — please ask before using”',
            '“ஆஷா ராவ் — பயன்படுத்தும் முன் கேளுங்கள்”',
          ),
        ],
        correctIndex: 2,
        explanation: LocalizedText(
          'A complete TASL credit gives the Title, Author, Source and exact '
              'License, and notes changes. Vague credits such as “Photo: '
              'Internet” do not meet attribution requirements.',
          'முழுமையான TASL நன்றி உரை தலைப்பு, ஆசிரியர், மூலம் மற்றும் சரியான '
              'உரிமத்தைத் தந்து மாற்றங்களைக் குறிப்பிடுகிறது. “படம்: '
              'இணையம்” போன்ற தெளிவற்ற நன்றி உரைகள் நன்றி கூறும் '
              'நிபந்தனையை நிறைவேற்றாது.',
        ),
      ),
      CertificationQuestion(
        id: 'fin-q10',
        prompt: LocalizedText(
          'You want to publish your own video under CC BY, but it includes '
              'music from a stock library on a standard licence. What should '
              'you do first?',
          'உங்கள் சொந்த வீடியோவை CC BY-வின் கீழ் வெளியிட விரும்புகிறீர்கள்; '
              'ஆனால் அதில் நிலையான உரிமத்தில் உள்ள ஸ்டாக் நூலக இசை உள்ளது. '
              'முதலில் என்ன செய்ய வேண்டும்?',
        ),
        options: [
          LocalizedText(
            'Publish it — you edited the video, so you own everything in it',
            'வெளியிடுங்கள் — வீடியோவை நீங்கள் தொகுத்ததால் அதில் உள்ள '
                'எல்லாம் உங்களுக்குச் சொந்தம்',
          ),
          LocalizedText(
            'Check that the stock licence lets you redistribute the music and '
                'apply CC BY; otherwise use music you own or have permission '
                'to license',
            'ஸ்டாக் உரிமம் இசையை மறுபகிர்வு செய்து CC BY-வைப் பயன்படுத்த '
                'அனுமதிக்கிறதா எனப் பாருங்கள்; இல்லையெனில் உங்களுக்குச் '
                'சொந்தமான அல்லது உரிமமாக்க அனுமதி உள்ள இசையைப் '
                'பயன்படுத்துங்கள்',
          ),
          LocalizedText(
            'Credit the stock library and assume that covers CC BY',
            'ஸ்டாக் நூலகத்திற்கு நன்றி கூறினால் CC BY-க்குப் போதும் என '
                'எண்ணுங்கள்',
          ),
          LocalizedText(
            'Add NC and ND to your CC licence so the music issue disappears',
            'இசைப் பிரச்சினை போக CC உரிமத்தில் NC, ND சேருங்கள்',
          ),
        ],
        correctIndex: 1,
        explanation: LocalizedText(
          'You can only apply a CC licence to rights you own or have '
              'permission to license. A stock licence may limit redistribution '
              'or sublicensing, so check its terms before licensing your '
              'video.',
          'உங்களுக்குச் சொந்தமான அல்லது உரிமமாக்க அனுமதி உள்ள உரிமைகளுக்கே CC '
              'உரிமத்தைப் பயன்படுத்த முடியும். ஸ்டாக் உரிமம் மறுபகிர்வு '
              'அல்லது உட்உரிமமாக்கத்தை வரம்பிடலாம்; எனவே வீடியோவுக்கு '
              'உரிமம் வழங்கும் முன் அதன் விதிகளைச் சரிபாருங்கள்.',
        ),
      ),
    ],
  ),
];

/// Looks up the certification assessment for a level.
CertificationAssessment certificationAssessmentFor(CertificationLevel level) {
  return kCertificationAssessments.firstWhere(
    (assessment) => assessment.level == level,
  );
}
