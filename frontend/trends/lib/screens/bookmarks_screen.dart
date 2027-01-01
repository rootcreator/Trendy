import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/trend_card.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.bookmarks;

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: items.isEmpty
          ? const Center(child: Text('No bookmarks yet — tap the bookmark icon on any trend.'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) => Dismissible(
                key: ValueKey(items[i].url),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red.shade100,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  child: const Icon(Icons.delete_outline),
                ),
                onDismissed: (_) => state.removeBookmark(items[i]),
                child: TrendCard(item: items[i], showBookmark: false),
              ),
            ),
    );
  }
}
