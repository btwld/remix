import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'File Dropzone Component', type: FortalFileDropzone)
Widget buildFileDropzoneUseCase(BuildContext context) => Center(
  child: SingleChildScrollView(
    padding: const EdgeInsets.all(16),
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
  ),
);

/// One valid sample loses its connection on the first attempt. The oversized
/// sample is rejected before upload starts.
const _samples = [
  (name: 'invoice-1042.pdf', size: '248 KB', bytes: 248000, transient: false),
  (name: 'site-photo.jpg', size: '3.1 MB', bytes: 3100000, transient: true),
  (
    name: 'contract-scan.tiff',
    size: '14.8 MB',
    bytes: 14800000,
    transient: false,
  ),
  (name: 'budget-2025.xlsx', size: '96 KB', bytes: 96000, transient: false),
];

const _bytesPerMb = 1000000;
const _limitMb = 10;
const _limitBytes = _limitMb * _bytesPerMb;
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

  final _retried = <Object>{};

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _add() {
    final sample = _samples[_added % _samples.length];
    final tooLarge = sample.bytes > _limitBytes;
    setState(() {
      _files = [
        ..._files,
        FortalDropzoneFile(
          id: _added,
          name: sample.name,
          size: sample.size,
          status: tooLarge ? .failed : .uploading,
          error: tooLarge ? 'Over the $_limitMb MB limit.' : null,
          retryable: !tooLarge,
        ),
      ];
      _added += 1;
    });
    if (!tooLarge) _startTimer();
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
    final progress =
        (file.progress + 0.12 / (1 + sample.bytes / (4 * _bytesPerMb))).clamp(
          0.0,
          1.0,
        );
    if (sample.transient && !_retried.contains(file.id) && progress > .4) {
      return _copy(
        file,
        status: .failed,
        progress: progress,
        error: 'Simulated connection loss. Try again.',
      );
    }

    return _copy(
      file,
      status: progress >= 1 ? .uploaded : .uploading,
      progress: progress,
    );
  }

  void _retry(FortalDropzoneFile file) {
    final index = _files.indexWhere(
      (current) => current.id == file.id && current.status == .failed,
    );
    if (index < 0 || !_files[index].retryable) return;
    final sample = _samples[(file.id as int) % _samples.length];
    if (sample.bytes > _limitBytes) return;

    _retried.add(file.id);
    setState(() {
      _files = [
        ..._files.take(index),
        _copy(_files[index], status: .uploading, progress: 0),
        ..._files.skip(index + 1),
      ];
    });
    _startTimer();
  }

  void _remove(FortalDropzoneFile file) => setState(() {
    _retried.remove(file.id);
    _files = [
      for (final f in _files)
        if (f.id != file.id) f,
    ];
  });

  @override
  Widget build(BuildContext context) => FortalFileDropzone(
    onPressed: _add,
    label: 'Add sample file',
    description: 'Simulated uploads · $_limitMb MB limit per file',
    dropLabel: 'Drop to add sample files',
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
  retryable: file.retryable,
);
