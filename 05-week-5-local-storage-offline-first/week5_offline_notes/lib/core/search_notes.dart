import 'package:week5_offline_notes/data/local/note.dart';

List<Note> searchNotesByTitle(List<Note> notes, String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return List<Note>.from(notes);

  return notes.where((note) {
    return note.title.toLowerCase().contains(normalizedQuery);
  }).toList();
}
