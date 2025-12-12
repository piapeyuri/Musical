// folder_card.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:musical/theme/gradients.dart';
import '../models/folder_model.dart';
import '../models/playlist_model.dart';
import 'dart:io';

class FolderCard extends StatelessWidget {
  final FolderModel folder;
  final VoidCallback? onTap;

  const FolderCard({super.key, required this.folder, this.onTap});

  // Resolve image path → File or Network provider
  ImageProvider? _resolveImage(String? path) {
    if (path == null) return null;

    final file = File(path);
    if (file.existsSync()) {
      return FileImage(file);
    }

    if (path.startsWith("http")) {
      return NetworkImage(path);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final playlistsBox = Hive.box<PlaylistModel>('playlistsBox');

    final playlists = folder.playlistIds
        .map((id) => playlistsBox.get(id))
        .where((p) => p != null)
        .cast<PlaylistModel>()
        .toList();

    final covers = playlists.map((p) => p.coverImage).take(4).toList();

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // COVER GRID
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Container(
                color: const Color.fromARGB(255, 38, 38, 38),
                padding: const EdgeInsets.all(10),
                child: _buildDynamicCoverGrid(covers, playlists),
              ),
            ),
          ),

          const SizedBox(height: 6),

          // FOLDER NAME
          Text(
            folder.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 19,
              color: Colors.white,
            ),
          ),

          // COUNT
          Text(
            "${folder.playlistIds.length} item${folder.playlistIds.length == 1 ? '' : 's'}",
            style: const TextStyle(
              fontSize: 16,
              color: Color.fromARGB(255, 128, 128, 128),
            ),
          ),

          const SizedBox(height: 6),
        ],
      ),
    );
  }

  // 1–4 tile grid
  Widget _buildDynamicCoverGrid(
    List<String?> covers,
    List<PlaylistModel> playlists,
  ) {
    final count = playlists.length.clamp(0, 4);

    List<int?> indexMap = [
      count >= 1 ? 0 : null,
      count >= 2 ? 1 : null,
      count >= 3 ? 2 : null,
      count >= 4 ? 3 : null,
    ];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 4,
      itemBuilder: (context, i) {
        final index = indexMap[i];

        if (index == null) {
          return Container(
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 38, 38, 38),
              borderRadius: BorderRadius.circular(18),
            ),
          );
        }

        return _buildCoverTile(covers, playlists, index);
      },
    );
  }

  // Single tile
  Widget _buildCoverTile(
      List<String?> covers, List<PlaylistModel> playlists, int index) {
    final playlist = index < playlists.length ? playlists[index] : null;
    final coverPath = index < covers.length ? covers[index] : null;

    final img = _resolveImage(coverPath);

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 55, 55, 55),
          image: img != null
              ? DecorationImage(image: img, fit: BoxFit.cover)
              : null,
        ),
        child: img == null
            ? Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: getGradient(playlist?.gradientIndex ?? 0),
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
