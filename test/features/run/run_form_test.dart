import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/core/storage/shared_prefs_provider.dart';
import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';
import 'package:test_agent_mobile/features/projects/domain/entities/projects_result.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/notifiers/get_projects_notifier.dart';
import 'package:test_agent_mobile/features/run/data/recent_urls_store.dart';
import 'package:test_agent_mobile/features/run/presentation/logic/run_form_notifier.dart';

/// Projects list without the network; [set] simulates a reload.
class _FakeProjects extends ProjectsListNotifier {
  _FakeProjects(this._initial);
  final List<ProjectModel> _initial;

  @override
  Future<ProjectsResult> build() async =>
      ProjectsResult(projects: _initial, source: ProjectsSource.network);

  void set(List<ProjectModel> projects) => state = AsyncData(
    ProjectsResult(projects: projects, source: ProjectsSource.network),
  );
}

ProjectModel _project(String id) =>
    ProjectModel(id: id, name: id, createdAt: DateTime(2026));

void main() {
  late ProviderContainer container;
  late RunFormNotifier form;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        projectsListProvider.overrideWith(
          () => _FakeProjects([_project('p1')]),
        ),
      ],
    );
    addTearDown(container.dispose);
    form = container.read(runFormProvider.notifier);
  });

  test(
    'launching without a URL points at the URL field, sends nothing',
    () async {
      form.setStory('User logs in');

      expect(await form.submit(), isNull);
      expect(
        container.read(runFormProvider).urlError,
        LocaleKeys.run_errors_urlMissing,
      );

      form.setUrl('not a url');
      expect(
        container.read(runFormProvider).urlError,
        isNull,
      ); // editing clears it
      expect(await form.submit(), isNull);
      expect(
        container.read(runFormProvider).urlError,
        LocaleKeys.run_errors_urlInvalid,
      );
    },
  );

  test(
    'a role target without a URL is flagged, not silently dropped',
    () async {
      form
        ..setStory('Admin approves an order')
        ..setMultiRole(true);
      final first = container.read(runFormProvider).targets.single.id;
      form
        ..updateTarget(first, url: 'shop.com', role: 'buyer')
        ..addTarget();
      final second = container.read(runFormProvider).targets.last.id;
      form.updateTarget(second, role: 'admin');

      expect(await form.submit(), isNull);
      expect(container.read(runFormProvider).targetErrors, {
        second: LocaleKeys.run_errors_targetUrlMissing,
      });
    },
  );

  test('clearing after a launch empties the inputs but keeps the project', () {
    form
      ..setProject('p1')
      ..setUrl('shop.com')
      ..setStory('Checkout works')
      ..clearAfterLaunch();

    final state = container.read(runFormProvider);
    expect(state.url, isEmpty);
    expect(state.userStory, isEmpty);
    expect(state.targets, hasLength(1));
    expect(state.selectedProjectId, 'p1');
  });

  test('a selected project deleted elsewhere is unselected', () async {
    await container.read(projectsListProvider.future);
    form.setProject('p1');

    (container.read(projectsListProvider.notifier) as _FakeProjects).set([
      _project('p2'),
    ]);

    expect(container.read(runFormProvider).selectedProjectId, isNull);
  });

  test('recent URLs: newest first, no duplicates, at most five', () async {
    final store = container.read(recentUrlsStoreProvider);
    await store.remember(['https://a.com']);
    await store.remember(['https://b.com', 'https://c.com']);
    await store.remember(['https://a.com']);
    expect(store.urls, ['https://a.com', 'https://b.com', 'https://c.com']);

    for (final u in ['d', 'e', 'f']) {
      await store.remember(['https://$u.com']);
    }
    expect(store.urls, hasLength(RecentUrlsStore.maxUrls));
    expect(store.urls.first, 'https://f.com');
  });

  test('a local address is refused with its own message', () async {
    form
      ..setStory('User logs in')
      ..setUrl('localhost:3000');

    expect(await form.submit(), isNull);
    expect(
      container.read(runFormProvider).urlError,
      LocaleKeys.run_errors_urlNotPublic,
    );
  });

  test(
    'the unfinished form comes back after a restart, launched one does not',
    () async {
      form
        ..setProject('p1')
        ..setMultiRole(true);
      final id = container.read(runFormProvider).targets.single.id;
      form
        ..updateTarget(id, url: 'shop.com', role: 'buyer')
        ..setStory('Buyer pays');

      // A fresh container over the same storage = the app reopened.
      final prefs = await SharedPreferences.getInstance();
      ProviderContainer reopen() {
        final c = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            projectsListProvider.overrideWith(
              () => _FakeProjects([_project('p1')]),
            ),
          ],
        );
        addTearDown(c.dispose);
        return c;
      }

      final restored = reopen().read(runFormProvider);
      expect(restored.selectedProjectId, 'p1');
      expect(restored.multiRoleEnabled, isTrue);
      expect(restored.userStory, 'Buyer pays');
      expect(restored.targets.single.url, 'shop.com');
      expect(restored.targets.single.role, 'buyer');

      form.clearAfterLaunch();
      expect(reopen().read(runFormProvider).userStory, isEmpty);
    },
  );
}
