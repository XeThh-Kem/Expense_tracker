class CategoryModel {
  int? id;
  String name;
  String icons;
  int color;
  String type;
  CategoryModel({
    this.id,
    required this.name,
    required this.icons,
    required this.color,
    required this.type,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icons': icons,
      'color': color,
      'type': type,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'],
      name: map['name'],
      icons: map['icons'],
      color: map['color'],
      type: map['type'],
    );
  }
}
