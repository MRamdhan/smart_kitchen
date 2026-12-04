class KitchenTask {
  final String id;
  final String title;
  final String category;
  final bool isDone;

  const KitchenTask({
    required this.id,
    required this.title,
    required this.category,
    this.isDone = false,
  });

  factory KitchenTask.fromJson(Map<String, dynamic> json) {
    return KitchenTask(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'Persiapan',
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  KitchenTask copyWith({
    String? id,
    String? title,
    String? category,
    bool? isDone,
  }) {
    return KitchenTask(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
    );
  }
}
