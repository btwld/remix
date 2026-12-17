import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/catalog_story.dart';
import '../domain/models/preview_settings.dart';
import '../ui/features/shell/views/catalog_shell.dart';
import '../ui/features/story/views/story_view.dart';

/// Builds the catalog's router: one route per story, at `/<story id>`.
///
/// `/` goes to the first story. The URL owns every value: knob values and
/// preview settings live in the query (`/button?variant=outline&theme=light`),
/// and a change navigates to a new URL, which rebuilds the story's page. The
/// sidebar sits in a `ShellRoute`, so it stays mounted while stories change.
///
/// [stories] must not be empty and every id must be unique.
GoRouter buildCatalogRouter(
  List<CatalogStory> stories, {
  String? initialLocation,
}) {
  if (stories.isEmpty) {
    throw ArgumentError.value(stories, 'stories', 'must not be empty');
  }
  final byId = <String, CatalogStory>{};
  for (final story in stories) {
    if (byId.containsKey(story.id)) {
      throw ArgumentError.value(
        story.id,
        'stories',
        'contains the story id more than once',
      );
    }
    byId[story.id] = story;
  }
  final navigatorKey = GlobalKey<NavigatorState>();
  late final GoRouter router;

  // The URL holds the open story's values. These hold what it can't: every
  // story's knob values, so the tree reopens a story as it was left, and the
  // latest preview settings. Both are updated before navigating, so a second
  // change made before navigation lands builds on the first.
  final knobs = <String, Map<String, String>>{};
  var preview = const PreviewSettings();

  // The URL of [storyId] with its knob values and the preview settings,
  // such as `/button?variant=outline&theme=light`.
  String locationOf(String storyId) {
    final query = {...?knobs[storyId], ...preview.toQuery()};

    return Uri(
      path: '/$storyId',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  // Puts the current values of [storyId] in the URL. Router.neglect keeps
  // this out of the browser history, so Back leaves the story instead of
  // undoing every keystroke.
  void show(String storyId) => Router.neglect(
    navigatorKey.currentContext!,
    () => router.go(locationOf(storyId)),
  );

  final home = locationOf(stories.first.id);

  return router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: initialLocation ?? home,
    routes: [
      GoRoute(path: '/', redirect: (context, state) => home),
      ShellRoute(
        pageBuilder: (context, state, child) => NoTransitionPage<void>(
          child: CatalogShell(
            stories: stories,
            selectedId: state.uri.pathSegments.firstOrNull,
            onSelect: (storyId) => router.go(locationOf(storyId)),
            child: child,
          ),
        ),
        routes: [
          GoRoute(
            path: '/:storyId',
            pageBuilder: (context, state) {
              final storyId = state.pathParameters['storyId']!;
              final story = byId[storyId];
              if (story == null) {
                return NoTransitionPage<void>(
                  key: state.pageKey,
                  child: StoryNotFound(storyId: storyId),
                );
              }
              final query = state.uri.queryParameters;
              preview = PreviewSettings.fromQuery(query);
              final values = {
                for (final MapEntry(:key, :value) in query.entries)
                  if (!PreviewSettings.reservedKeys.contains(key)) key: value,
              };
              knobs[storyId] = values;

              return NoTransitionPage<void>(
                key: state.pageKey,
                child: StoryView(
                  story: story,
                  knobs: values,
                  onKnobChanged: (name, value) {
                    final current = knobs[storyId] ?? const {};
                    if (current[name] == value) return;
                    final next = {...current};
                    if (value == null) {
                      next.remove(name);
                    } else {
                      next[name] = value;
                    }
                    knobs[storyId] = next;
                    show(storyId);
                  },
                  preview: preview,
                  onPreviewChanged: (settings) {
                    preview = settings;
                    show(storyId);
                  },
                ),
              );
            },
          ),
        ],
      ),
    ],
  );
}
