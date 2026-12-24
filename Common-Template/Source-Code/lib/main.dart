import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_strings.dart';
import 'screens/welcome_screen.dart';
import 'services/assessment_scope.dart';
import 'services/assessment_service.dart';
import 'services/auth_scope.dart';
import 'services/auth_service.dart';
import 'services/content_scope.dart';
import 'services/content_service.dart';
import 'services/feedback_scope.dart';
import 'services/feedback_service.dart';
import 'services/library_scope.dart';
import 'services/library_service.dart';
import 'services/locale_controller.dart';
import 'services/locale_scope.dart';
import 'services/progress_scope.dart';
import 'services/progress_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    LicensiaApp(
      authService: AuthService(prefs),
      localeController: LocaleController(prefs),
      assessmentService: AssessmentService(prefs),
      progressService: ProgressService(prefs),
      libraryService: LibraryService(prefs),
      feedbackService: FeedbackService(prefs),
      contentService: ContentService(prefs),
    ),
  );
}

class LicensiaApp extends StatefulWidget {
  const LicensiaApp({
    super.key,
    required this.authService,
    this.localeController,
    this.assessmentService,
    this.progressService,
    this.libraryService,
    this.feedbackService,
    this.contentService,
  });

  final AuthService authService;
  final LocaleController? localeController;
  final AssessmentService? assessmentService;
  final ProgressService? progressService;
  final LibraryService? libraryService;
  final FeedbackService? feedbackService;
  final ContentService? contentService;

  @override
  State<LicensiaApp> createState() => _LicensiaAppState();
}

class _LicensiaAppState extends State<LicensiaApp> {
  late final LocaleController _localeController =
      widget.localeController ?? LocaleController();
  late final AssessmentService _assessmentService =
      widget.assessmentService ?? AssessmentService();
  late final ProgressService _progressService =
      widget.progressService ?? ProgressService();
  late final LibraryService _libraryService =
      widget.libraryService ?? LibraryService();
  late final FeedbackService _feedbackService =
      widget.feedbackService ?? FeedbackService();
  late final ContentService _contentService =
      widget.contentService ?? ContentService();
  late final bool _ownsController = widget.localeController == null;

  @override
  void dispose() {
    if (_ownsController) _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      auth: widget.authService,
      child: LocaleScope(
        controller: _localeController,
        child: AssessmentScope(
          service: _assessmentService,
          child: ProgressScope(
            service: _progressService,
            child: LibraryScope(
              service: _libraryService,
              child: FeedbackScope(
                service: _feedbackService,
                child: ContentScope(
                  service: _contentService,
                  child: ListenableBuilder(
                    listenable: _localeController,
                    builder: (context, _) {
                      return MaterialApp(
                        title: 'LICENSIA',
                        debugShowCheckedModeBanner: false,
                        theme: AppTheme.light(),
                        darkTheme: AppTheme.dark(),
                        themeMode: ThemeMode.system,
                        locale: _localeController.locale,
                        supportedLocales: LocaleController.supportedLocales,
                        localizationsDelegates: [
                          AppStrings.delegate,
                          ...GlobalMaterialLocalizations.delegates,
                        ],
                        home: const WelcomeScreen(),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
