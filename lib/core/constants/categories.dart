import 'package:flutter/material.dart';

class Category {
  const Category(this.name, this.icon);
  final String name;
  final IconData icon;
}

const categories = <Category>[
  Category('Compras', Icons.shopping_bag_outlined),
  Category('Estudos', Icons.school_outlined),
  Category('Alimentação', Icons.restaurant_outlined),
  Category('Trabalho', Icons.work_outline),
  Category('Lugares', Icons.place_outlined),
  Category('Entretenimento', Icons.movie_outlined),
  Category('Cotidiano', Icons.wb_sunny_outlined),
  Category('Outros', Icons.category_outlined),
];

IconData categoryIcon(String name) => categories
    .firstWhere((c) => c.name == name, orElse: () => categories.last)
    .icon;
