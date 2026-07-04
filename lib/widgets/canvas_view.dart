import 'dart:io';
import 'package:flutter/material.dart';
import '../models/layer.dart';

class CanvasView extends StatefulWidget {
  final List<Layer> layers;
  final String? selectedLayerId;
  final Function(String?) onSelectLayer;
  final Function(String id, Offset delta) onMoveLayer;
  final Function(String id, double scaleDelta) onScaleLayer;

  const CanvasView({
    super.key,
    required this.layers,
    required this.selectedLayerId,
    required this.onSelectLayer,
    required this.onMoveLayer,
    required this.onScaleLayer,
  });

  @override
  State<CanvasView> createState() => _CanvasViewState();
}

class _CanvasViewState extends State<CanvasView> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onSelectLayer(null),
      child: InteractiveViewer(
        constrained: false,
        boundaryMargin: const EdgeInsets.all(double.infinity),
        minScale: 0.5,
        maxScale: 3.0,
        child: SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          child: Stack(
            children: widget.layers
                .map((layer) => _buildLayerWidget(layer))
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildLayerWidget(Layer layer) {
    final isSelected = layer.id == widget.selectedLayerId;

    return Positioned(
      left: layer.position.dx - 100 * layer.scale,
      top: layer.position.dy - 100 * layer.scale,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          widget.onSelectLayer(layer.id);
        },
        onScaleUpdate: (details) {
          if (details.pointerCount == 1) {
            widget.onMoveLayer(layer.id, details.focalPointDelta);
          } else if (details.pointerCount == 2) {
            double newScale = (layer.scale * details.scale).clamp(0.2, 5.0);
            widget.onScaleLayer(layer.id, newScale);
          }
        },
        child: Container(
          decoration: BoxDecoration(
            border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
          ),
          child: Transform.scale(
            scale: layer.scale,
            child: layer.isTextLayer
                ? _buildTextWidget(layer)
                : _buildImageWidget(layer),
          ),
        ),
      ),
    );
  }

  Widget _buildTextWidget(Layer layer) {
    return SizedBox(
      width: 300,
      child: Text(
        layer.text!,
        style: TextStyle(
          color: layer.textColor ?? Colors.white,
          fontSize: layer.textSize ?? 30,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildImageWidget(Layer layer) {
    if (layer.imagePath.isEmpty) return Container();
    Widget image = Image.file(
      File(layer.imagePath),
      width: 200,
      height: 200,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 200,
          height: 200,
          color: Colors.grey.shade300,
          child: const Icon(Icons.broken_image, size: 60),
        );
      },
    );

    if (layer.hasCrop && layer.cropRect != null) {
      image = ClipRect(
        child: Align(
          alignment: Alignment.topLeft,
          widthFactor: layer.cropRect!.width / 200,
          heightFactor: layer.cropRect!.height / 200,
          child: image,
        ),
      );
    }
    return image;
  }
}