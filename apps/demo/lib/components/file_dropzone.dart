import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'File Dropzone Component', type: FortalFileDropzone)
Widget buildFileDropzoneUseCase(BuildContext context) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: _FileDropzoneStory(
      dragging: context.knobs.boolean(label: 'Files over the zone'),
      compact: context.knobs.boolean(label: 'compact'),
      listPlacement: context.knobs.object.dropdown(
        label: 'listPlacement',
        options: FortalDropzoneListPlacement.values,
        labelBuilder: (placement) => placement.name,
      ),
    ),
  ),
);

/// The files a press adds, in turn. The scan is over the size limit, so its
/// upload fails partway and offers Retry.
const _samples = [
  (name: 'invoice-1042.pdf', size: '248 KB', bytes: 0.25),
  (name: 'site-photo.jpg', size: '3.1 MB', bytes: 3.1),
  (name: 'contract-scan.tiff', size: '14.8 MB', bytes: 14.8),
  (name: 'budget-2025.xlsx', size: '96 KB', bytes: 0.1),
];

const _limitMb = 10.0;
const _tick = Duration(milliseconds: 120);

class _FileDropzoneStory extends StatefulWidget {
  const _FileDropzoneStory({
    required this.dragging,
    required this.compact,
    required this.listPlacement,
  });

  final bool dragging;
  final bool compact;
  final FortalDropzoneListPlacement listPlacement;

  @override
  State<_FileDropzoneStory> createState() => _FileDropzoneStoryState();
}

class _FileDropzoneStoryState extends State<_FileDropzoneStory> {
  var _files = <FortalDropzoneFile>[];
  var _added = 0;
  Timer? _timer;

  /// Files whose retry should succeed even though they are over the limit.
  final _retried = <Object>{};

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _add() {
    final sample = _samples[_added % _samples.length];
    setState(() {
      _files = [
        ..._files,
        FortalDropzoneFile(
          id: _added,
          name: sample.name,
          size: sample.size,
          status: .uploading,
        ),
      ];
      _added += 1;
    });
    _startTimer();
  }

  void _startTimer() {
    _timer ??= Timer.periodic(_tick, (_) => _advance());
  }

  /// Moves every upload along; smaller files go faster, as they would.
  void _advance() {
    setState(() {
      _files = [
        for (final file in _files)
          file.status == .uploading ? _step(file) : file,
      ];
    });
    if (!_files.any((file) => file.status == .uploading)) {
      _timer?.cancel();
      _timer = null;
    }
  }

  FortalDropzoneFile _step(FortalDropzoneFile file) {
    final sample = _samples[(file.id as int) % _samples.length];
    final progress = (file.progress + 0.12 / (1 + sample.bytes / 4)).clamp(
      0.0,
      1.0,
    );
    if (sample.bytes > _limitMb &&
        !_retried.contains(file.id) &&
        progress > .4) {
      return _copy(
        file,
        status: .failed,
        progress: progress,
        error: 'Over the ${_limitMb.round()} MB limit. Retry to upload anyway.',
      );
    }

    return _copy(
      file,
      status: progress >= 1 ? .uploaded : .uploading,
      progress: progress,
    );
  }

  void _retry(FortalDropzoneFile file) {
    _retried.add(file.id);
    setState(() {
      _files = [
        for (final f in _files)
          f.id == file.id ? _copy(f, status: .uploading, progress: 0) : f,
      ];
    });
    _startTimer();
  }

  void _remove(FortalDropzoneFile file) => setState(() {
    _files = [
      for (final f in _files)
        if (f.id != file.id) f,
    ];
  });

  @override
  Widget build(BuildContext context) => FortalFileDropzone(
    onPressed: _add,
    note: 'PDF, images or spreadsheets, up to ${_limitMb.round()} MB each',
    dragging: widget.dragging,
    dragPosition: widget.dragging ? const Offset(.5, .5) : null,
    compact: widget.compact,
    listPlacement: widget.listPlacement,
    files: _files,
    onRetry: _retry,
    onRemove: _remove,
  );
}

FortalDropzoneFile _copy(
  FortalDropzoneFile file, {
  required FortalDropzoneFileStatus status,
  required double progress,
  String? error,
}) => FortalDropzoneFile(
  id: file.id,
  name: file.name,
  size: file.size,
  status: status,
  progress: progress,
  error: error,
);
