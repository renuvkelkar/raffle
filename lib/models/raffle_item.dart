import 'package:flutter/material.dart';

class RaffleItem {
  final String id;
  final String name;
  final Color color;
  final String emoji;

  const RaffleItem({
    required this.id,
    required this.name,
    required this.color,
    required this.emoji,
  });

  RaffleItem copyWith({
    String? id,
    String? name,
    Color? color,
    String? emoji,
  }) {
    return RaffleItem(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      emoji: emoji ?? this.emoji,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RaffleItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'RaffleItem(id: $id, name: $name, color: $color, emoji: $emoji)';
  }
}

// Predefined swag items based on the image description
class DefaultRaffleItems {
  static const List<RaffleItem> items = [
    RaffleItem(
      id: 'socks',
      name: 'Socks',
      color: Colors.green,
      emoji: '🧦',
    ),
    RaffleItem(
      id: 'cap',
      name: 'Cap',
      color: Colors.blue,
      emoji: '🧢',
    ),
    RaffleItem(
      id: 'sticker',
      name: 'Sticker',
      color: Colors.yellow,
      emoji: '🏷️',
    ),
    RaffleItem(
      id: 'pouch',
      name: 'Pouch',
      color: Colors.purple,
      emoji: '🎒',
    ),
    RaffleItem(
      id: 'plushie',
      name: 'Plushie',
      color: Colors.pink,
      emoji: '🧸',
    ),
    RaffleItem(
      id: 'pin',
      name: 'Pin',
      color: Colors.orange,
      emoji: '📌',
    ),
    RaffleItem(
      id: 'box',
      name: 'Mystery Box',
      color: Colors.red,
      emoji: '📦',
    ),
    RaffleItem(
      id: 'dim',
      name: 'Special Item',
      color: Colors.indigo,
      emoji: '✨',
    ),
  ];
}
