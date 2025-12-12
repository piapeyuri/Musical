import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Import your Hive models
import 'models/track_model.dart';
import 'models/playlist_model.dart';
import 'models/folder_model.dart';
import 'hive/library_state.dart';

// Import your main screen
import 'screens/library_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register all Hive adapters
  Hive.registerAdapter(TrackModelAdapter());
  Hive.registerAdapter(PlaylistModelAdapter());
  Hive.registerAdapter(FolderModelAdapter());
  Hive.registerAdapter(LibraryStateAdapter()); // NEW for library ordering

  // Open boxes
  await Hive.openBox<TrackModel>('tracksBox');
  await Hive.openBox<PlaylistModel>('playlistsBox');
  await Hive.openBox<FolderModel>('foldersBox');
  await Hive.openBox<LibraryState>('libraryItemsBox'); // NEW

  runApp(const MyMusicApp());
}

class MyMusicApp extends StatelessWidget {
  const MyMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Music App',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
      ),
      home: const LibraryScreen(),
    );
  }
}
