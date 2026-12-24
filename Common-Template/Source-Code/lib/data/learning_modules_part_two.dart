import '../models/assessment.dart';
import '../models/learning.dart';

/// Modules 4–6: Attribution, Public Domain and Sharing Your Own Work.
const List<LearningModule> kLearningModulesPartTwo = [
  LearningModule(
    id: LearningModuleId.attribution,
    topic: AssessmentTopic.attribution,
    title: LocalizedText('Giving Credit', 'நன்றி கூறுதல்'),
    description: LocalizedText(
      'Write clear, complete attribution for Creative Commons and other '
          'openly licensed works.',
      'கிரியேட்டிவ் காமன்ஸ் மற்றும் பிற திறந்த உரிமப் படைப்புகளுக்கு தெளிவான, '
          'முழுமையான நன்றி உரையை எழுதுங்கள்.',
    ),
    lessons: [
      Lesson(
        id: 'attribution-tasl-formula',
        title: LocalizedText(
          'The TASL Attribution Formula',
          'TASL நன்றி உரை வடிவம்',
        ),
        summary: LocalizedText(
          'Use Title, Author, Source and License to credit a creator accurately '
              'and help others find the original.',
          'தலைப்பு, ஆசிரியர், மூலம் மற்றும் உரிமம் ஆகியவற்றைப் பயன்படுத்தி '
              'உருவாக்குநருக்கு துல்லியமாக நன்றி கூறி, மற்றவர்கள் அசலைக் கண்டறிய '
              'உதவுங்கள்.',
        ),
        minutes: 6,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Why attribution matters',
              'நன்றி கூறுதல் ஏன் முக்கியம்',
            ),
            paragraphs: [
              LocalizedText(
                'Attribution is more than a polite mention. Most Creative '
                    'Commons licences legally require you to credit the creator, '
                    'and good attribution respects the effort behind the work. '
                    'It also lets readers, viewers and listeners follow the '
                    'source back to the original, where they can check the full '
                    'licence and discover more from the same creator.',
                'நன்றி கூறுவது அன்பான அறிமுகம் மட்டுமல்ல. பெரும்பாலான கிரியேட்டிவ் '
                    'காமன்ஸ் உரிமங்கள் சட்டப்பூர்வமாக உருவாக்குநருக்கு நன்றி '
                    'கூறுவதைக் கட்டாயமாக்குகின்றன; நல்ல நன்றி உரை படைப்பின் '
                    'பின்னுள்ள உழைப்பை மதிக்கிறது. மேலும் வாசகர்கள், பார்வையாளர்கள் '
                    'மற்றும் கேட்பவர்கள் மூலத்திற்குச் சென்று முழு உரிமத்தையும் '
                    'சரிபார்த்து, அதே உருவாக்குநரின் பிற படைப்புகளையும் '
                    'அறியலாம்.',
              ),
              LocalizedText(
                'Attribution does not replace permission. If a work is fully '
                    'copyrighted and no exception applies, crediting the author '
                    'does not make your copy lawful. Attribution is the '
                    'condition attached to an open licence or a permission you '
                    'already have.',
                'நன்றி கூறுவது அனுமதிக்கு மாற்றல்ல. ஒரு படைப்பு முழுமையாக '
                    'பதிப்புரிமை பாதுகாப்பில் உள்ளதாகவும், எந்த விதிவிலக்கும் '
                    'பொருந்தவில்லை என்றாலும், ஆசிரியருக்கு நன்றி கூறுவது உங்கள் '
                    'நகலை சட்டப்பூர்வமாக்காது. திறந்த உரிமம் அல்லது ஏற்கனவே '
                    'பெற்றுள்ள அனுமதியுடன் இணைந்த நிபந்தனையே நன்றி கூறுதல்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'The four TASL elements',
              'TASL-இன் நான்கு கூறுகள்',
            ),
            paragraphs: [
              LocalizedText(
                'TASL stands for Title, Author, Source and License. Title is the '
                    'name of the work, if it has one. Author is the creator or '
                    'creators, including the organisation when the work is '
                    'published under a company or institution name. Source is a '
                    'link or reference to where you found the work. License is '
                    'the exact licence and version, linked to its deed or legal '
                    'text.',
                'TASL என்பது தலைப்பு (Title), ஆசிரியர் (Author), மூலம் (Source) '
                    'மற்றும் உரிமம் (License) ஆகியவற்றின் சுருக்கம். தலைப்பு என்பது '
                    'படைப்பின் பெயர், பெயர் இருந்தால். ஆசிரியர் என்பது ஒருவர் '
                    'அல்லது பலராக உருவாக்குநர்; நிறுவனம் அல்லது அமைப்பின் பெயரில் '
                    'வெளியிடப்பட்டால் அந்த அமைப்பும் சேரும். மூலம் என்பது படைப்பை '
                    'நீங்கள் கண்டறிந்த இடத்திற்கான இணைப்பு அல்லது குறிப்பு. உரிமம் '
                    'என்பது சரியான உரிமமும் அதன் பதிப்பும்; அதன் விளக்கப் பக்கம் '
                    'அல்லது சட்ட உரைக்கு இணைக்கப்பட்டிருக்க வேண்டும்.',
              ),
              LocalizedText(
                'Not every work has a title, and some creators use a pseudonym '
                    'or wish to remain anonymous. In that case, use whatever '
                    'information the creator supplied and link back to the '
                    'source. If the licence says no attribution is required, '
                    'such as CC0, crediting the creator is still good practice '
                    'when the information is available.',
                'எல்லா படைப்புகளுக்கும் தலைப்பு இருக்காது; சிலர் புனைப்பெயரைப் '
                    'பயன்படுத்தலாம் அல்லது பெயர் கூறாமல் இருக்க விரும்பலாம். '
                    'அப்போது உருவாக்குநர் அளித்த தகவலைப் பயன்படுத்தி, மூலத்திற்கு '
                    'இணைப்பு வழங்குங்கள். CC0 போன்று நன்றி கூறுதல் தேவையில்லை '
                    'என்று உரிமம் கூறினாலும், தகவல் கிடைக்கும்போது நன்றி கூறுவது '
                    'நல்ல நடைமுறையே.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Building a complete credit line',
              'முழுமையான நன்றி வரியை உருவாக்குதல்',
            ),
            paragraphs: [
              LocalizedText(
                'A complete credit brings the elements together in a readable '
                    'sentence. For example: “Sunrise over the lake” by Meera '
                    'Kumar, from a linked source, is licensed under CC BY 4.0. '
                    'The exact order can change to fit your page or video, as '
                    'long as every required element stays clear and easy to '
                    'find.',
                'முழுமையான நன்றி உரை, கூறுகளை படிக்க எளிதான வாக்கியமாக '
                    'இணைக்கிறது. எடுத்துக்காட்டாக: “ஏரியின் மேல் சூரிய உதயம்” — '
                    'மீரா குமார், இணைக்கப்பட்ட மூலத்திலிருந்து, CC BY 4.0 '
                    'உரிமத்தின் கீழ் வழங்கப்பட்டுள்ளது. தேவையான ஒவ்வொரு கூறும் '
                    'தெளிவாகவும் எளிதில் கண்டுபிடிக்கக்கூடியதாகவும் இருந்தால், '
                    'உங்கள் பக்கம் அல்லது வீடியோவுக்கு ஏற்ப வரிசையை மாற்றலாம்.',
              ),
              LocalizedText(
                'Use the creator’s name as they present it, keep links working '
                    'and check the licence version on the original page. Avoid '
                    'vague credits such as “Photo: Internet” or “Credit: '
                    'Google”, because they do not identify the author, the '
                    'source or the licence.',
                'உருவாக்குநர் தம்மை அறிமுகப்படுத்தும் பெயரையே பயன்படுத்துங்கள், '
                    'இணைப்புகள் செயல்படுவதை உறுதிப்படுத்துங்கள், அசல் பக்கத்தில் '
                    'உள்ள உரிமப் பதிப்பைச் சரிபார்க்கவும். “புகைப்படம்: '
                    'இணையம்” அல்லது “நன்றி: Google” போன்ற தெளிவற்ற குறிப்புகளைத் '
                    'தவிர்க்கவும்; அவை ஆசிரியர், மூலம் அல்லது உரிமத்தைக் '
                    'கண்டறிய உதவுவதில்லை.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          '“Map of the Night Sky” by Arjun Rao, from Wikimedia Commons, is '
              'licensed under CC BY-SA 4.0. The title, author, source link and '
              'licence link each appear exactly once in the caption.',
          '“இரவு வானத்தின் வரைபடம்” — அர்ஜுன் ராவ், விக்கிமீடியா காமன்ஸிலிருந்து, '
              'CC BY-SA 4.0 உரிமத்தின் கீழ் வழங்கப்பட்டுள்ளது. தலைப்பு, ஆசிரியர், '
              'மூல இணைப்பு மற்றும் உரிம இணைப்பு ஆகிய ஒவ்வொன்றும் விளக்கக் '
              'குறிப்பில் ஒரு முறை தெளிவாக இடம்பெற்றுள்ளன.',
        ),
        takeaways: [
          LocalizedText(
            'TASL stands for Title, Author, Source and License.',
            'TASL என்பது தலைப்பு, ஆசிரியர், மூலம் மற்றும் உரிமம் ஆகியவற்றைக் '
                'குறிக்கிறது.',
          ),
          LocalizedText(
            'Link to the source and the exact licence version whenever possible.',
            'முடிந்தவரை மூலத்திற்கும் சரியான உரிமப் பதிப்பிற்கும் இணைப்பு '
                'வழங்குங்கள்.',
          ),
          LocalizedText(
            'Attribution is required by open licences, but it never replaces '
                'permission for fully copyrighted work.',
            'திறந்த உரிமங்கள் நன்றி கூறுவதைக் கட்டாயமாக்குகின்றன; ஆனால் முழு '
                'பதிப்புரிமை படைப்பிற்கு அது அனுமதிக்கு மாற்றல்ல.',
          ),
        ],
      ),
      Lesson(
        id: 'attribution-in-practice',
        title: LocalizedText(
          'Attribution in Practice',
          'நடைமுறையில் நன்றி கூறுதல்',
        ),
        summary: LocalizedText(
          'Place credits well, describe changes honestly and handle multiple '
              'sources without clutter.',
          'நன்றி உரைகளைச் சரியான இடத்தில் வைத்து, மாற்றங்களை நேர்மையாகக் குறிப்பிட்டு, '
              'பல மூலங்களைக் குழப்பமின்றி கையாளுங்கள்.',
        ),
        minutes: 6,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Where to put attribution',
              'நன்றி உரையை எங்கு வைப்பது',
            ),
            paragraphs: [
              LocalizedText(
                'Place the credit close to the work, where a reasonable viewer '
                    'will notice it. A photograph in a blog post can carry a '
                    'caption directly underneath; an illustration in a slide can '
                    'use a small credit line on the same slide or in the notes. '
                    'For a video, put the credit in the description and, when '
                    'practical, on screen or in the end credits.',
                'பார்வையாளர் எளிதில் கவனிக்கும் இடத்தில், படைப்பிற்கு அருகிலேயே '
                    'நன்றி உரையை வைக்கவும். வலைப்பதிவில் உள்ள புகைப்படத்திற்கு '
                    'கீழே விளக்கக் குறிப்பு இருக்கலாம்; விளக்கக்காட்சியில் உள்ள '
                    'படத்திற்கு அதே ஸ்லைடிலோ குறிப்புகளிலோ சிறிய நன்றி வரி '
                    'இருக்கலாம். வீடியோவுக்கு விளக்கப்பகுதியில் நன்றி கூறுங்கள்; '
                    'முடிந்தால் திரையிலோ இறுதிக் குறிப்புகளிலோ கூட வைக்கவும்.',
              ),
              LocalizedText(
                'For a website, a dedicated credits page is useful, but it '
                    'should not be the only place if the licence requires '
                    'attribution “in the manner specified”. When a platform '
                    'limits text length, put a short credit with the work and a '
                    'fuller credit in the description, caption or linked page.',
                'வலைத்தளத்தில் தனி நன்றிகள் பக்கம் பயனுள்ளது; ஆனால் உரிமம் '
                    '“குறிப்பிட்ட முறையில்” நன்றி கூற வேண்டும் என்று சொன்னால் '
                    'அது மட்டுமே ஒரே இடமாக இருக்கக் கூடாது. தளம் எழுத்து '
                    'அளவைக் கட்டுப்படுத்தினால், படைப்புடன் சிறிய நன்றி வரியும் '
                    'விளக்கப்பகுதி, குறிப்பு அல்லது இணைக்கப்பட்ட பக்கத்தில் '
                    'முழுமையான நன்றி உரையும் வைக்கவும்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Indicating changes',
              'மாற்றங்களைக் குறிப்பிடுதல்',
            ),
            paragraphs: [
              LocalizedText(
                'If you crop, recolour, translate, remix or otherwise adapt a '
                    'work, say so. A simple note such as “cropped from the '
                    'original” or “translated from English” is enough. Under '
                    'licences with a NoDerivatives condition you may share only '
                    'unchanged copies, and under ShareAlike your adaptation '
                    'must use the same or a compatible licence.',
                'ஒரு படைப்பை வெட்டுதல், நிறம் மாற்றுதல், மொழிபெயர்த்தல், '
                    'மறுகலவை செய்தல் அல்லது வேறு வகையில் மாற்றியமைத்தால் அதைக் '
                    'குறிப்பிடுங்கள். “அசலிலிருந்து வெட்டப்பட்டது” அல்லது “ஆங்கிலத்திலிருந்து '
                    'மொழிபெயர்க்கப்பட்டது” போன்ற எளிய குறிப்பு போதும். '
                    'மாற்றியமைக்கக்கூடாது (ND) நிபந்தனை உள்ள உரிமங்களின் கீழ் '
                    'மாற்றமில்லாத நகல்களை மட்டுமே பகிரலாம்; அதே உரிமத்தில் பகிர் '
                    '(SA) நிபந்தனையின் கீழ் உங்கள் மாற்றியமைப்பு அதே அல்லது '
                    'பொருந்தக்கூடிய உரிமத்தில் இருக்க வேண்டும்.',
              ),
              LocalizedText(
                'Also check the licence terms for special requests, such as '
                    'removing a creator’s name from an adaptation or keeping a '
                    'copyright notice intact. Never add a watermark, paywall or '
                    'licence restriction that prevents others from exercising '
                    'the rights the original licence grants.',
                'மாற்றியமைப்பிலிருந்து உருவாக்குநரின் பெயரை நீக்குதல் அல்லது '
                    'பதிப்புரிமை அறிவிப்பை அப்படியே வைத்திருத்தல் போன்ற சிறப்பு '
                    'வேண்டுகோள்களுக்கும் உரிம நிபந்தனைகளைச் சரிபார்க்கவும். '
                    'அசல் உரிமம் வழங்கும் உரிமைகளை மற்றவர்கள் பயன்படுத்த '
                    'முடியாமல் தடுக்கும் நீர்வடிவ முத்திரை, கட்டணச் சுவர் அல்லது '
                    'உரிமக் கட்டுப்பாட்டைச் சேர்க்க வேண்டாம்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Multiple sources and public domain works',
              'பல மூலங்கள் மற்றும் பொது உரிமைப் படைப்புகள்',
            ),
            paragraphs: [
              LocalizedText(
                'A project often combines several third-party works. Keep one '
                    'credit per work and group them in a tidy list or captions so '
                    'each creator, source and licence stays matched to the right '
                    'asset. If you used a collage of five photos, five credits '
                    'are clearer than one combined sentence.',
                'ஒரு திட்டத்தில் பல மூன்றாம் தரப்பு படைப்புகள் இணையலாம். '
                    'ஒவ்வொரு படைப்பிற்கும் ஒரு நன்றி உரையை வைத்து, அவற்றை '
                    'ஒழுங்கான பட்டியலாகவோ விளக்கக் குறிப்புகளாகவோ தொகுக்கவும்; '
                    'அப்போது ஒவ்வொரு உருவாக்குநரும், மூலமும், உரிமமும் சரியான '
                    'கோப்புடன் பொருந்தும். ஐந்து புகைப்படங்களின் தொகுப்பைப் '
                    'பயன்படுத்தியிருந்தால், ஒரே கலவை வாக்கியத்தை விட ஐந்து தனி '
                    'நன்றி உரைகள் தெளிவாக இருக்கும்.',
              ),
              LocalizedText(
                'Public domain works do not legally need attribution, but '
                    'crediting the source is still helpful. Label them as “Public '
                    'domain” rather than inventing a licence, and do not imply '
                    'that the original creator or institution endorses your '
                    'project. For works with a NoDerivatives or NonCommercial '
                    'condition, keep your credit accurate about what you actually '
                    'did with the work.',
                'பொது உரிமைப் படைப்புகளுக்குச் சட்டப்பூர்வமாக நன்றி கூற வேண்டிய '
                    'அவசியம் இல்லை; இருப்பினும் மூலத்தைக் குறிப்பது உதவும். '
                    'உரிமத்தைக் கற்பனையாக உருவாக்காமல் “பொது உரிமை” என்று '
                    'குறிக்கவும்; அசல் உருவாக்குநர் அல்லது அமைப்பு உங்கள் '
                    'திட்டத்தை ஆதரிக்கிறது என்ற தோற்றத்தை உருவாக்க வேண்டாம். '
                    'மாற்றியமைக்கக்கூடாது அல்லது வணிகமற்றது நிபந்தனை உள்ள '
                    'படைப்புகளுக்கு, நீங்கள் உண்மையில் என்ன செய்தீர்கள் என்பதை '
                    'நன்றி உரை துல்லியமாகக் காட்ட வேண்டும்.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'A school newsletter uses two CC BY photos. Each image has its own '
              'caption with TASL details, and a note at the end says the images '
              'were resized for print. No combined vague “photos from the '
              'internet” line is used.',
          'ஒரு பள்ளி செய்திமடல் CC BY உரிமத்தில் உள்ள இரண்டு புகைப்படங்களைப் '
              'பயன்படுத்துகிறது. ஒவ்வொரு படத்திற்கும் TASL விவரங்களுடன் தனி '
              'விளக்கக் குறிப்பு உள்ளது; இறுதியில் படங்கள் அச்சுக்காக '
              'அளவு மாற்றப்பட்டதாகக் குறிப்பிடப்பட்டுள்ளது. “இணையத்திலிருந்து '
              'புகைப்படங்கள்” என்ற தெளிவற்ற ஒரே வரி பயன்படுத்தப்படவில்லை.',
        ),
        takeaways: [
          LocalizedText(
            'Put credits close to the work and keep a fuller credit where space '
                'allows.',
            'நன்றி உரையைப் படைப்பிற்கு அருகில் வைத்து, இடம் இருந்தால் '
                'முழுமையான நன்றியையும் வழங்குங்கள்.',
          ),
          LocalizedText(
            'State clearly how you changed the work.',
            'படைப்பை எவ்வாறு மாற்றியமைத்தீர்கள் என்பதைத் தெளிவாகக் குறிப்பிடுங்கள்.',
          ),
          LocalizedText(
            'Give one accurate credit per third-party work and never imply '
                'endorsement.',
            'ஒவ்வொரு மூன்றாம் தரப்பு படைப்பிற்கும் தனி துல்லியமான நன்றி உரை '
                'வழங்குங்கள்; ஆதரவு தெரிவிப்பதாக ஒருபோதும் காட்ட வேண்டாம்.',
          ),
        ],
      ),
    ],
  ),
  LearningModule(
    id: LearningModuleId.publicDomain,
    topic: AssessmentTopic.publicDomain,
    title: LocalizedText('Public Domain', 'பொது உரிமை'),
    description: LocalizedText(
      'Discover how works become free from copyright and how to verify they '
          'really are in the public domain.',
      'படைப்புகள் எவ்வாறு பதிப்புரிமையிலிருந்து விடுதலை பெறுகின்றன, அவை உண்மையில் '
          'பொது உரிமையில் உள்ளனவா என்பதை எப்படிச் சரிபார்ப்பது என்பதை அறியுங்கள்.',
    ),
    lessons: [
      Lesson(
        id: 'public-domain-how-works-get-there',
        title: LocalizedText(
          'How Works Enter the Public Domain',
          'படைப்புகள் பொது உரிமைக்கு வரும் வழிகள்',
        ),
        summary: LocalizedText(
          'Learn the main routes into the public domain: expiry, dedication, '
              'and works that copyright never covered.',
          'பதிப்புரிமைக் காலம் முடிதல், உரிமைத் துறப்பு மற்றும் பதிப்புரிமை '
              'எப்போதும் பாதுகாக்காத படைப்புகள் ஆகிய முக்கிய வழிகளை அறியுங்கள்.',
        ),
        minutes: 6,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Expiry of copyright',
              'பதிப்புரிமைக் காலம் முடிதல்',
            ),
            paragraphs: [
              LocalizedText(
                'Copyright lasts for a limited time. When that term ends, the '
                    'work enters the public domain and anyone may copy, share, '
                    'perform or adapt it without permission. The term depends on '
                    'the law of the country where protection is claimed, the type '
                    'of work and sometimes the date of publication.',
                'பதிப்புரிமை ஒரு குறிப்பிட்ட காலத்திற்கு மட்டுமே நீடிக்கிறது. அந்தக் '
                    'காலம் முடிந்ததும் படைப்பு பொது உரிமைக்கு வந்து, யாரும் '
                    'அனுமதியின்றி அதை நகலெடுக்கலாம், பகிரலாம், நிகழ்த்தலாம் '
                    'அல்லது மாற்றியமைக்கலாம். இந்தக் காலம் உரிமை கோரப்படும் '
                    'நாட்டின் சட்டம், படைப்பின் வகை மற்றும் சில நேரங்களில் '
                    'வெளியீட்டுத் தேதி ஆகியவற்றைப் பொறுத்தது.',
              ),
              LocalizedText(
                'In many countries the basic term for an author’s work is life '
                    'plus 70 years, counted from the end of the year of death. '
                    'Films, sound recordings, broadcasts, photographs and works '
                    'made by employees can have different terms. A work may be '
                    'free in one country but still protected in another, so check '
                    'the law that applies where you plan to use it.',
                'பல நாடுகளில் ஒரு ஆசிரியரின் படைப்பிற்கான அடிப்படைக் காலம் '
                    'வாழ்நாள் மற்றும் அதன் பிறகு 70 ஆண்டுகள்; இறந்த ஆண்டின் '
                    'இறுதியிலிருந்து கணக்கிடப்படும். திரைப்படங்கள், ஒலிப்பதிவுகள், '
                    'ஒளிபரப்புகள், புகைப்படங்கள் மற்றும் ஊழியர்களால் உருவாக்கப்பட்ட '
                    'படைப்புகளுக்கு வேறுபட்ட காலம் இருக்கலாம். ஒரு படைப்பு ஒரு '
                    'நாட்டில் சுதந்திரமாக இருந்து, மற்றொரு நாட்டில் இன்னும் '
                    'பாதுகாக்கப்படலாம்; எனவே நீங்கள் பயன்படுத்த விரும்பும் '
                    'இடத்தில் பொருந்தும் சட்டத்தைச் சரிபார்க்கவும்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Dedication and open waivers',
              'அர்ப்பணிப்பு மற்றும் திறந்த உரிமைத் துறப்புகள்',
            ),
            paragraphs: [
              LocalizedText(
                'Creators can choose to give up their rights before the term '
                    'expires. CC0 is a widely used public domain dedication: it '
                    'waives copyright and related rights to the fullest extent '
                    'the law allows. Other tools, such as the Unlicense for '
                    'software or a simple public domain statement, can have a '
                    'similar effect, but read the exact wording.',
                'உருவாக்குநர்கள் காலம் முடிவதற்கு முன்பே தம் உரிமைகளைத் துறக்க '
                    'முடியும். CC0 பரவலாகப் பயன்படுத்தப்படும் பொது உரிமை '
                    'அர்ப்பணிப்பு: சட்டம் அனுமதிக்கும் முழு அளவுக்கு பதிப்புரிமை '
                    'மற்றும் தொடர்புடைய உரிமைகளை அது துறக்கிறது. மென்பொருளுக்கான '
                    'Unlicense அல்லது எளிய பொது உரிமை அறிக்கை போன்ற பிற கருவிகளும் '
                    'இதே விளைவைத் தரலாம்; ஆனால் அவற்றின் சரியான வாசகத்தைப் '
                    'படியுங்கள்.',
              ),
              LocalizedText(
                'A dedication usually applies only to the work the dedicator '
                    'owns. A museum can release its own photograph of an old '
                    'painting under CC0, but that does not change the status of '
                    'other photographs of the same painting or of the painting '
                    'itself in another country.',
                'ஒரு அர்ப்பணிப்பு பொதுவாக அதைச் செய்பவருக்குச் சொந்தமான '
                    'படைப்பிற்கு மட்டுமே பொருந்தும். ஒரு அருங்காட்சியகம் பழைய '
                    'ஓவியத்தின் தன் புகைப்படத்தை CC0-வின் கீழ் வெளியிடலாம்; ஆனால் '
                    'அதனால் அதே ஓவியத்தின் பிற புகைப்படங்களின் நிலையோ, மற்றொரு '
                    'நாட்டில் ஓவியத்தின் நிலையோ மாறாது.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'What was never protected',
              'எப்போதும் பாதுகாக்கப்படாதவை',
            ),
            paragraphs: [
              LocalizedText(
                'Some material is outside copyright from the start. Ideas, '
                    'procedures, methods of operation, facts, laws, court '
                    'decisions and purely informational data are common examples. '
                    'A description of a recipe may be protected as text, but the '
                    'basic method of cooking is not.',
                'சில பொருட்கள் தொடக்கத்திலிருந்தே பதிப்புரிமைக்கு வெளியே உள்ளன. '
                    'கருத்துகள், செயல்முறைகள், இயக்க முறைகள், உண்மைகள், சட்டங்கள், '
                    'நீதிமன்றத் தீர்ப்புகள் மற்றும் தூய தகவல் தரவுகள் பொதுவான '
                    'எடுத்துக்காட்டுகள். ஒரு சமையல் குறிப்பின் விளக்கம் உரையாக '
                    'பாதுகாக்கப்படலாம்; ஆனால் அடிப்படை சமையல் முறை '
                    'பாதுகாக்கப்படுவதில்லை.',
              ),
              LocalizedText(
                'Even when a work is in the public domain, other laws or rights '
                    'may still apply. Trademarks can protect a logo or brand '
                    'name, personality rights can limit commercial use of a '
                    'person’s image and privacy laws can apply to private '
                    'letters. A public domain book does not give you the right '
                    'to present a new translation as your own original work '
                    'without following the rules for translations.',
                'ஒரு படைப்பு பொது உரிமையில் இருந்தாலும், பிற சட்டங்கள் அல்லது '
                    'உரிமைகள் இன்னும் பொருந்தலாம். சின்னம் அல்லது பிராண்ட் பெயரை '
                    'வணிகச் சின்னச் சட்டம் பாதுகாக்கலாம்; ஒருவரின் உருவத்தை '
                    'வணிக ரீதியாகப் பயன்படுத்துவதை ஆளுமை உரிமைகள் கட்டுப்படுத்தலாம்; '
                    'தனிப்பட்ட கடிதங்களுக்குத் தனியுரிமைச் சட்டம் பொருந்தலாம். '
                    'பொது உரிமையில் உள்ள புத்தகத்தைப் புதிதாக மொழிபெயர்த்து, '
                    'மொழிபெயர்ப்புக்கான விதிகளைப் பின்பற்றாமல் அதை உங்கள் '
                    'சொந்த அசல் படைப்பாகக் காட்ட முடியாது.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'An author who died in 1950 may have works enter the public domain in '
              'countries with a life-plus-70-years term at the start of 2021. '
              'The same book could still be protected in a country with a longer '
              'term, so a worldwide reuse check is wise.',
          '1950-ஆம் ஆண்டு இறந்த ஒரு ஆசிரியரின் படைப்புகள், வாழ்நாள் மற்றும் 70 '
              'ஆண்டுகள் காலம் கொண்ட நாடுகளில் 2021 தொடக்கத்தில் பொது உரிமைக்கு '
              'வரலாம். அதே புத்தகம் நீண்ட காலம் கொண்ட நாட்டில் இன்னும் '
              'பாதுகாக்கப்படலாம்; எனவே உலகளாவிய மீள் பயன்பாட்டுக்கு சரிபார்ப்பது '
              'நல்லது.',
        ),
        takeaways: [
          LocalizedText(
            'Works enter the public domain mainly through expiry, dedication or '
                'because copyright never covered them.',
            'பதிப்புரிமைக் காலம் முடிதல், அர்ப்பணிப்பு அல்லது பதிப்புரிமை '
                'எப்போதும் பாதுகாக்காததால் படைப்புகள் பொது உரிமைக்கு வருகின்றன.',
          ),
          LocalizedText(
            'Public domain status can differ from country to country.',
            'பொது உரிமை நிலை நாட்டுக்கு நாடு வேறுபடலாம்.',
          ),
          LocalizedText(
            'Trademark, privacy and personality rights may still apply to public '
                'domain works.',
            'பொது உரிமைப் படைப்புகளுக்கும் வணிகச் சின்னம், தனியுரிமை மற்றும் '
                'ஆளுமை உரிமைகள் பொருந்தலாம்.',
          ),
        ],
      ),
      Lesson(
        id: 'public-domain-finding-and-using',
        title: LocalizedText(
          'Finding and Using Public Domain Works',
          'பொது உரிமைப் படைப்புகளைக் கண்டறிந்து பயன்படுத்துதல்',
        ),
        summary: LocalizedText(
          'Verify public domain status, avoid common traps and reuse free works '
              'responsibly.',
          'பொது உரிமை நிலையைச் சரிபார்த்து, பொதுவான பொறிகளைத் தவிர்த்து, '
              'சுதந்திரப் படைப்புகளைப் பொறுப்புடன் மீண்டும் பயன்படுத்துங்கள்.',
        ),
        minutes: 6,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Verifying the status',
              'நிலையைச் சரிபார்த்தல்',
            ),
            paragraphs: [
              LocalizedText(
                'Start with the original source, not a search result thumbnail. '
                    'Look for the creator’s death year, the publication date, the '
                    'country of origin and any statement about rights. Libraries, '
                    'museums, archives and government portals often publish '
                    'helpful rights notes, but a label such as “public domain” on '
                    'a random website is not proof.',
                'தேடல் முடிவின் சிறுபடத்திலிருந்து அல்ல, அசல் மூலத்திலிருந்து '
                    'தொடங்குங்கள். உருவாக்குநரின் இறப்பு ஆண்டு, வெளியீட்டுத் தேதி, '
                    'தோற்ற நாடு மற்றும் உரிமைகள் பற்றிய ஏதேனும் அறிக்கையைப் '
                    'பாருங்கள். நூலகங்கள், அருங்காட்சியகங்கள், காப்பகங்கள் மற்றும் '
                    'அரசாங்க தளங்கள் பெரும்பாலும் உதவிகரமான உரிமக் குறிப்புகளை '
                    'வெளியிடுகின்றன; ஆனால் தற்செயலான ஒரு வலைத்தளத்தில் உள்ள '
                    '“பொது உரிமை” என்ற குறிச்சொல் சான்று அல்ல.',
              ),
              LocalizedText(
                'Beware of modern editions, translations, annotations, colourised '
                    'films and restored recordings. A publisher may own new '
                    'copyright in the translation or the restored sound, even '
                    'though the underlying novel or composition is free. Use an '
                    'edition whose rights you have checked, or make your own '
                    'adaptation from a free source.',
                'நவீன பதிப்புகள், மொழிபெயர்ப்புகள், விளக்கக் குறிப்புகள், வண்ணம் '
                    'சேர்க்கப்பட்ட திரைப்படங்கள் மற்றும் மீட்டெடுக்கப்பட்ட '
                    'ஒலிப்பதிவுகளில் கவனமாக இருங்கள். அடிப்படை நாவல் அல்லது '
                    'இசைக்கோர்வை சுதந்திரமாக இருந்தாலும், மொழிபெயர்ப்பு அல்லது '
                    'மீட்டெடுக்கப்பட்ட ஒலியில் வெளியீட்டாளருக்குப் புதிய '
                    'பதிப்புரிமை இருக்கலாம். உரிமைகளைச் சரிபார்த்த பதிப்பைப் '
                    'பயன்படுத்துங்கள் அல்லது சுதந்திர மூலத்திலிருந்து உங்கள் '
                    'சொந்த மாற்றியமைப்பை உருவாக்குங்கள்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Public Domain Mark, CC0 and government works',
              'பொது உரிமைக் குறி, CC0 மற்றும் அரசாங்கப் படைப்புகள்',
            ),
            paragraphs: [
              LocalizedText(
                'CC0 is a legal tool used by a rights holder to waive rights. '
                    'The Public Domain Mark is only a label saying that a work is '
                    'believed to be free of copyright worldwide; it does not '
                    'create a licence or transfer anything. When you reuse a CC0 '
                    'work, you do not have to give credit, but doing so helps '
                    'others trace the source and shows respect for the creator.',
                'CC0 என்பது உரிமையாளர் தம் உரிமைகளைத் துறக்கப் பயன்படுத்தும் '
                    'சட்டக் கருவி. பொது உரிமைக் குறி (Public Domain Mark) என்பது '
                    'ஒரு படைப்பு உலகளவில் பதிப்புரிமை இல்லாதது என நம்பப்படுவதைக் '
                    'கூறும் அடையாளம் மட்டுமே; அது உரிமத்தை உருவாக்கவோ எதையும் '
                    'மாற்றவோ செய்யாது. CC0 படைப்பை மீண்டும் பயன்படுத்தும்போது '
                    'நன்றி கூற வேண்டிய கட்டாயம் இல்லை; ஆனால் நன்றி கூறுவது '
                    'மற்றவர்கள் மூலத்தைக் கண்டறிய உதவி, உருவாக்குநருக்கு மரியாதை '
                    'காட்டுகிறது.',
              ),
              LocalizedText(
                'Works produced by governments are not automatically public '
                    'domain everywhere. Many countries do not protect official '
                    'legislation and court decisions, and some exclude certain '
                    'government works, but others claim copyright on behalf of '
                    'the state or public bodies. Check the specific agency’s '
                    'terms and the law of that country before assuming a '
                    'government document or image is free to reuse.',
                'அரசாங்கங்கள் உருவாக்கும் படைப்புகள் எல்லா இடங்களிலும் தானாகவே '
                    'பொது உரிமைக்கு வருவதில்லை. பல நாடுகள் அதிகாரப்பூர்வ சட்டங்களையும் '
                    'நீதிமன்றத் தீர்ப்புகளையும் பாதுகாப்பதில்லை; சில அரசாங்கப் '
                    'படைப்புகளை விலக்குகின்றன; ஆனால் வேறு சில நாடுகள் அரசு '
                    'அல்லது பொது அமைப்புகளின் சார்பில் பதிப்புரிமை கோருகின்றன. '
                    'அரசு ஆவணமோ படமோ சுதந்திரமாக மீண்டும் பயன்படுத்தலாம் என்று '
                    'கருதுவதற்கு முன், சம்பந்தப்பட்ட அமைப்பின் நிபந்தனைகளையும் '
                    'அந்த நாட்டின் சட்டத்தையும் சரிபார்க்கவும்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Reusing public domain material responsibly',
              'பொது உரிமைப் பொருட்களைப் பொறுப்புடன் மீண்டும் பயன்படுத்துதல்',
            ),
            paragraphs: [
              LocalizedText(
                'You may copy, publish, translate, remix and sell public domain '
                    'works without asking permission. You can also claim '
                    'copyright in your own original changes — for example a new '
                    'translation, arrangement or annotated edition — but you '
                    'cannot stop others from using the underlying public domain '
                    'work in their own versions.',
                'பொது உரிமைப் படைப்புகளை அனுமதி கேட்காமல் நகலெடுக்கலாம், '
                    'வெளியிடலாம், மொழிபெயர்க்கலாம், மறுகலவை செய்யலாம் மற்றும் '
                    'விற்கலாம். உங்கள் சொந்த அசல் மாற்றங்களுக்கு — எடுத்துக்காட்டாக '
                    'புதிய மொழிபெயர்ப்பு, இசையமைப்பு அல்லது விளக்கக் குறிப்புகள் '
                    'சேர்ந்த பதிப்பு — பதிப்புரிமை கோரலாம்; ஆனால் அடிப்படை பொது '
                    'உரிமைப் படைப்பை மற்றவர்கள் தம் பதிப்புகளில் பயன்படுத்துவதைத் '
                    'தடுக்க முடியாது.',
              ),
              LocalizedText(
                'Good practice is to note the source, the creator if known and '
                    'why you believe the work is free. Avoid presenting someone '
                    'else’s public domain work as your own creation, and check '
                    'that any photographs of artworks, scans or recordings you '
                    'actually download are themselves free — the underlying '
                    'artwork being old does not always make the digital file '
                    'open.',
                'மூலத்தையும், தெரிந்தால் உருவாக்குநரையும், படைப்பு ஏன் '
                    'சுதந்திரமானது என்பதையும் குறிப்பது நல்ல நடைமுறை. பிறரின் '
                    'பொது உரிமைப் படைப்பை உங்கள் சொந்த படைப்பாகக் காட்டுவதைத் '
                    'தவிர்க்கவும்; நீங்கள் பதிவிறக்கும் ஓவியப் புகைப்படங்கள், '
                    'ஸ்கேன்கள் அல்லது ஒலிப்பதிவுகள் தாமே சுதந்திரமானவையா என்பதைச் '
                    'சரிபார்க்கவும் — அடிப்படை ஓவியம் பழையது என்பதால் அதன் '
                    'டிஜிட்டல் கோப்பும் எப்போதும் திறந்ததாகிவிடாது.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'A community theatre wants to stage an 1800s play. The script is in '
              'the public domain, but a recent translation and a publisher’s '
              'annotated edition may still be protected. The group uses an old '
              'edition or commissions its own translation.',
          'ஒரு சமூக நாடகக் குழு 1800-களின் நாடகத்தை நடத்த விரும்புகிறது. '
              'நாடக உரை பொது உரிமையில் உள்ளது; ஆனால் சமீபத்திய மொழிபெயர்ப்பும் '
              'வெளியீட்டாளரின் விளக்கக் குறிப்பு பதிப்பும் இன்னும் '
              'பாதுகாக்கப்படலாம். அந்தக் குழு பழைய பதிப்பைப் பயன்படுத்துகிறது '
              'அல்லது தனக்கென புதிய மொழிபெயர்ப்பை உருவாக்குகிறது.',
        ),
        takeaways: [
          LocalizedText(
            'Verify rights at the original source and check the country whose '
                'law applies.',
            'அசல் மூலத்தில் உரிமைகளைச் சரிபார்த்து, பொருந்தும் நாட்டின் சட்டத்தைக் '
                'கவனிக்கவும்.',
          ),
          LocalizedText(
            'Modern translations, annotations and restorations may carry new '
                'copyright.',
            'நவீன மொழிபெயர்ப்புகள், விளக்கக் குறிப்புகள் மற்றும் மீட்டெடுப்புகளில் '
                'புதிய பதிப்புரிமை இருக்கலாம்.',
          ),
          LocalizedText(
            'You can build on public domain works, but you cannot control the '
                'underlying work itself.',
            'பொது உரிமைப் படைப்புகளை அடிப்படையாகக் கொண்டு புதிதாக உருவாக்கலாம்; '
                'ஆனால் அடிப்படைப் படைப்பையே கட்டுப்படுத்த முடியாது.',
          ),
        ],
      ),
    ],
  ),
  LearningModule(
    id: LearningModuleId.sharingYourWork,
    topic: null,
    title: LocalizedText('Sharing Your Own Work', 'உங்கள் படைப்பைப் பகிர்தல்'),
    description: LocalizedText(
      'Choose an open licence for your own creations and share them the right '
          'way.',
      'உங்கள் சொந்த படைப்புகளுக்கு திறந்த உரிமத்தைத் தேர்ந்தெடுத்து, சரியான '
          'முறையில் பகிருங்கள்.',
    ),
    lessons: [
      Lesson(
        id: 'sharing-your-work-open-licences',
        title: LocalizedText(
          'Sharing Your Own Work with Open Licences',
          'திறந்த உரிமங்களுடன் உங்கள் படைப்பைப் பகிர்தல்',
        ),
        summary: LocalizedText(
          'Decide what others may do with your work, check ownership and apply '
              'a licence correctly.',
          'உங்கள் படைப்பைக் கொண்டு மற்றவர்கள் என்ன செய்யலாம் என்பதை முடிவு '
              'செய்து, உரிமையைச் சரிபார்த்து, உரிமத்தைச் சரியாகப் பயன்படுத்துங்கள்.',
        ),
        minutes: 7,
        sections: [
          LessonSection(
            heading: LocalizedText(
              'Deciding how open to be',
              'எந்த அளவு திறந்ததாக இருக்க வேண்டும் என முடிவு செய்தல்',
            ),
            paragraphs: [
              LocalizedText(
                'An open licence lets others reuse your work without asking '
                    'each time, as long as they follow the conditions you chose. '
                    'Before picking one, ask what you want to allow. CC BY allows '
                    'sharing and adaptation, including commercially, with credit. '
                    'Adding NC removes commercial use; adding ND removes '
                    'adaptations; adding SA requires adaptations to stay under '
                    'the same licence. CC0 goes further and gives up copyright '
                    'as far as the law permits.',
                'திறந்த உரிமம் என்பது நீங்கள் தேர்ந்தெடுத்த நிபந்தனைகளைப் '
                    'பின்பற்றும் வரை, மற்றவர்கள் ஒவ்வொரு முறையும் கேட்காமல் உங்கள் '
                    'படைப்பை மீண்டும் பயன்படுத்த அனுமதிக்கிறது. ஒன்றைத் '
                    'தேர்ந்தெடுக்கும் முன், எதை அனுமதிக்க விரும்புகிறீர்கள் என்று '
                    'கேளுங்கள். CC BY நன்றி கூறி பகிர்வையும் மாற்றியமைப்பையும் '
                    'வணிக ரீதியாக உட்பட அனுமதிக்கிறது. NC சேர்ந்தால் வணிக '
                    'பயன்பாடு நீங்கும்; ND சேர்ந்தால் மாற்றியமைப்புகள் நீங்கும்; '
                    'SA சேர்ந்தால் மாற்றியமைப்புகளும் அதே உரிமத்தில் இருக்க '
                    'வேண்டும். CC0 இன்னும் முன்னால் சென்று, சட்டம் அனுமதிக்கும் '
                    'அளவுக்கு பதிப்புரிமையைத் துறக்கிறது.',
              ),
              LocalizedText(
                'There is no single best licence. A classroom handout, a photo '
                    'you want widely shared and a software library may need '
                    'different choices. Think about whether you want commercial '
                    'use, whether remixes are welcome and whether you want '
                    'future versions to remain open. Write a short note '
                    'explaining your choice so users understand your intent.',
                'ஒரே சிறந்த உரிமம் என்று எதுவும் இல்லை. வகுப்பறை கையேடு, பரவலாக '
                    'பகிர விரும்பும் புகைப்படம் மற்றும் மென்பொருள் நூலகம் ஆகியவை '
                    'வேறுவேறு தேர்வுகளைத் தேவைப்படுத்தலாம். வணிக பயன்பாட்டை '
                    'விரும்புகிறீர்களா, மறுகலவைகளை வரவேற்கிறீர்களா, எதிர்கால '
                    'பதிப்புகளும் திறந்ததாக இருக்க வேண்டுமா என்று யோசியுங்கள். '
                    'பயனர்கள் உங்கள் நோக்கத்தைப் புரிந்து கொள்ள உங்கள் தேர்வை '
                    'விளக்கும் சிறு குறிப்பை எழுதுங்கள்.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Making sure you own the rights',
              'உங்களுக்கு உரிமை இருப்பதை உறுதிப்படுத்துதல்',
            ),
            paragraphs: [
              LocalizedText(
                'You can only license what you own or have permission to '
                    'license. If your video uses commercial music, stock footage '
                    'or a friend’s photograph, those parts are not covered by '
                    'your CC licence unless the rights holder agreed. Check '
                    'employment or client agreements too: work you created for '
                    'an employer or under a commission may belong to someone '
                    'else.',
                'நீங்கள் சொந்தமாகக் கொண்டிருப்பதையோ உரிமம் வழங்க அனுமதி '
                    'பெற்றிருப்பதையோ மட்டுமே உரிமம் செய்ய முடியும். உங்கள் '
                    'வீடியோவில் வணிக இசை, பட உரிமக் காட்சிகள் அல்லது நண்பரின் '
                    'புகைப்படம் இருந்தால், உரிமையாளர் ஒப்புக்கொள்ளாத வரை அந்த '
                    'பகுதிகள் உங்கள் CC உரிமத்தில் வராது. வேலைவாய்ப்பு அல்லது '
                    'வாடிக்கையாளர் ஒப்பந்தங்களையும் சரிபார்க்கவும்: முதலாளிக்காகவோ '
                    'ஒப்பந்தத்தின் கீழோ உருவாக்கிய படைப்பு வேறொருவருக்குச் '
                    'சொந்தமாக இருக்கலாம்.',
              ),
              LocalizedText(
                'If your work includes third-party material, replace it with '
                    'your own or openly licensed assets, get written permission, '
                    'or clearly exclude those parts from the licence and explain '
                    'what users must check. Be honest about AI-generated content '
                    'as well: rules about copyright in purely machine-generated '
                    'material are still developing and differ by country.',
                'உங்கள் படைப்பில் மூன்றாம் தரப்பு பொருள் இருந்தால், அதை உங்கள் '
                    'சொந்த அல்லது திறந்த உரிமம் கொண்ட பொருட்களால் மாற்றுங்கள், '
                    'எழுத்துப் பூர்வ அனுமதி பெறுங்கள், அல்லது அந்தப் பகுதிகளை '
                    'உரிமத்திலிருந்து தெளிவாக விலக்கி, பயனர்கள் எதைச் '
                    'சரிபார்க்க வேண்டும் என்பதை விளக்குங்கள். AI உருவாக்கிய '
                    'உள்ளடக்கத்தைப் பற்றியும் நேர்மையாக இருங்கள்: முழுக்க '
                    'இயந்திரம் உருவாக்கிய பொருளின் பதிப்புரிமை விதிகள் இன்னும் '
                    'வளர்ந்து வருகின்றன; நாடுகளுக்கு இடையே வேறுபடுகின்றன.',
              ),
            ],
          ),
          LessonSection(
            heading: LocalizedText(
              'Applying and communicating your licence',
              'உங்கள் உரிமத்தைப் பயன்படுத்தி அறிவித்தல்',
            ),
            paragraphs: [
              LocalizedText(
                'Put the licence where people will see it near the work: on the '
                    'download page, in the file metadata, on the first slide or '
                    'in the video description. Include the licence name and '
                    'version with a link to its deed, and a suggested attribution '
                    'line so users can credit you correctly. For a website or '
                    'collection, a clear licensing statement can cover many '
                    'works at once.',
                'உரிமத்தை மக்கள் படைப்பிற்கு அருகில் காணுமிடத்தில் வைக்கவும்: '
                    'பதிவிறக்கப் பக்கம், கோப்பு மெட்டாடேட்டா, முதல் ஸ்லைடு அல்லது '
                    'வீடியோ விளக்கப்பகுதி. உரிமத்தின் பெயரையும் பதிப்பையும் அதன் '
                    'விளக்கப் பக்கத்திற்கான இணைப்புடன் சேர்க்கவும்; பயனர்கள் '
                    'சரியாக நன்றி கூற பரிந்துரைக்கப்பட்ட நன்றி வரியையும் '
                    'வழங்கவும். வலைத்தளம் அல்லது தொகுப்பிற்கு, தெளிவான உரிம '
                    'அறிக்கை ஒன்றே பல படைப்புகளை உள்ளடக்கலாம்.',
              ),
              LocalizedText(
                'Remember that a CC licence cannot be revoked. You may stop '
                    'sharing the work or release a new version under different '
                    'terms, but anyone who already received a copy under the '
                    'original licence may keep using it under those terms. Keep '
                    'a copy of the original version and its licence so you can '
                    'show exactly what was granted.',
                'CC உரிமத்தைத் திரும்பப் பெற முடியாது என்பதை நினைவில் கொள்ளுங்கள். '
                    'படைப்பைப் பகிர்வதை நிறுத்தலாம் அல்லது புதிய பதிப்பை வேறு '
                    'நிபந்தனைகளில் வெளியிடலாம்; ஆனால் முந்தைய உரிமத்தின் கீழ் '
                    'ஏற்கனவே நகல் பெற்றவர்கள் அதே நிபந்தனைகளில் தொடர்ந்து '
                    'பயன்படுத்தலாம். என்ன வழங்கப்பட்டது என்பதைக் காட்ட அசல் '
                    'பதிப்பையும் அதன் உரிமத்தையும் நகலெடுத்து வைத்திருங்கள்.',
              ),
            ],
          ),
        ],
        example: LocalizedText(
          'A photographer uploads a high-resolution image of birds to a sharing '
              'site and chooses CC BY 4.0. The caption includes a suggested '
              'credit line and a licence link. A magazine may publish the photo '
              'commercially after printing the credit and licence.',
          'ஒரு புகைப்படக் கலைஞர் பறவைகளின் உயர்தரப் படத்தைப் பகிர்வுத் '
              'தளத்தில் பதிவேற்றி CC BY 4.0-ஐத் தேர்ந்தெடுக்கிறார். விளக்கக் '
              'குறிப்பில் பரிந்துரைக்கப்பட்ட நன்றி வரியும் உரிம இணைப்பும் '
              'இடம்பெற்றுள்ளன. ஒரு பத்திரிகை நன்றியையும் உரிமத்தையும் '
              'அச்சிட்டு, அந்தப் புகைப்படத்தை வணிக ரீதியாக வெளியிடலாம்.',
        ),
        takeaways: [
          LocalizedText(
            'Choose licence conditions that match how you want your work reused.',
            'உங்கள் படைப்பை எவ்வாறு மீண்டும் பயன்படுத்த விரும்புகிறீர்களோ '
                'அதற்கேற்ற உரிம நிபந்தனைகளைத் தேர்வு செய்யுங்கள்.',
          ),
          LocalizedText(
            'Only license rights you own, and account for third-party content.',
            'உங்களுக்குச் சொந்தமான உரிமைகளை மட்டுமே உரிமம் செய்யுங்கள்; '
                'மூன்றாம் தரப்பு உள்ளடக்கத்தைக் கணக்கில் கொள்ளுங்கள்.',
          ),
          LocalizedText(
            'Make the licence and a suggested credit easy to find, and remember '
                'it cannot be revoked.',
            'உரிமத்தையும் பரிந்துரைக்கப்பட்ட நன்றியையும் எளிதில் கண்டறிய '
                'வைக்கவும்; அதைத் திரும்பப் பெற முடியாது என்பதை நினைவில் '
                'கொள்ளுங்கள்.',
          ),
        ],
      ),
    ],
  ),
];
