import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum ShopCategory { powerUp, skin, theme, effect }

class ShopItemModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final int price;
  final ShopCategory category;
  final Color previewPrimary;
  final Color previewSecondary;
  final IconData icon;

  const ShopItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.previewPrimary,
    required this.previewSecondary,
    required this.icon,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    price,
    category,
    previewPrimary,
    previewSecondary,
    icon,
  ];
}
