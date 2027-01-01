import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trend_item.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../widgets/trend_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  Map<String, List<TrendItem>> _results = {};
  bool _loading = false;
  bool _searched = false;

  Future<void> _search() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _searched = true;
    });
    final region = context.read<AppState>().region;
    final results = await ApiService.unifiedSearch(q, region);
    if (!mounted) return;
    setState(() {
      _results = results;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          decoration: InputDecoration(
            hintText: 'Search trends, news, videos…',
            border: InputBorder.none,
            suffixIcon: _ctrl.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() {
                        _results = {};
                        _searched = false;
                      });
                    },
                  ),
          ),
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: _search),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : !_searched
              ? const Center(child: Text('Search across YouTube, Reddit, Music, News and Google Trends'))
              : ListView(
                  children: [
                    for (final entry in _results.entries)
                      if (entry.value.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                          child: Text('${entry.key} (${entry.value.length})',
                              style: Theme.of(context).textTheme.titleSmall),
                        ),
                        ...entry.value.take(10).map((item) => TrendCard(item: item)),
                      ],
                  ],
                ),
    );
  }
}
