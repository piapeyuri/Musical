// models/playlist_model.dart
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'track_model.dart';

part 'playlist_model.g.dart';

@HiveType(typeId: 0)
class PlaylistModel {
  @HiveField(0)
  final String id; // Unique playlist ID

  @HiveField(1)
  String title; // Playlist title

  @HiveField(2)
  String? coverImage; // User-selected cover image

  @HiveField(3)
  List<TrackModel> tracks; // Playlist tracks

  @HiveField(4)
  DateTime dateCreated;

  @HiveField(5)
  int? gradientIndex; // gradient style

  @HiveField(6)
  String artist; // playlist creator/artist

  // NEW — stores all additional imported cover images
  @HiveField(7)
  List<String> extraCovers;

  PlaylistModel({
    String? id,
    required this.title,
    this.coverImage,
    List<TrackModel>? tracks,
    DateTime? dateCreated,
    this.gradientIndex,
    String? artist,
    List<String>? extraCovers, // <--- added
  })  : id = id ?? const Uuid().v4(),
        tracks = tracks ?? [],
        dateCreated = dateCreated ?? DateTime.now(),
        artist = artist ?? "Unknown Artist",
        extraCovers = extraCovers ?? []; // <--- added

  /// Rename the playlist
  void rename(String newTitle) {
    title = newTitle;
  }

  /// Change the main cover
  void changeCover(String newCoverPath) {
    coverImage = newCoverPath;
  }

  /// Change artist name
  void changeArtist(String newArtist) {
    artist = newArtist;
  }

  /// Add a new imported cover to the list
  void addExtraCover(String path) {
    extraCovers.add(path);
  }

  /// Remove a cover from extraCovers
  void removeExtraCover(String path) {
    extraCovers.remove(path);
  }

  /// Add a track
  void addTrack(TrackModel track) {
    tracks.add(track);
  }

  /// Remove a track
  void removeTrack(String trackId) {
    tracks.removeWhere((track) => track.id == trackId);
  }

  /// Move a track to a new position
  void moveTrack(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= tracks.length) return;
    if (newIndex < 0 || newIndex >= tracks.length) return;

    final track = tracks.removeAt(oldIndex);
    tracks.insert(newIndex, track);
  }
}
