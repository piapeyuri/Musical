import 'package:hive/hive.dart';

part 'library_state.g.dart';

@HiveType(typeId: 10) // must be unique across your Hive models
class LibraryState {
  @HiveField(0)
  List<String> orderedIds;

  LibraryState({required this.orderedIds});
}
