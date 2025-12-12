// lib/models/track_model.dart
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'track_model.g.dart';

@HiveType(typeId: 1)
class TrackModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? artist;

  @HiveField(3)
  final String path; // local file path to mp3

  @HiveField(4)
  Duration? duration;

  TrackModel({
    String? id,
    required this.title,
    required this.path,
    this.artist,
    this.duration,
  }) : id = id ?? const Uuid().v4();

  void rename(String newTitle) => title = newTitle;
  void setArtist(String artistName) => artist = artistName;
  void setDuration(Duration newDuration) => duration = newDuration;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'artist': artist,
        'path': path,
        'duration': duration?.inMilliseconds,
      };

  factory TrackModel.fromMap(Map<String, dynamic> map) => TrackModel(
        id: map['id'],
        title: map['title'],
        artist: map['artist'],
        path: map['path'],
        duration:
            map['duration'] != null ? Duration(milliseconds: map['duration']) : null,
      );
}
