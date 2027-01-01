import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/trend_item.dart';
import '../state/app_state.dart';

class TrendCard extends StatelessWidget {
  final TrendItem item;
  final bool showBookmark;

  const TrendCard({super.key, required this.item, this.showBookmark = true});

  Future<void> _open() async {
    final uri = Uri.tryParse(item.url);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final bookmarked = state.isBookmarked(item);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: _open,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.hasImage)
              CachedNetworkImage(
                imageUrl: item.imageUrl!,
                width: 110,
                height: 110,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(width: 110, height: 110, color: Colors.grey.shade300),
                errorWidget: (_, _, _) => Container(width: 110, height: 110, color: Colors.grey.shade300),
              )
            else
              Container(width: 110, height: 110, color: Colors.grey.shade200,
                  child: const Icon(Icons.trending_up, color: Colors.grey)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Chip(
                          label: Text(item.source, style: const TextStyle(fontSize: 10)),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                        ),
                        if (item.provider != null) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text('· ${item.provider}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                          ),
                        ],
                        if (item.score != null) ...[
                          const SizedBox(width: 6),
                          Text(_formatScore(item.score!),
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                        ],
                        const Spacer(),
                        if (showBookmark)
                          IconButton(
                            icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border,
                                size: 20, color: bookmarked ? Colors.amber.shade800 : null),
                            onPressed: () => state.toggleBookmark(item),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatScore(double score) {
    if (score >= 1000000) return '${(score / 1000000).toStringAsFixed(1)}M';
    if (score >= 1000) return '${(score / 1000).toStringAsFixed(1)}K';
    return score.toStringAsFixed(0);
  }
}
