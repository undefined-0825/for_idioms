class TileModel {
  const TileModel({
    required this.id,
    required this.char,
    required this.isEmpty,
  });

  final int id;
  final String char;
  final bool isEmpty;

  TileModel copyWith({
    int? id,
    String? char,
    bool? isEmpty,
  }) {
    return TileModel(
      id: id ?? this.id,
      char: char ?? this.char,
      isEmpty: isEmpty ?? this.isEmpty,
    );
  }
}
