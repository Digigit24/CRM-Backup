import 'package:flutter/material.dart';

class DragHandle extends StatelessWidget {
  final int index;
  final EdgeInsetsGeometry padding;

  const DragHandle({super.key, required this.index, this.padding = const EdgeInsets.only(right: 8) });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ReorderableDragStartListener(
      index: index,
      child: Padding(
        padding: padding,
        child: Tooltip(
          message: 'Drag to reorder',
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            child: Icon(
              Icons.drag_indicator_rounded,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ),
      ),
    );
  }
}
