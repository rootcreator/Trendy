class TrendItem {
  final String title;
  final String description;
  final String url;
  final String source;
  final String? imageUrl;
  final String? videoUrl;
  final double? score;

  const TrendItem({
    required this.title,
    required this.description,
    required this.url,
    required this.source,
    this.imageUrl,
    this.videoUrl,
    this.score,
  });

  factory TrendItem.fromJson(Map<String, dynamic> json) => TrendItem(
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        url: json['url'] as String? ?? '',
        source: json['source'] as String? ?? '',
        imageUrl: json['imageUrl'] as String?,
        videoUrl: json['videoUrl'] as String?,
        score: (json['score'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'url': url,
        'source': source,
        'imageUrl': imageUrl,
        'videoUrl': videoUrl,
        'score': score,
      };

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
}
