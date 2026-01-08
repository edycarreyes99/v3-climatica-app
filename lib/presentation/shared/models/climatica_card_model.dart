import 'package:flutter/material.dart';

class ClimateCardModel {
  final String title;
  final String? value;
  final String? iconPath;
  final String? subTitle;

  const ClimateCardModel({
    required this.title,
    this.value,
    this.iconPath,
    this.subTitle,
  });
}
