import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../shared/models/playlist.dart';
import '../data/playlist_repository.dart';

/// Create (when [playlist] is null) or edit a playlist's name / description.
Future<void> showPlaylistFormDialog(BuildContext context, {Playlist? playlist}) async {
  final container = ProviderScope.containerOf(context);
  final result = await showDialog<(String, String)>(
    context: context,
    builder: (_) => _PlaylistForm(playlist: playlist),
  );
  if (result == null) return;
  final (newName, newDesc) = result;
  if (newName.isEmpty) {
    if (context.mounted) showSnack(context, 'نام پلی‌لیست نباید خالی باشد.');
    return;
  }

  try {
    final repo = container.read(playlistRepositoryProvider);
    if (playlist == null) {
      await repo.create(name: newName, description: newDesc);
    } else {
      await repo.update(playlist.id, name: newName, description: newDesc);
      container.invalidate(playlistDetailProvider(playlist.id));
    }
    container.invalidate(playlistsProvider);
  } on ApiException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  } catch (_) {
    if (context.mounted) showSnack(context, 'ذخیره پلی‌لیست انجام نشد.');
  }
}

/// Asks for confirmation, then deletes. Returns true when it was deleted.
Future<bool> confirmDeletePlaylist(BuildContext context, Playlist playlist) async {
  final container = ProviderScope.containerOf(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('حذف پلی‌لیست'),
      content: Text('«${playlist.name}» حذف شود؟'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف')),
      ],
    ),
  );
  if (yes != true) return false;
  try {
    await container.read(playlistRepositoryProvider).delete(playlist.id);
    container.invalidate(playlistsProvider);
    return true;
  } on ApiException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  } catch (_) {
    if (context.mounted) showSnack(context, 'حذف انجام نشد.');
  }
  return false;
}

/// Dialog body. It owns its controllers, so they are disposed only after
/// the dialog has left the widget tree (including its closing animation).
class _PlaylistForm extends StatefulWidget {
  const _PlaylistForm({this.playlist});
  final Playlist? playlist;

  @override
  State<_PlaylistForm> createState() => _PlaylistFormState();
}

class _PlaylistFormState extends State<_PlaylistForm> {
  late final name = TextEditingController(text: widget.playlist?.name);
  late final desc = TextEditingController(text: widget.playlist?.description);

  @override
  void dispose() {
    name.dispose();
    desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.playlist == null ? 'پلی‌لیست جدید' : 'ویرایش پلی‌لیست'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'نام')),
          const SizedBox(height: 12),
          TextField(controller: desc, decoration: const InputDecoration(labelText: 'توضیحات (اختیاری)')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
        FilledButton(
          onPressed: () => Navigator.pop(context, (name.text.trim(), desc.text.trim())),
          child: const Text('ذخیره'),
        ),
      ],
    );
  }
}
