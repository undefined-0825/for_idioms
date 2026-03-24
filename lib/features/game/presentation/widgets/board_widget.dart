import 'package:flutter/material.dart';

import '../../domain/models/board_state.dart';
import 'tile_widget.dart';

class BoardWidget extends StatelessWidget {
  const BoardWidget({
    super.key,
    required this.boardState,
    required this.onTileTap,
  });

  final BoardState boardState;
  final void Function(int index) onTileTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 16,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemBuilder: (context, index) {
          final tile = boardState.tiles[index];
          return TileWidget(
            tile: tile,
            onTap: () => onTileTap(index),
          );
        },
      ),
    );
  }
}
