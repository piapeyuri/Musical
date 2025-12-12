// models/folder_model.dart
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'playlist_model.dart';

part 'folder_model.g.dart';

@HiveType(typeId: 2)
class FolderModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime dateCreated;

  // NEW: We store only playlist IDs (cleaner & safer)
  @HiveField(3)
  List<String> playlistIds;

  // Stores custom order for the 4 cover previews
  @HiveField(4)
  List<String> manualCoverOrderIds;

  FolderModel({
    String? id,
    required this.name,
    DateTime? dateCreated,
    List<String>? playlistIds,
    List<String>? manualCoverOrderIds,
  }) : id = id ?? const Uuid().v4(),
       dateCreated = dateCreated ?? DateTime.now(),
       playlistIds = playlistIds ?? [],
       manualCoverOrderIds = manualCoverOrderIds ?? [];

  // ----------------------------------------------------------
  // Compute FIRST 4 cover images based on playlistIds
  // ----------------------------------------------------------
  List<String?> get coverImages {
    final playlistBox = Hive.box<PlaylistModel>('playlistsBox');

    // Use manual cover order if available
    if (manualCoverOrderIds.isNotEmpty) {
      return manualCoverOrderIds
          .map((id) => playlistBox.get(id)?.coverImage)
          .take(4)
          .toList();
    }

    // Default: take first 4 playlist covers based on folder order
    return playlistIds
        .map((id) => playlistBox.get(id)?.coverImage)
        .take(4)
        .toList();
  }

  // ----------------------------------------------------------
  // Add playlist (store ONLY playlist ID)
  // ----------------------------------------------------------
  void addPlaylist(String playlistId) {
    if (!playlistIds.contains(playlistId)) {
      playlistIds.add(playlistId);
    }
  }

  // ----------------------------------------------------------
  // Remove playlist from folder
  // ----------------------------------------------------------
  void removePlaylist(String playlistId) {
    playlistIds.remove(playlistId);
    manualCoverOrderIds.remove(playlistId);
  }

  // ----------------------------------------------------------
  // Rename folder
  // ----------------------------------------------------------
  void rename(String newName) => name = newName;
}
