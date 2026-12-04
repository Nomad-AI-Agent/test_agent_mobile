import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/create_project_fab.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/project_screen_header.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/projects_list_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/design/widgets/search/collapsible_search.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/project_provider.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  bool _searchOpen = false;

  void _setQuery(String q) =>
      ref.read(projectSearchQueryProvider.notifier).set(q);

  void _toggleSearch() {
    setState(() => _searchOpen = !_searchOpen);
    if (!_searchOpen) {
      _setQuery(''); // closing search also clears it
      FocusScope.of(context).unfocus();
    }
  }

  void _clearSearch() {
    _setQuery('');
    setState(() => _searchOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      floatingActionButton: const CreateProjectFab(),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
              child: Column(
                children: [
                  ProjectsScreenHeader(
                    isSearchOpen: _searchOpen,
                    onToggleSearch: _toggleSearch,
                  ),
                  CollapsibleSearch(
                    isOpen: _searchOpen,
                    hint: context.tr(LocaleKeys.projects_searchHint),
                    onChanged: _setQuery,
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Expanded(child: ProjectsListView(onClearSearch: _clearSearch)),
          ],
        ),
      ),
    );
  }
}
