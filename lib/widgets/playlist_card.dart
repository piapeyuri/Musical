// playlist_card.dart
import 'package:flutter/material.dart';
import '../../theme/gradients.dart';
import 'dart:io';

class PlaylistFolderCard extends StatelessWidget {
  final String title;
  final int count;
  final String? coverImage;
  final int gradientIndex;
  final VoidCallback? onTap;

  const PlaylistFolderCard({
    super.key,
    required this.title,
    required this.count,
    required this.gradientIndex,
    this.coverImage,
    this.onTap,
  });

  // Converts cover path → correct ImageProvider
  ImageProvider? _resolveImage(String? path) {
    if (path == null) return null;

    // Local file
    final file = File(path);
    if (file.existsSync()) {
      return FileImage(file);
    }

    // Network URL
    if (path.startsWith("http")) {
      return NetworkImage(path);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = getGradient(gradientIndex);
    final img = _resolveImage(coverImage);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // COVER
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                image: img != null
                    ? DecorationImage(
                        image: img,
                        fit: BoxFit.cover,
                      )
                    : null,
                gradient: img == null
                    ? LinearGradient(
                        colors: colors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
              ),
            ),
          ),

          const SizedBox(height: 6),

          // TITLE
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 19,
              color: Colors.white,
            ),
          ),

          // SUBTEXT
          Text(
            "$count tracks",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, color: Color(0xFF808080)),
          ),

          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
