// lib/screens/move_scale_screen.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:extended_image/extended_image.dart';
import 'package:image/image.dart' as img;

class MoveScaleScreen extends StatefulWidget {
  final String imagePath;

  const MoveScaleScreen({
    super.key,
    required this.imagePath,
  });

  @override
  State<MoveScaleScreen> createState() => _MoveScaleScreenState();
}

class _MoveScaleScreenState extends State<MoveScaleScreen> {
  final GlobalKey<ExtendedImageEditorState> editorKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 25, 25, 25),

      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 25, 25, 25),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Move and Scale",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.white),
            onPressed: _cropAndReturn,
          ),
        ],
      ),

      body: ExtendedImage.file(
        File(widget.imagePath),
        fit: BoxFit.contain,
        mode: ExtendedImageMode.editor,
        extendedImageEditorKey: editorKey,
        cacheRawData: true, // REQUIRED for cropping

        initEditorConfigHandler: (state) {
          return EditorConfig(
            maxScale: 3.0,
            cropAspectRatio: 1.0,
            cropRectPadding: EdgeInsets.zero,

            editorMaskColorHandler: (_, __) =>
                const Color.fromARGB(255, 25, 25, 25).withValues(alpha: 140),

            cornerColor: Colors.white,
            cornerSize: const Size(25, 3),
            lineColor: Colors.white,
            hitTestSize: 20,
          );
        },
      ),
    );
  }

  Future<void> _cropAndReturn() async {
    final state = editorKey.currentState;
    if (state == null) return;

    Uint8List? cropped = await _cropWithDart(state);

    // Final fallback (very rare)
    cropped ??= state.rawImageData;

    if (!mounted) return;
    Navigator.pop(context, cropped);
  }

  Future<Uint8List?> _cropWithDart(ExtendedImageEditorState state) async {
    try {
      final Uint8List raw = state.rawImageData;
      final img.Image? decoded = img.decodeImage(raw);
      if (decoded == null) return null;

      final Rect? rect = state.getCropRect();
      if (rect == null) return null;

      final int left = rect.left.round().clamp(0, decoded.width - 1);
      final int top = rect.top.round().clamp(0, decoded.height - 1);
      final int width = rect.width.round().clamp(1, decoded.width - left);
      final int height = rect.height.round().clamp(1, decoded.height - top);

      final img.Image cropped = img.copyCrop(
        decoded,
        x: left,
        y: top,
        width: width,
        height: height,
      );

      return Uint8List.fromList(img.encodePng(cropped));
    } catch (_) {
      return null;
    }
  }
}
