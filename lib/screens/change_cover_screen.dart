// lib/screens/change_cover_screen.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'move_scale_screen.dart';

class ChangeCoverScreen extends StatefulWidget {
  final String playlistId;
  final String? currentCover;

  const ChangeCoverScreen({
    super.key,
    required this.playlistId,
    required this.currentCover,
  });

  @override
  State<ChangeCoverScreen> createState() => _ChangeCoverScreenState();
}

class _ChangeCoverScreenState extends State<ChangeCoverScreen> {
  Uint8List? latestBytes;         // ← preview image bytes (instant update)
  String? savedPath;              // ← path saved to disk for returning

  @override
  void initState() {
    super.initState();
    // If the playlist already has a cover, load file into bytes for preview
    if (widget.currentCover != null) {
      final file = File(widget.currentCover!);
      if (file.existsSync()) {
        latestBytes = file.readAsBytesSync();
        savedPath = widget.currentCover!;
      }
    }
  }

  /// Save PNG bytes into /covers/<playlistId>/main.png
  Future<String> _saveCover(Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory("${dir.path}/covers/${widget.playlistId}");

    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final file = File("${folder.path}/main.png");
    await file.writeAsBytes(bytes);
    return file.path;
  }

  /// Build preview image widget using BYTES (no caching issues)
  DecorationImage? _buildPreview() {
    if (latestBytes == null) return null;
    return DecorationImage(
      image: MemoryImage(latestBytes!),
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 25, 25, 25),

      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 25, 25, 25),
        elevation: 0,

        title: const Text(
          "Change cover art",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded, color: Colors.white, size: 30),
            onPressed: () {
              Navigator.pop(context, savedPath);   // RETURN saved path only
            },
          ),
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 70),

          // MAIN PREVIEW
          Center(
            child: AspectRatio(
              aspectRatio: 1.2,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 28),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: const Color(0xFF2C2C2C),
                  image: _buildPreview(),
                ),
              ),
            ),
          ),

          const SizedBox(height: 90),

          // MINI PREVIEW
          SizedBox(
            height: 70,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white, width: 2),
                    color: const Color(0xFF2C2C2C),
                    image: _buildPreview(),
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // LIBRARY BUTTON
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            child: GestureDetector(
              onTap: () async {
                final picker = ImagePicker();
                final picked = await picker.pickImage(source: ImageSource.gallery);
                if (picked == null) return;

                // Move & Scale screen
                final Uint8List? bytes = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MoveScaleScreen(imagePath: picked.path),
                  ),
                );

                if (bytes == null) return;

                // Save file → path
                final path = await _saveCover(bytes);

                setState(() {
                  latestBytes = bytes;   // preview instantly
                  savedPath = path;      // return final path on check
                });
              },

              child: Container(
                height: 55,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 38, 38, 38),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.insert_photo_outlined, color: Colors.white, size: 27),
                      SizedBox(width: 10),
                      Text(
                        "Library",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
