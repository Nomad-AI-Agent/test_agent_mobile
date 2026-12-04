/// Which illustration an onboarding page shows.
enum OnboardingVisual { intro, url, explore, live, report }

class OnboardingPageModel {
  /// Translation keys (LocaleKeys); translated where they are shown.
  ///
  /// [eyebrow] is the small label above the title, e.g. "01 — NO SETUP".
  final String eyebrow;
  final String title;
  final String description;
  final OnboardingVisual visual;

  const OnboardingPageModel({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.visual,
  });
}
