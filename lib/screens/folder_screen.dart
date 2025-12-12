import 'package:flutter/material.dart';
import 'package:flutter_reorderable_grid_view/widgets/widgets.dart';
import 'package:hive/hive.dart';
import 'add_playlists_to_folder_screen.dart';
import '../models/folder_model.dart';
import '../models/playlist_model.dart';
import '../widgets/playlist_card.dart';
import '../widgets/rename_dialog.dart';
import 'playlist_screen.dart';

typedef ReorderCallback = List<Widget> Function(List<Widget> children);

class FolderScreen extends StatefulWidget {
  final FolderModel folder;

  const FolderScreen({super.key, required this.folder});

  @override
  State<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends State<FolderScreen> {
  late List<PlaylistModel> playlistsInFolder;
  late Box<FolderModel> foldersBox;
  late Box<PlaylistModel> playlistsBox;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    foldersBox = Hive.box<FolderModel>('foldersBox');
    playlistsBox = Hive.box<PlaylistModel>('playlistsBox');

    // Load PlaylistModel objects using playlistIds
    playlistsInFolder = widget.folder.playlistIds
        .map((id) => playlistsBox.get(id))
        .where((playlist) => playlist != null)
        .cast<PlaylistModel>()
        .toList();
  }

  void _deleteFolder() {
    final foldersBox = Hive.box<FolderModel>('foldersBox');

    // Remove the folder completely from Hive
    foldersBox.delete(widget.folder.id);

    // Go back to Library Screen
    Navigator.pop(context);
  }

  void _emptyFolder() {
    final foldersBox = Hive.box<FolderModel>('foldersBox');
    // ignore: unused_local_variable
    final playlistsBox = Hive.box<PlaylistModel>('playlistsBox');

    // Step A — Move all playlists back to LibraryScreen storage
    // You already store playlists globally in Hive, so nothing to change.

    // Step B — Clear folder
    widget.folder.playlistIds.clear();
    widget.folder.manualCoverOrderIds.clear();

    foldersBox.put(widget.folder.id, widget.folder);

    // Step C — Refresh UI
    setState(() {
      playlistsInFolder.clear();
    });
  }

  void _saveFolderToHive() {
    widget.folder.playlistIds = playlistsInFolder.map((p) => p.id).toList();
    foldersBox.put(widget.folder.id, widget.folder);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 25, 25, 25),

      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 25, 25, 25),
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),

        title: Text(
          widget.folder.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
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
                // ---------------------- RENAME ----------------------
                case 'rename':
                  final newName = await showDialog<String>(
                    context: context,
                    builder: (_) => RenameDialog(
                      initialName: widget.folder.name,
                      isFolder: true,
                      label: "Folder name",
                    ),
                  );

                  if (newName != null && newName.isNotEmpty) {
                    setState(() {
                      widget.folder.rename(newName);
                      foldersBox.put(widget.folder.id, widget.folder);
                    });
                  }
                  break;

                // ---------------------- ADD PLAYLISTS ----------------------
                case 'add':
                  final updated = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AddPlaylistsToFolderScreen(folder: widget.folder),
                    ),
                  );

                  if (mounted && updated == true) {
                    // Reload the updated folder from Hive
                    final foldersBox = Hive.box<FolderModel>('foldersBox');
                    final updatedFolder = foldersBox.get(widget.folder.id)!;

                    // Reload playlists from their box and map playlistIds -> PlaylistModel
                    final playlistsBox = Hive.box<PlaylistModel>(
                      'playlistsBox',
                    );
                    final updatedPlaylists = updatedFolder.playlistIds
                        .map((id) => playlistsBox.get(id))
                        .where((p) => p != null)
                        .cast<PlaylistModel>()
                        .toList();

                    setState(() {
                      // update the local list used by FolderScreen
                      playlistsInFolder = updatedPlaylists;
                    });
                  }
                  break;

                // ---------------------- EMPTY FOLDER ----------------------
                case 'empty':
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) {
                      return Dialog(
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
                                "This will move all the content out of the folder.",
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
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text(
                                      "Cancel",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 15),

                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _emptyFolder(); // CALL FUNCTION
                                    },
                                    child: const Text(
                                      "Empty Folder",
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                  break;

                // ---------------------- DELETE FOLDER ----------------------
                case 'delete':
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) {
                      return Dialog(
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
                                "This will delete the folder not including the content inside it.",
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
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text(
                                      "Cancel",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 15),

                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _deleteFolder(); // call delete logic
                                    },
                                    child: const Text(
                                      "Delete",
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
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
                      'Rename',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'add',
                child: Row(
                  children: const [
                    Icon(Icons.playlist_add_rounded, color: Colors.white),
                    SizedBox(width: 12),
                    Text(
                      'Add playlists',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'empty',
                child: Row(
                  children: const [
                    Icon(Icons.folder_outlined, color: Colors.white),
                    SizedBox(width: 12),
                    Text(
                      'Empty folder',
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
                      'Delete',
                      style: TextStyle(color: Colors.red, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      // -------------------- PLAYLIST GRID --------------------
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 0, 30, 0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final childrenWidgets = playlistsInFolder.map((playlist) {
                return Builder(
                  key: ValueKey<String>(playlist.id),
                  builder: (_) => PlaylistFolderCard(
                    title: playlist.title,
                    count: playlist.tracks.length,
                    coverImage: playlist.coverImage,
                    gradientIndex: playlist.gradientIndex ?? 0,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlaylistScreen(playlist: playlist),
                        ),
                      ).then((_) {
                        if (!mounted) return;
                        Future.microtask(() => setState(() {}));
                      });
                    },
                  ),
                );
              }).toList();

              return ReorderableBuilder(
                scrollController: _scrollController,

                onReorder: (ReorderCallback reorderFn) {
                  setState(() {
                    final reordered = reorderFn(childrenWidgets);

                    playlistsInFolder = reordered.map((w) {
                      final key = w.key as ValueKey<String>;
                      return playlistsInFolder.firstWhere(
                        (p) => p.id == key.value,
                      );
                    }).toList();

                    _saveFolderToHive();
                  });
                },

                builder: (updated) {
                  return GridView.count(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 30,
                    mainAxisSpacing: 20,
                    childAspectRatio: .62,
                    children: updated,
                  );
                },

                fadeInDuration: const Duration(milliseconds: 250),
                positionDuration: const Duration(milliseconds: 450),
                releasedChildDuration: const Duration(milliseconds: 300),
                enableLongPress: true,

                dragChildBoxDecoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),

                children: childrenWidgets,
              );
            },
          ),
        ),
      ),
    );
  }
}
