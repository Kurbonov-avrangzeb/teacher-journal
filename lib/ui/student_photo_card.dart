// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../data/student_photo.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

class StudentPhotoCard extends StatefulWidget {
  const StudentPhotoCard(
    this.model,
    this.studentId, {
    super.key,
    this.initials,
  });

  final JournalViewModel model;
  final int studentId;
  final String? initials;

  @override
  State<StudentPhotoCard> createState() => _StudentPhotoCardState();
}

class _StudentPhotoCardState extends State<StudentPhotoCard> {
  Uint8List? _photo;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final bytes = await widget.model.management.photo(widget.studentId);
      if (mounted) setState(() => _photo = bytes);
    } catch (_) {
      if (mounted) showSaveError(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pick() async {
    final s = context.strings;
    setState(() => _saving = true);
    try {
      final picker = ImagePicker();
      final selected = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 95,
      );
      if (selected == null || !mounted) return;
      if (await selected.length() > studentPhotoInputLimit) {
        throw const FormatException('Photo exceeds the input size limit');
      }
      final bytes = await compute(
        compressStudentPhoto,
        await selected.readAsBytes(),
      );
      if (!mounted) return;
      final ok = await widget.model.updateRecords(
        (db) => db.savePhoto(widget.studentId, bytes),
      );
      if (mounted && ok) setState(() => _photo = bytes);
      if (!ok && mounted) showSaveError(context);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.photoError)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove() async {
    if (!await confirmAction(context, context.strings.removePhotoDetails) ||
        !mounted)
      return;
    setState(() => _saving = true);
    try {
      final ok = await widget.model.updateRecords(
        (db) => db.savePhoto(widget.studentId, null),
      );
      if (!mounted) return;
      if (ok) {
        setState(() => _photo = null);
      } else {
        showSaveError(context);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final photo = _photo;
    if (widget.initials != null) {
      return SizedBox(
        width: 74,
        height: 74,
        child: Stack(
          children: [
            CircleAvatar(
              radius: 33,
              foregroundImage: photo == null ? null : MemoryImage(photo),
              child: photo == null
                  ? Text(
                      widget.initials!,
                      style: Theme.of(context).textTheme.titleMedium,
                    )
                  : null,
            ),
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: PopupMenuButton<bool>(
                tooltip: photo == null ? s.addPhoto : s.changePhoto,
                enabled: !_loading && !_saving,
                icon: const Icon(LucideIcons.camera, size: 20),
                onSelected: (add) => add ? _pick() : _remove(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: true,
                    child: Text(photo == null ? s.addPhoto : s.changePhoto),
                  ),
                  if (photo != null)
                    PopupMenuItem(value: false, child: Text(s.removePhoto)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: s.photo,
          image: true,
          child: CircleAvatar(
            radius: 44,
            foregroundImage: photo == null ? null : MemoryImage(photo),
            child: photo == null
                ? const Icon(LucideIcons.userRound, size: 38)
                : null,
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _loading || _saving ? null : _pick,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(photo == null ? s.addPhoto : s.changePhoto),
            ),
            if (photo != null)
              TextButton(
                onPressed: _saving ? null : _remove,
                child: Text(s.removePhoto),
              ),
          ],
        ),
      ],
    );
  }
}
