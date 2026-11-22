import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../shared/models/playlist.dart';
import '../data/playlist_repository.dart';

/// Create (when [playlist] is null) or edit a playlist's name / description.
Future<void> showPlaylistFormDialog(BuildContext context, {Playlist? playlist}) async {
  final container = ProviderScope.containerOf(context);
  final name = TextEditingController(text: playlist?.name);
  final desc = TextEditingController(text: playlist?.description);

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(playlist == null ? 'پلی‌لیست جدید' : 'ویرایش پلی‌لیست'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'نام')),
          const SizedBox(height: 12),
          TextField(controller: desc, decoration: const InputDecoration(labelText: 'توضیحات (اختیاری)')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ذخیره')),
      ],
    ),
  );

  final newName = name.text.trim();
  final newDesc = desc.text.trim();
  name.dispose();
  desc.dispose();
  if (ok != true) return;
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
