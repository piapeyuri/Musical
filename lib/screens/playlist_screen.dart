// lib/screens/playlist_screen.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/playlist_model.dart';
import '../models/folder_model.dart';
import '../widgets/rename_dialog.dart';
import 'change_cover_screen.dart';
import 'package:musical/theme/gradients.dart';
// ignore: unused_import
import '../models/track_model.dart';
// ignore: unused_import
import '../widgets/playlist_card.dart';
import 'dart:io';

class PlaylistScreen extends StatefulWidget {
  final PlaylistModel playlist;

  const PlaylistScreen({super.key, required this.playlist});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  late Box<PlaylistModel> playlistsBox;
  late Box<FolderModel> foldersBox;

  @override
  void initState() {
    super.initState();
    playlistsBox = Hive.box<PlaylistModel>('playlistsBox'); // plural version
    foldersBox = Hive.box<FolderModel>('foldersBox'); // add this

    playlistModel = widget.playlist;
  }

  late PlaylistModel playlistModel;

  /// Saves playlist changes to Hive
  // ignore: unused_element
  void _savePlaylist() {
    playlistsBox.put(widget.playlist.id, widget.playlist);
  }

  /// Compute total duration (robust: uses dynamic access so it compiles even if your TrackModel field name differs)
  String _calculateTotalDuration() {
    // Sum durations defensively. We accept different possible field names on TrackModel by using `dynamic`.
    int totalSeconds = 0;
    for (final t in widget.playlist.tracks) {
      final track = t as dynamic;
      // try several possible names, fall back to 0
      final num? raw =
          track.durationSeconds ??
              track.duration ??
              track.length ??
              track.durationMs != null
          ? (track.durationMs as num) / 1000
          : null;

      if (raw != null) {
        totalSeconds += raw.toInt();
      }
    }

    final int minutes = (totalSeconds / 60).floor();
    final int seconds = totalSeconds % 60;
    if (minutes > 0) {
      return "$minutes:${seconds.toString().padLeft(2, '0')} min";
    }
    return "$seconds sec";
  }

