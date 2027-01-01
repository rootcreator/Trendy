import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/source_style.dart';
import '../widgets/trend_card.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  String? _sourceFilter;

  static const _sources = ['All', 'YouTube', 'Reddit', 'Google', 'Music', 'HN', 'TMDb', 'News'];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = _sourceFilter == null || _sourceFilter == 'All'
        ? state.feed
        : state.feed.where((t) => t.source == _sourceFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trendy'),
        actions: [
          if (state.feed.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text('${items.length}',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
              ),
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.public),
            tooltip: 'Region',
            onSelected: state.setRegion,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'US', child: Text('United States')),
              PopupMenuItem(value: 'GB', child: Text('United Kingdom')),
              PopupMenuItem(value: 'CA', child: Text('Canada')),
              PopupMenuItem(value: 'AU', child: Text('Australia')),
              PopupMenuItem(value: 'IN', child: Text('India')),
              PopupMenuItem(value: 'DE', child: Text('Germany')),
              PopupMenuItem(value: 'JP', child: Text('Japan')),
              PopupMenuItem(value: 'BR', child: Text('Brazil')),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: _sources.map((s) {
                final selected = _sourceFilter == s;
                final color = s == 'All' ? Colors.deepPurple : SourceStyle.color(s);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: ChoiceChip(
                    label: Text(s),
                    selected: selected,
                    onSelected: (_) => setState(() => _sourceFilter = s),
                    selectedColor: color.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: selected ? color : Colors.grey.shade700,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: selected ? color : Colors.grey.shade300),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: state.refreshFeed,
        child: state.feedLoading && state.feed.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
                ? ListView(children: [
                    const SizedBox(height: 140),
                    Icon(Icons.cloud_off_outlined, size: 56, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        state.feedError ?? (_sourceFilter != null && _sourceFilter != 'All'
                            ? 'No $_sourceFilter trends right now'
                            : 'No trends found'),
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                  ])
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) => TrendCard(item: items[i]),
                  ),
      ),
    );
  }
}
