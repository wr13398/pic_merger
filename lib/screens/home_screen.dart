import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/layer.dart';
import '../widgets/canvas_view.dart';
import '../widgets/layer_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Layer> _layers = [];
  String? _selectedLayerId;
  final ImagePicker _picker = ImagePicker();

  Future<void> _addImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        int maxZ = _layers.isEmpty
            ? 0
            : _layers.map((l) => l.zIndex).reduce((a, b) => a > b ? a : b);
        _layers.add(Layer(
          imagePath: pickedFile.path,
          zIndex: maxZ + 1,
          position: const Offset(200, 300),
        ));
      });
    }
  }

  void _selectLayer(String? id) {
    setState(() {
      _selectedLayerId = id;
    });
  }

  void _moveLayer(String id, Offset delta) {
    setState(() {
      final layer = _layers.firstWhere((l) => l.id == id);
      layer.position += delta;
    });
  }

  void _scaleLayer(String id, double newScale) {
    setState(() {
      final layer = _layers.firstWhere((l) => l.id == id);
      layer.scale = newScale;
    });
  }

  void _deleteSelected() {
    if (_selectedLayerId != null) {
      setState(() {
        _layers.removeWhere((l) => l.id == _selectedLayerId);
        _selectedLayerId = null;
      });
    }
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final sorted = List<Layer>.from(_layers)
        ..sort((a, b) => a.zIndex.compareTo(b.zIndex));
      final moved = sorted.removeAt(oldIndex);
      sorted.insert(newIndex, moved);
      for (int i = 0; i < sorted.length; i++) {
        sorted[i].zIndex = i;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pic Merger'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _selectedLayerId != null ? _deleteSelected : null,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: CanvasView(
              layers: _layers,
              selectedLayerId: _selectedLayerId,
              onSelectLayer: _selectLayer,
              onMoveLayer: _moveLayer,
              onScaleLayer: _scaleLayer,
            ),
          ),
          if (_layers.isNotEmpty)
            LayerPanel(
              layers: _layers,
              selectedLayerId: _selectedLayerId,
              onSelect: _selectLayer,
              onReorder: _onReorder,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addImage,
        child: const Icon(Icons.add_photo_alternate),
      ),
    );
  }
}