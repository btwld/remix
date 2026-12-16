/// Component catalog for Remix design systems.
///
/// A catalog is a shell (story tree, canvas and knobs panel) around
/// [CatalogStory] entries, routed with go_router so every story has a URL.
/// Stories are hand-written for now; `remix catalog sync` will generate them
/// from installed registry items.
library;

export 'src/domain/models/catalog_story.dart';
export 'src/domain/models/knobs.dart' show Knobs;
export 'src/ui/catalog_app.dart';
export 'src/ui/features/story/views/preview_frame.dart'
    show CatalogThemeBuilder;
