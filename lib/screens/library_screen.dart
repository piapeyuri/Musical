// lib/screens/library_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_reorderable_grid_view/widgets/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'playlist_screen.dart';
import '../widgets/playlist_card.dart';
import '../widgets/folder_card.dart';
import '../models/playlist_model.dart';
import '../models/folder_model.dart';
import '../hive/library_state.dart';
import 'dart:math';
import 'folder_screen.dart';

typedef ReorderCallback = List<Widget> Function(List<Widget> children);

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final ScrollController _scrollController = ScrollController();

  late Box<PlaylistModel> playlistsBox;
  late Box<FolderModel> foldersBox;
  late Box<LibraryState> libraryStateBox;

  List<dynamic> libraryItems = [];

  @override
  void initState() {
    super.initState();

    playlistsBox = Hive.box<PlaylistModel>('playlistsBox');
    foldersBox = Hive.box<FolderModel>('foldersBox');
    libraryStateBox = Hive.box<LibraryState>('libraryItemsBox');

    _loadLibraryItems();
  }

  // ----------------------------------------------------------
  // LOAD LIBRARY ITEMS (folders + playlists NOT inside folders)
  // ----------------------------------------------------------
  void _loadLibraryItems() {
    List<String> allPlaylistIds = playlistsBox.keys.cast<String>().toList();

    // Step 1 — remove playlists that are inside folders
    for (final folder in foldersBox.values) {
      allPlaylistIds.removeWhere((id) => folder.playlistIds.contains(id));
    }

    // Step 2 — build combined list
    List<dynamic> items = [];

    // folders first (order depends on Hive state)
    for (final folder in foldersBox.values) {
      items.add(folder);
    }

    // then playlists that are NOT inside folders
    for (final id in allPlaylistIds) {
      final playlist = playlistsBox.get(id);
      if (playlist != null) items.add(playlist);
    }

    // Step 3 — restore order if exists
    if (libraryStateBox.isNotEmpty) {
      final LibraryState saved = libraryStateBox.get('order')!;
      final List<String> savedIds = saved.orderedIds;

      items.sort((a, b) {
        int i1 = savedIds.indexOf(a.id);
        int i2 = savedIds.indexOf(b.id);
        return i1.compareTo(i2);
      });
    }

    libraryItems = items;
    setState(() {});
  }

  // ----------------------------------------------------------
  // SAVE ORDER
  // ----------------------------------------------------------
  void _saveOrderToHive() {
    final ids = libraryItems.map<String>((item) => item.id).toList();

    libraryStateBox.put('order', LibraryState(orderedIds: ids));
  }

  // ----------------------------------------------------------
  // CREATE NEW PLAYLIST/FOLDER
  // ----------------------------------------------------------
  void _addNewItem(String type) {
    setState(() {
      if (type == 'playlist') {
        final playlist = PlaylistModel(
          title: 'Untitled Playlist',
          gradientIndex: Random().nextInt(6),
        );

        playlistsBox.put(playlist.id, playlist);
        libraryItems.insert(0, playlist);
      } else {
        final folder = FolderModel(
          name: 'Untitled Folder',
          playlistIds: [],
          dateCreated: DateTime.now(),
        );

        foldersBox.put(folder.id, folder);
        libraryItems.insert(0, folder);
      }

      _saveOrderToHive();
    });
  }

  // ----------------------------------------------------------
  // VALUEKEY ID HELPER
  // ----------------------------------------------------------
  String extractId(Key? key) {
    if (key is ValueKey) return key.value.toString();
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 25, 25, 25),

      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 25, 25, 25),
        centerTitle: true,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Musical',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),

      // ----------------------------------------------------------
      // BODY — GRID OF FOLDERS & PLAYLISTS
      // ----------------------------------------------------------
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 0, 30, 0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final List<Widget> childCards = libraryItems.map((item) {
                if (item is FolderModel) {
                  return FolderCard(
                    key: ValueKey(item.id),
                    folder: item,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FolderScreen(folder: item),
                        ),
                      ).then((_) {
                        Future.delayed(
                          Duration.zero,
                          () => _loadLibraryItems(),
                        );
                      });
                    },
                  );
                }

                if (item is PlaylistModel) {
                  return PlaylistFolderCard(
                    key: ValueKey(item.id),
                    title: item.title,
                    count: item.tracks.length,
                    coverImage: item.coverImage,
                    gradientIndex: item.gradientIndex ?? 0,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlaylistScreen(playlist: item),
                        ),
                      ).then((_) {
                        Future.delayed(
                          Duration.zero,
                          () => _loadLibraryItems(),
                        );
                      });
                    },
                  );
                }

                return const SizedBox.shrink();
              }).toList();

              return ReorderableBuilder(
                scrollController: _scrollController,

                onReorder: (ReorderCallback reorderFn) {
                  setState(() {
                    final reorderedWidgets = reorderFn(childCards);

                    libraryItems = reorderedWidgets.map((widget) {
                      final id = extractId(widget.key);
                      return libraryItems.firstWhere((e) => e.id == id);
                    }).toList();

                    _saveOrderToHive();
                  });
                },

                builder: (updatedChildren) {
                  return GridView.count(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 30,
                    mainAxisSpacing: 20,
                    childAspectRatio: .62,
                    children: updatedChildren,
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

                children: childCards,
              );
            },
          ),
        ),
      ),

      // ----------------------------------------------------------
      // FLOATING BUTTON — ADD PLAYLIST / FOLDER
      // ----------------------------------------------------------
      floatingActionButton: Builder(
        builder: (context) => FloatingActionButton(
          onPressed: () {
            final RenderBox button = context.findRenderObject() as RenderBox;
            final Offset pos = button.localToGlobal(Offset.zero);

            showMenu(
              context: context,
              position: RelativeRect.fromLTRB(
                pos.dx,
                pos.dy - 130,
                pos.dx + button.size.width,
                pos.dy,
              ),
              items: [
                PopupMenuItem(
                  value: 'playlist',
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _addNewItem('playlist');
                    },
                    child: Row(
                      children: const [
                        Icon(Icons.library_music, color: Colors.white),
                        SizedBox(width: 15),
                        Text(
                          'New Playlist',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuItem(
                  value: 'folder',
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _addNewItem('folder');
                    },
                    child: Row(
                      children: const [
                        Icon(
                          Icons.create_new_folder_outlined,
                          color: Colors.white,
                        ),
                        SizedBox(width: 15),
                        Text(
                          'New Folder',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              color: const Color.fromARGB(255, 70, 70, 70),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            );
          },
          backgroundColor: const Color.fromARGB(255, 55, 55, 55),
          shape: const CircleBorder(),
          elevation: 6,
          child: const Icon(Icons.my_library_add_outlined, size: 32, color: Colors.white),
        ),
      ),
    );
  }
}
