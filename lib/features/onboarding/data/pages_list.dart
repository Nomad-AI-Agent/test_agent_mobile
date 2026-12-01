import 'package:test_agent_mobile/features/onboarding/data/onboarding_page_model.dart';

const List<OnboardingPageModel> pages = [
  OnboardingPageModel(
    eyebrow: 'WELCOME TO NOMAD',
    title: 'Your AI tester\nthat never sleeps',
    description:
        'Nomad is an AI agent that tests your web app the way a real person '
        'would, and tells you exactly what broke.',
    visual: OnboardingVisual.intro,
  ),
  OnboardingPageModel(
    eyebrow: '01 — NO SETUP',
    title: 'Just paste a URL',
    description:
        'No config files, no brittle selectors. Give Nomad a link and it '
        'takes it from there.',
    visual: OnboardingVisual.url,
  ),
  OnboardingPageModel(
    eyebrow: '02 — REAL USER BEHAVIOUR',
    title: 'Explores like a human',
    description:
        'Nomad reads the interface, walks through your user journeys and '
        'validates every step with the patience of a careful tester.',
    visual: OnboardingVisual.explore,
  ),
  OnboardingPageModel(
    eyebrow: '03 — LIVE RUNS',
    title: 'Watch every run live',
    description:
        'Follow each step as it happens and see pass or fail status '
        'the moment it is known.',
    visual: OnboardingVisual.live,
  ),
  OnboardingPageModel(
    eyebrow: '04 — CLEAR VERDICTS',
    title: 'Reports your team\ncan act on',
    description:
        'Screenshots, logs and a clear verdict for every run, so you can '
        'triage faster without drowning in noise.',
    visual: OnboardingVisual.report,
  ),
];
