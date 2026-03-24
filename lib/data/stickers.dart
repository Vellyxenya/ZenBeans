import 'package:flutter/material.dart';

class StickerData {
  final int id;
  final String label;
  final IconData icon;

  const StickerData(this.id, this.label, this.icon);
}

class StickerCategory {
  final String title;
  final List<StickerData> stickers;

  const StickerCategory(this.title, this.stickers);
}

final List<StickerCategory> stickerCategories = [
  const StickerCategory("Work & Study", [
    StickerData(1, "Work", Icons.work),
    StickerData(2, "Study", Icons.book),
    StickerData(3, "Meeting", Icons.groups),
    StickerData(4, "School", Icons.school),
  ]),
  const StickerCategory("Health & Fitness", [
    StickerData(5, "Gym", Icons.fitness_center),
    StickerData(6, "Run", Icons.directions_run),
    StickerData(7, "Water", Icons.water_drop),
    StickerData(8, "Sleep", Icons.bed),
  ]),
  const StickerCategory("Social", [
    StickerData(9, "Friends", Icons.people),
    StickerData(10, "Family", Icons.family_restroom),
    StickerData(11, "Date", Icons.favorite),
    StickerData(12, "Party", Icons.celebration),
  ]),
  const StickerCategory("Hobbies & Chores", [
    StickerData(13, "Movie", Icons.movie),
    StickerData(14, "Music", Icons.music_note),
    StickerData(15, "Shop", Icons.shopping_bag),
    StickerData(16, "Clean", Icons.cleaning_services),
    StickerData(17, "Cook", Icons.restaurant),
  ]),
];

final Map<int, StickerData> stickerMap = {
  for (var category in stickerCategories)
    for (var sticker in category.stickers)
      sticker.id: sticker,
};
