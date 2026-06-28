import 'package:flutter/material.dart';

class Dinosaur {
  final String id;
  final String nameCn;
  final String nameEn;
  final String descriptionCn;
  final String descriptionEn;
  final String period;
  final String diet;
  final String imagePath;
  final Color cardColor;

  Dinosaur({
    required this.id,
    required this.nameCn,
    required this.nameEn,
    required this.descriptionCn,
    required this.descriptionEn,
    required this.period,
    required this.diet,
    required this.imagePath,
    required this.cardColor,
  });

  String getName(bool isEnglish) {
    return isEnglish ? nameEn : nameCn;
  }

  String getDescription(bool isEnglish) {
    return isEnglish ? descriptionEn : descriptionCn;
  }
}
