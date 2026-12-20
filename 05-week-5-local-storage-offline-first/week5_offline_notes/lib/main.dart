import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'ai/ai_service.dart';
import 'core/beta_telemetry.dart';
import 'data/local/note.dart';
import 'data/models/post.dart';
import 'data/repositories/note_repository.dart';
import 'data/repositories/post_repository.dart';
import 'data/sync.dart';
import 'pages/note_detail_page.dart';
import 'pages/ai_chat_page.dart';
import 'widgets/new_note_dialog.dart';
import 'widgets/note_tile.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BetaTelemetry.initialize();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.noteRepository,
    this.postRepository,
    this.syncService,
    this.aiService,
  });

  final NoteRepository? noteRepository;
  final PostRepository? postRepository;
  final SyncService? syncService;
  final AiService? aiService;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final NoteRepository _notes;
  late final SyncService _sync;
  late final AiService _ai;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _notes = widget.noteRepository ?? NoteRepository();
    _sync =
        widget.syncService ??
        SyncService(postRepository: widget.postRepository);
    _ai = widget.aiService ?? AiService.platform();
    _router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => HomePage(
            noteRepository: _notes,
            syncService: _sync,
            aiService: _ai,
          ),
        ),
        GoRoute(
          path: '/note/:id',
          builder: (context, state) => NoteDetailPage(
            repository: _notes,
            noteId: state.pathParameters['id']!,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Catatan Offline',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.noteRepository,
    required this.syncService,
    required this.aiService,
  });

  final NoteRepository noteRepository;
  final SyncService syncService;
  final AiService aiService;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Catatan Offline'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Catatan', icon: Icon(Icons.note_alt_outlined)),
              Tab(text: 'Posts', icon: Icon(Icons.cloud_download_outlined)),
              Tab(text: 'AI Chat', icon: Icon(Icons.chat_bubble_outline)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            NotesPage(repository: noteRepository, syncService: syncService),
            PostsPage(syncService: syncService),
            AiChatPage(aiService: aiService),
          ],
        ),
      ),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({
    super.key,
    required this.repository,
    required this.syncService,
  });

  final NoteRepository repository;
  final SyncService syncService;

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  static const _pageSize = 40;

  List<Note> _notes = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _syncing = false;
  bool _hasMore = true;
  int _dirtyCount = 0;
  int _loadGeneration = 0;
  String? _error;
  String? _pageError;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _searchText = ValueNotifier('');
  final ScrollController _notesScrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchText.dispose();
    _searchController.dispose();
    _notesScrollController
      ..removeListener(_loadNextPageWhenNeeded)
      ..dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _notesScrollController.addListener(_loadNextPageWhenNeeded);
    unawaited(_loadFirstPage(refreshDirtyCount: true));
  }

  Future<void> _loadFirstPage({
    String? query,
    bool refreshDirtyCount = false,
  }) async {
    final generation = ++_loadGeneration;
    final nextQuery = (query ?? _query).trim();
    if (_notesScrollController.hasClients &&
        _notesScrollController.offset > 0) {
      _notesScrollController.jumpTo(0);
    }
    setState(() {
      _query = nextQuery;
      _notes = [];
      _loading = true;
      _loadingMore = false;
      _hasMore = true;
      _error = null;
      _pageError = null;
    });

    try {
      final notesFuture = widget.repository.fetchNotesPage(
        limit: _pageSize + 1,
        offset: 0,
        query: nextQuery,
      );
      final notes = await notesFuture;
      final dirtyCount = refreshDirtyCount
          ? await widget.repository.countDirty()
          : _dirtyCount;
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _notes = notes.take(_pageSize).toList();
        _dirtyCount = dirtyCount;
        _hasMore = notes.length > _pageSize;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _error = 'Catatan gagal dimuat: $error';
        _loading = false;
      });
    }
  }

  void _scheduleSearch(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      unawaited(_loadFirstPage(query: value));
    });
  }

  void _loadNextPageWhenNeeded() {
    if (!_notesScrollController.hasClients ||
        _notesScrollController.position.extentAfter >= 300) {
      return;
    }
    unawaited(_loadNextPage());
  }

  Future<void> _loadNextPage() async {
    if (_loading || _loadingMore || !_hasMore || _pageError != null) return;
    final generation = _loadGeneration;
    setState(() {
      _loadingMore = true;
      _pageError = null;
    });

    try {
      final notes = await widget.repository.fetchNotesPage(
        limit: _pageSize + 1,
        offset: _notes.length,
        query: _query,
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _notes.addAll(notes.take(_pageSize));
        _hasMore = notes.length > _pageSize;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _loadingMore = false;
        _pageError = 'Gagal memuat catatan berikutnya: $error';
      });
    }
  }

  Future<void> _addNote() async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const NewNoteDialog(),
    );
    if (result == null) return;

    try {
      await widget.repository.addNote(title: result.$1, body: result.$2);
      await BetaTelemetry.logEvent('note_created');
      await _loadFirstPage(refreshDirtyCount: true);
    } catch (error) {
      if (mounted) _showMessage('Catatan gagal disimpan: $error');
    }
  }

  Future<void> _deleteNote(Note note) async {
    if (note.id == null) return;
    try {
      await widget.repository.deleteNote(note.id!);
      await _loadFirstPage(refreshDirtyCount: true);
    } catch (error) {
      if (mounted) _showMessage('Catatan gagal dihapus: $error');
    }
  }

  Future<void> _syncNotes() async {
    setState(() => _syncing = true);
    try {
      final count = await widget.syncService.syncNotes();
      await BetaTelemetry.logEvent('notes_synced');
      await _loadFirstPage(refreshDirtyCount: true);
      if (mounted) {
        _showMessage(
          count == 0
              ? 'Tidak ada catatan untuk disinkronkan.'
              : '$count catatan tersinkron.',
        );
      }
    } catch (error) {
      if (mounted) _showMessage('Sinkronisasi gagal: $error');
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: ValueListenableBuilder<String>(
                    valueListenable: _searchText,
                    builder: (context, searchText, child) => TextField(
                      key: const Key('note-search-field'),
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Cari judul catatan',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: searchText.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Hapus pencarian',
                                onPressed: () {
                                  _searchController.clear();
                                  _searchText.value = '';
                                  _scheduleSearch('');
                                },
                                icon: const Icon(Icons.clear),
                              ),
                      ),
                      onChanged: (value) {
                        _searchText.value = value;
                        _scheduleSearch(value);
                      },
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    _dirtyCount == 0
                        ? 'Catatan disimpan di perangkat'
                        : '$_dirtyCount catatan belum disinkronkan',
                  ),
                  trailing: TextButton.icon(
                    onPressed: _syncing ? null : _syncNotes,
                    icon: _syncing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync),
                    label: const Text('Sync'),
                  ),
                ),
                Expanded(
                  child: _notes.isEmpty
                      ? Center(
                          child: Text(
                            _query.isEmpty
                                ? 'Belum ada catatan. Tekan + untuk menambah.'
                                : 'Tidak ada catatan yang cocok.',
                          ),
                        )
                      : ListView.builder(
                          key: const Key('notes-list'),
                          controller: _notesScrollController,
                          itemCount:
                              _notes.length +
                              (_hasMore || _loadingMore || _pageError != null
                                  ? 1
                                  : 0),
                          itemBuilder: (context, index) {
                            if (index == _notes.length) {
                              if (_pageError != null) {
                                return Center(
                                  child: TextButton(
                                    onPressed: _loadNextPage,
                                    child: Text(_pageError!),
                                  ),
                                );
                              }
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            final note = _notes[index];
                            return NoteTile(
                              note: note,
                              onTap: note.id == null
                                  ? null
                                  : () => context.push('/note/${note.id}'),
                              onDelete: () => _deleteNote(note),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        tooltip: 'Tambah catatan',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class PostsPage extends StatefulWidget {
  const PostsPage({super.key, required this.syncService});

  final SyncService syncService;

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  List<Post> _posts = [];
  bool _loadingCache = true;
  bool _refreshing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCacheThenRefresh();
  }

  Future<void> _loadCacheThenRefresh() async {
    try {
      final cached = await widget.syncService.readCachedPosts();
      if (!mounted) return;
      setState(() {
        _posts = cached;
        _loadingCache = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Cache gagal dibaca: $error';
        _loadingCache = false;
      });
    }
    if (mounted) unawaited(_refreshPosts());
  }

  Future<void> _refreshPosts() async {
    setState(() {
      _refreshing = true;
      _error = null;
    });
    try {
      final posts = await widget.syncService.refreshPosts();
      if (mounted) setState(() => _posts = posts);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = _posts.isEmpty
              ? 'Tidak dapat memuat post. Sambungkan ke internet untuk mencoba lagi.'
              : 'Tidak dapat memperbarui. Menampilkan post yang tersimpan di perangkat.',
        );
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingCache && _posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        ListTile(
          title: Text(
            _error ??
                (_refreshing
                    ? 'Menampilkan cache, memeriksa data terbaru…'
                    : 'Data post tersimpan di perangkat'),
          ),
          trailing: IconButton(
            tooltip: 'Muat ulang',
            onPressed: _refreshing ? null : _refreshPosts,
            icon: _refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ),
        Expanded(
          child: _posts.isEmpty
              ? Center(
                  child: Text(
                    'Belum ada post tersimpan.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: _posts.length,
                  itemBuilder: (context, index) {
                    final post = _posts[index];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${post.id}')),
                      title: Text(post.title),
                      subtitle: Text(post.body),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
