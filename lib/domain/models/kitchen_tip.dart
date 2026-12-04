class KitchenTip {
  final String id;
  final String title;
  final String category;
  final String summary;
  final String content;
  final String readTime;

  const KitchenTip({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.content,
    this.readTime = '2 menit',
  });

  factory KitchenTip.fromJson(Map<String, dynamic> json) {
    return KitchenTip(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'Umum',
      summary: json['summary'] as String? ?? '',
      content: json['content'] as String? ?? '',
      readTime: json['readTime'] as String? ?? '2 menit',
    );
  }
}
