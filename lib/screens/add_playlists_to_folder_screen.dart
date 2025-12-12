import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'dart:io';
import '../models/folder_model.dart';
import '../models/playlist_model.dart';
// ignore: unused_import
import 'playlist_screen.dart';

class AddPlaylistsToFolderScreen extends StatefulWidget {
  final FolderModel folder;

  const AddPlaylistsToFolderScreen({super.key, required this.folder});

  @override
  State<AddPlaylistsToFolderScreen> createState() =>
      _AddPlaylistsToFolderScreenState();
}

class _AddPlaylistsToFolderScreenState
    extends State<AddPlaylistsToFolderScreen> {
  late Box<PlaylistModel> playlistsBox;
  late Box<FolderModel> foldersBox;

  late List<PlaylistModel> allPlaylists;
  List<String> selectedIds = [];

  @override
  void initState() {
    super.initState();
    playlistsBox = Hive.box<PlaylistModel>('playlistsBox');
    foldersBox = Hive.box<FolderModel>('foldersBox');

    // Load ALL PLAYLISTS from the entire device
    allPlaylists = playlistsBox.values
        .where((p) => !widget.folder.playlistIds.contains(p.id))
        .toList();
  }

  // ────────────────────────────────────────────────────────────────
  //  ADD ACTION
  // ────────────────────────────────────────────────────────────────
  void _addSelectedPlaylists() {
    if (selectedIds.isEmpty) {
      Navigator.pop(context);
      return;
    }

    // 1. Remove selected playlists from ANY folder they were in
    for (var folder in foldersBox.values) {
      folder.playlistIds.removeWhere((id) => selectedIds.contains(id));
      foldersBox.put(folder.id, folder);
    }

    // 2. Add playlists into current folder
    widget.folder.playlistIds.addAll(selectedIds);

    // 3. Save to Hive
    foldersBox.put(widget.folder.id, widget.folder);

    Navigator.pop(context, true); // return "true" to refresh folder screen
  }

  // ────────────────────────────────────────────────────────────────
  //  UI
  // ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 25, 25, 25),

      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 25, 25, 25),
        centerTitle: false,
        scrolledUnderElevation: 0,
        title: Text(
          "Add Playlists to ${widget.folder.name}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 15, 20, 0),
            child: Text(
              "Choose playlists",
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: allPlaylists.length,
              itemBuilder: (context, index) {
                final playlist = allPlaylists[index];
                final isSelected = selectedIds.contains(playlist.id);

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),

                  leading: _buildPlaylistCover(playlist),

                  title: Text(
                    playlist.title,
                    style: const TextStyle(color: Colors.white, fontSize: 17),
                  ),

                  subtitle: Text(
                    playlist.artist,
                    style: const TextStyle(
                      color: Color.fromARGB(255, 150, 150, 150),
                      fontSize: 15,
                    ),
                  ),

                  trailing: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedIds.remove(playlist.id);
                        } else {
                          selectedIds.add(playlist.id);
                        }
                      });
                    },
                    child: Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: isSelected ? Colors.white : Colors.white54,
                      size: 26,
                    ),
                  ),

                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        selectedIds.remove(playlist.id);
                      } else {
                        selectedIds.add(playlist.id);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(25),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 255, 255, 255),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onPressed: _addSelectedPlaylists,
            child: const Text(
              "Add",
              style: TextStyle(
                color: Colors.black,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  //  COVER IMAGE BUILDER
  // ────────────────────────────────────────────────────────────────
  Widget _buildPlaylistCover(PlaylistModel playlist) {
    final path = playlist.coverImage;

    // real custom cover
    if (path != null) {
      final file = File(path);

      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(file, width: 55, height: 55, fit: BoxFit.cover),
        );
      }

      if (path.startsWith('http')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(path, width: 55, height: 55, fit: BoxFit.cover),
        );
      }
    }

    // Gradient fallback
    return Container(
      width: 55,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: _gradientFromIndex(playlist.gradientIndex ?? 0),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  List<Color> _gradientFromIndex(int index) {
    const gradients = [
      [Color(0xFF00D2FF), Color(0xFF928DAB)],
      [Color(0xFF16BFFD), Color(0xFFCB3066)],
      [Color(0xFF74EBD5), Color(0xFF9FACE6)],
      [Color(0xFFFF9A9E), Color(0xFFFAD0C4)],
    ];

    return gradients[index % gradients.length];
  }
}
