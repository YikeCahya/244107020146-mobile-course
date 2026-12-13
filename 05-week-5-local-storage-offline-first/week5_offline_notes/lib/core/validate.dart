/// Mengembalikan pesan error, atau null jika judul valid.
String? validateNoteTitle(String? title) {
  if (title == null || title.trim().isEmpty) {
    return 'Judul tidak boleh kosong';
  }
  return null;
}
