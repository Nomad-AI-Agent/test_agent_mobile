import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/features/onboarding/data/onboarding_page_model.dart';

const List<OnboardingPageModel> pages = [
  OnboardingPageModel(
    eyebrow: LocaleKeys.onboarding_pages_intro_eyebrow,
    title: LocaleKeys.onboarding_pages_intro_title,
    description: LocaleKeys.onboarding_pages_intro_description,
    visual: OnboardingVisual.intro,
  ),
  OnboardingPageModel(
    eyebrow: LocaleKeys.onboarding_pages_url_eyebrow,
    title: LocaleKeys.onboarding_pages_url_title,
    description: LocaleKeys.onboarding_pages_url_description,
    visual: OnboardingVisual.url,
  ),
  OnboardingPageModel(
    eyebrow: LocaleKeys.onboarding_pages_explore_eyebrow,
    title: LocaleKeys.onboarding_pages_explore_title,
    description: LocaleKeys.onboarding_pages_explore_description,
    visual: OnboardingVisual.explore,
  ),
  OnboardingPageModel(
    eyebrow: LocaleKeys.onboarding_pages_live_eyebrow,
    title: LocaleKeys.onboarding_pages_live_title,
    description: LocaleKeys.onboarding_pages_live_description,
    visual: OnboardingVisual.live,
  ),
  OnboardingPageModel(
    eyebrow: LocaleKeys.onboarding_pages_report_eyebrow,
    title: LocaleKeys.onboarding_pages_report_title,
    description: LocaleKeys.onboarding_pages_report_description,
    visual: OnboardingVisual.report,
  ),
];
