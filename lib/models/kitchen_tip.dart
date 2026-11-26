import 'package:flutter/material.dart';

class KitchenTip {
  final String id;
  final String title;
  final String category;
  final String summary;
  final String content;
  final IconData icon;
  final String readTime;

  const KitchenTip({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.content,
    required this.icon,
    this.readTime = '2 menit',
  });
}
