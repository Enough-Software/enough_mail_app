import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../enough_mail_app.dart';
import '../adaptive_widgets.dart';
import '../settings/theme/icon_service.dart';
import '../widgets/legalese.dart';

/// Displays a welcome screen
class WelcomeScreen extends ConsumerWidget {
  /// Creates a [WelcomeScreen]
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ref.text;
    final pages = _buildPages(context, localizations);
    final defaultColor = ref.watch(defaultColorSeedProvider);

    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: defaultColor is MaterialColor
            ? defaultColor
            : Colors.green,
      ),
      child: SafeArea(
        child: AdaptiveRootScaffold(
          body: IntroductionScreen(
            pages: pages,
            dotsDecorator: const DotsDecorator(activeColor: Colors.white),
            done: Text(localizations.actionDone),
            onDone: () {
              context.goNamed(Routes.accountAdd);
            },
            next: Text(localizations.actionNext),
            skip: Text(localizations.actionSkip),
            showSkipButton: true,
          ),
        ),
      ),
    ); //Material App
  }

  List<PageViewModel> _buildPages(
    BuildContext context,
    AppLocalizations localizations,
  ) => [
    PageViewModel(
      title: localizations.welcomePanel1Title,
      body: localizations.welcomePanel1Text,
      image: _buildImage('assets/images/maily.png'),
      decoration: PageDecoration(pageColor: Colors.green[700]),
      footer: _buildFooter(context, localizations),
    ),
    PageViewModel(
      title: localizations.welcomePanel2Title,
      body: localizations.welcomePanel2Text,
      image: _buildImage('assets/images/mailboxes.jpeg'),
      decoration: const PageDecoration(pageColor: Color(0xff543226)),
      footer: _buildFooter(context, localizations),
    ),
    PageViewModel(
      title: localizations.welcomePanel3Title,
      body: localizations.welcomePanel3Text,
      image: _buildImage('assets/images/swipe_press.jpeg'),
      decoration: const PageDecoration(pageColor: Color(0xff761711)),
      footer: _buildFooter(context, localizations),
    ),
    PageViewModel(
      title: localizations.welcomePanel4Title,
      body: localizations.welcomePanel4Text,
      image: _buildImage('assets/images/drawing.jpeg'),
      footer: _buildFooter(context, localizations),
    ),
  ];

  Widget _buildImage(String asset) {
    const borderRadius = BorderRadius.all(Radius.circular(16));

    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        asset,
        height: 200,
        fit: BoxFit.cover,
        package: 'enough_mail_app',
      ),
    );
  }

  Widget _buildFooter(BuildContext context, AppLocalizations localizations) =>
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Shimmer(
              duration: const Duration(seconds: 4),
              interval: const Duration(seconds: 6),
              child: AdaptiveFilledButtonIcon(
                icon: Icon(IconService.instance.email),
                label: Center(child: Text(localizations.welcomeActionSignIn)),
                onPressed: () {
                  context.goNamed(Routes.accountAdd);
                },
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Legalese(),
          ),
        ],
      );
}
