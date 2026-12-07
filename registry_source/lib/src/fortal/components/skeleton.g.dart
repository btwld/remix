// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skeleton.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal Skeleton recipe: a block of the border color mixed 38% into
/// the surface, with 14px corners, that dims to 52% and back every 1.8s on an
/// ease-in-out and rests after 11 cycles. When loading ends, the content
/// fades in over 200ms as it rises 4px.
class FortalSkeleton extends StatelessWidget {
  const FortalSkeleton({
    super.key,
    this.style = const SkeletonStyler.create(),
    this.child,
    this.loading = true,
  });

  final SkeletonStyler style;

  final Widget? child;

  final bool loading;

  @override
  Widget build(BuildContext _) {
    return RemixSkeleton(
      style: fortalSkeletonStyle(style: style),
      loading: loading,
      child: child,
    );
  }
}
