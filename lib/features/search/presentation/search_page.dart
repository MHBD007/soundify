import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/helpers.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../shared/models/json_utils.dart';
import '../../../shared/models/track.dart';
import '../../../shared/widgets/track_tile.dart';
import '../../home/data/track_repository.dart';

/// Live search by title / artist. The request is sent only 400 ms after the
/// user stops typing (Debouncer), so typing does not spam the server.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _debouncer = Debouncer();
  String _query = '';

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // refresh the clear button
    _debouncer.run(() {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  void _clear() {
    _controller.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('جستجو')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'نام آهنگ یا خواننده',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(icon: const Icon(Icons.close), onPressed: _clear),
              ),
            ),
          ),
          Expanded(
            child: _query.isEmpty
                ? const Center(child: Text('برای پیدا کردن آهنگ، تایپ کنید'))
                : AsyncValueView<Paged<Track>>(
                    value: ref.watch(searchResultsProvider(_query)),
                    onRetry: () => ref.invalidate(searchResultsProvider(_query)),
                    isEmpty: (p) => p.results.isEmpty,
                    emptyMessage: 'نتیجه‌ای برای «$_query» پیدا نشد',
                    data: (p) => ListView.builder(
                      itemCount: p.results.length,
                      itemBuilder: (_, i) =>
                          TrackTile(track: p.results[i], queue: p.results, index: i),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
