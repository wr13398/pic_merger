import 'dart:io';
import 'package:flutter/material.dart';
import '../models/layer.dart';

class LayerPanel extends StatelessWidget {
  final List<Layer> layers;
  final String? selectedLayerId;
  final Function(String layerId) onSelect;
  final Function(int oldIndex, int newIndex) onReorder;

  const LayerPanel({
    super.key,
    required this.layers,
    required this.selectedLayerId,
    required this.onSelect,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    final sortedLayers = List<Layer>.from(layers)
      ..sort((a, b) => a.zIndex.compareTo(b.zIndex));

    return Container(
      height: 120,
      color: Colors.black87,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: sortedLayers.length,
        onReorder: onReorder,
        itemBuilder: (context, index) {
          final layer = sortedLayers[index];
          final isSelected = layer.id == selectedLayerId;
          return GestureDetector(
            key: ValueKey(layer.id),
            onTap: () => onSelect(layer.id),
            child: Container(
              width: 80,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.white,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(
                  File(layer.imagePath),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.image, color: Colors.white),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}