import 'tile_model.dart';

class BoardState {
  const BoardState({required this.tiles}) : assert(tiles.length == 16);

  final List<TileModel> tiles;

  int get emptyIndex => tiles.indexWhere((tile) => tile.isEmpty);

  BoardState copyWith({List<TileModel>? tiles}) {
    return BoardState(tiles: tiles ?? this.tiles);
  }
}