  @override
  Widget build(BuildContext context) {
    final playlist = playlistModel;

    return Scaffold(
      backgroundColor: const Color(0xFF191919),

      // ========== APP BAR ==========
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 25, 25, 25),
        centerTitle: false,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          playlist.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          PopupMenuButton<String>(
            color: const Color.fromARGB(255, 70, 70, 70),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            icon: const Icon(Icons.more_vert, color: Colors.white),
            offset: const Offset(0, 50),
            onSelected: (value) async {
              switch (value) {
                // RENAME PLAYLIST
                case 'rename':
                  final newName = await showDialog<String>(
                    context: context,
                    builder: (_) => RenameDialog(
                      initialName: playlist.title,
                      isFolder: false,
                      label: "Playlist title",
                    ),
                  );

                  if (newName != null && newName.isNotEmpty) {
                    setState(() {
                      playlist.rename(newName);
                      playlistsBox.put(playlist.id, playlist);
                    });
                  }
                  break;

                // RENAME ARTIST
                case 'rename_artist':
                  final newArtist = await showDialog<String>(
                    context: context,
                    builder: (_) => RenameDialog(
                      initialName: playlist.artist,
                      isFolder: false,
                      label: "Artist name",
                    ),
                  );

                  if (newArtist != null && newArtist.isNotEmpty) {
                    setState(() {
                      playlist.changeArtist(newArtist);
                      playlistsBox.put(playlist.id, playlist);
                    });
                  }
                  break;

                // CHANGE COVER
                case 'cover':
                  final newPath = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeCoverScreen(
                        playlistId: playlistModel.id,
                        currentCover: playlistModel.coverImage,
                      ),
                    ),
                  );

                  if (newPath != null && newPath is String) {
                    // Save new cover
                    playlistModel.coverImage = newPath;
                    await playlistsBox.put(playlistModel.id, playlistModel);

                    // Reload updated object from Hive
                    final updated = playlistsBox.get(playlistModel.id);

                    if (updated != null && mounted) {
                      setState(() {
                        playlistModel =
                            updated; //  THIS is what forces instant UI refresh
                      });
                    }
                  }
                  break;

                // DELETE PLAYLIST
                case 'delete':
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (_) => Dialog(
                      backgroundColor: const Color.fromARGB(255, 45, 45, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(25, 25, 25, 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Are you sure?",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "This will delete the playlist permanently.",
                              style: TextStyle(
                                color: Color.fromARGB(255, 170, 170, 170),
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 25),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text(
                                    "Cancel",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text(
                                    "Delete",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 19,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                  if (confirmed == true) {
                    // Delete playlist from playlistsBox
                    playlistsBox.delete(playlist.id);

                    // Remove from any folder that contains it
                    for (final folder in foldersBox.values) {
                      if (folder.playlistIds.contains(playlist.id)) {
                        folder.playlistIds.remove(playlist.id);
                        foldersBox.put(folder.id, folder);
                      }
                    }

                    // Close playlist screen and return to previous screen
                    Navigator.pop(context, true);
                  }
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'rename',
                child: Row(
                  children: const [
                    Icon(Icons.create_rounded, color: Colors.white),
                    SizedBox(width: 12),
                    Text(
                      "Rename",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'rename_artist',
                child: Row(
                  children: const [
                    Icon(Icons.portrait_rounded, color: Colors.white),
                    SizedBox(width: 12),
                    Text(
                      "Rename artist",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'cover',
                child: Row(
                  children: const [
                    Icon(Icons.insert_photo_outlined, color: Colors.white),
                    SizedBox(width: 12),
                    Text(
                      "Change cover",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: const [
                    Icon(Icons.delete_rounded, color: Colors.red),
                    SizedBox(width: 12),
                    Text(
                      "Delete",
                      style: TextStyle(color: Colors.red, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 0, 30, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // ========== COVER ==========
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    // If there is a cover image, show it via DecorationImage
                    image: (() {
                      final path = playlistModel.coverImage;
                      if (path == null) return null;

                      if (File(path).existsSync()) {
                        return DecorationImage(
                          image: FileImage(File(path)),
                          fit: BoxFit.cover,
                        );
                      }

                      if (path.startsWith("http")) {
                        return DecorationImage(
                          image: NetworkImage(path),
                          fit: BoxFit.cover,
                        );
                      }

                      return null;
                    })(),

                    // If there's no cover image, use a gradient background
                    gradient: playlistModel.coverImage == null
                        ? LinearGradient(
                            colors: getGradient(
                              playlistModel.gradientIndex ?? 0,
                            ),
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ========== TITLE ==========
              Text(
                playlist.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              // ========== META INFO ==========
              Text(
                "${playlist.artist} · ${playlist.tracks.length} tracks · ${_calculateTotalDuration()}",
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),

              const SizedBox(height: 20),

              // ========== ADD TRACKS ==========
              GestureDetector(
                onTap: () {},
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    color: const Color(0xFF262626),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Center(
                    child: Text(
                      "Add tracks",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // ========== TRACK LIST ==========
              ListView.builder(
                itemCount: playlist.tracks.length,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  final track = playlist.tracks[index] as dynamic;

                  return GestureDetector(
                    // long press hook for future drag start if desired
                    onLongPressStart: (_) {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      child: Row(
                        children: [
                          // index
                          SizedBox(
                            width: 28,
                            child: Text(
                              "${index + 1}",
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          // small cover placeholder (you can replace with real art)
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: const Color(0xFF2A2A2A),
                              image: (() {
                                final path =
                                    track.coverImage ??
                                    playlistModel.coverImage;

                                if (path == null) return null;

                                if (File(path).existsSync()) {
                                  return DecorationImage(
                                    image: FileImage(File(path)),
                                    fit: BoxFit.cover,
                                  );
                                }

                                if (path.startsWith('http')) {
                                  return DecorationImage(
                                    image: NetworkImage(path),
                                    fit: BoxFit.cover,
                                  );
                                }

                                return null;
                              })(),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Track title + artist
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  track.title ?? "Untitled",
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  track.artist ?? "Unknown Artist",
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            icon: const Icon(
                              Icons.more_vert,
                              color: Colors.white,
                            ),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }
}
