// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../data/student_photo.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

class SchedulePhotoPage extends StatefulWidget {
  const SchedulePhotoPage(this.model, {super.key});
  final JournalViewModel model;

  @override
  State<SchedulePhotoPage> createState() => _SchedulePhotoPageState();
}

class _SchedulePhotoPageState extends State<SchedulePhotoPage> {
  Uint8List? _photo;
  bool _loading = true;
  bool _loadError = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final bytes = await widget.model.extras.schedulePhoto();
      if (mounted) setState(() => _photo = bytes);
    } catch (_) {
      if (mounted) setState(() => _loadError = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _change({required bool remove}) async {
    final s = context.strings;
    if (remove && !await confirmAction(context, s.removeSchedulePhoto)) return;
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      Uint8List? photo;
      if (!remove) {
        final picked = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 3200,
          maxHeight: 3200,
          imageQuality: 95,
        );
        if (picked == null) return;
        if (await picked.length() > studentPhotoInputLimit)
          throw const FormatException('Photo too large');
        photo = await compute(
          compressSchedulePhoto,
          await picked.readAsBytes(),
        );
      }
      if (!mounted) return;
      final ok = await widget.model.updateExtras(
        (store) => store.setSchedulePhoto(photo),
      );
      if (!mounted) return;
      if (ok) {
        setState(() {
          _photo = photo;
          _loadError = false;
        });
      } else {
        showSaveError(context);
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.photoError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final photo = _photo;
    return Scaffold(
      appBar: AppBar(title: Text(s.schedulePhoto)),
      body: SafeArea(
        child: PageList(
          children: [
            Text(s.schedulePhotoHint),
            const SizedBox(height: 12),
            if (_loadError) Text(s.fileError),
            if (_loading || _busy) const LinearProgressIndicator(),
            if (photo != null) ...[
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: Text(s.schedulePhoto)),
                        body: SafeArea(
                          child: SizedBox.expand(
                            child: InteractiveViewer(
                              maxScale: 6,
                              child: Center(
                                child: Image.memory(
                                  photo,
                                  semanticLabel: s.schedulePhoto,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Image.memory(
                        photo,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(s.zoomPhoto),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _busy || _loading
                      ? null
                      : () => _change(remove: false),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(photo == null ? s.addPhoto : s.changePhoto),
                ),
                if (photo != null)
                  OutlinedButton(
                    onPressed: _busy || _loading
                        ? null
                        : () => _change(remove: true),
                    child: Text(s.removePhoto),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
