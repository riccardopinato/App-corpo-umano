import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'learning_path.dart' show LearningPathWriteQueue;

/// The existing atlas preference key, with the same string-list format.
/// The queue serializes read/modify/write across in-process page instances.
class AtlasFavoritesStore extends ChangeNotifier {
  static const _key = 'edu01_atlas_favorites_v1';
  static final _productionQueue = LearningPathWriteQueue();
  final Future<List<String>?> Function()? _read;
  final Future<bool> Function(List<String>)? _write;
  final LearningPathWriteQueue _queue;

  AtlasFavoritesStore({
    Future<List<String>?> Function()? read,
    Future<bool> Function(List<String>)? write,
    LearningPathWriteQueue? writeQueue,
  }) : _read = read,
       _write = write,
       _queue =
           writeQueue ??
           (read == null && write == null
               ? _productionQueue
               : LearningPathWriteQueue());

  Set<String> _favorites = const {};
  bool _ready = false;
  bool _busy = false;
  bool _failed = false;
  bool _disposed = false;
  Set<String> get favorites => _favorites;
  bool get ready => _ready;
  bool get busy => _busy;
  bool get failed => _failed;
  bool get canChange => _ready && !_busy && !_failed && !_disposed;

  Future<Set<String>> _load() async {
    if (_read != null) return (await _read!() ?? const <String>[]).toSet();
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return (prefs.getStringList(_key) ?? const <String>[]).toSet();
  }

  Future<bool> _save(List<String> value) async => _write != null
      ? _write!(value)
      : (await SharedPreferences.getInstance()).setStringList(_key, value);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> _run(Future<Set<String>> Function() action) async {
    if (_busy || _disposed) return false;
    _busy = true;
    _notify();
    try {
      await _queue.run(() async {
        _favorites = Set.unmodifiable(await action());
      });
      _ready = true;
      _failed = false;
      return true;
    } catch (_) {
      // Do not publish a speculative state. The user must reread the durable
      // preference before attempting a new change after an uncertain result.
      _failed = true;
      return false;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<bool> reload() => _run(_load);

  /// Explicit desired membership, not a toggle of a stale second page.
  Future<bool> setFavorite(String name, bool selected) async {
    if (!canChange || name.trim().isEmpty) return false;
    return _run(() async {
      final before = await _load();
      final staged = {...before};
      if (selected) {
        staged.add(name);
      } else {
        staged.remove(name);
      }
      if (setEquals(before, staged)) return before;
      try {
        await _save(staged.toList()..sort());
      } catch (_) {
        // A plugin can throw (or report false) after committing. Only a fresh
        // readback of the exact intended membership can settle that outcome.
      }
      final actual = await _load();
      if (!setEquals(actual, staged)) {
        throw StateError('Favorites write not confirmed');
      }
      return actual;
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// A sheet is a separate route; listen to the store here, not only to the
/// parent AtlasPage, so its label/icon reflect the confirmed state immediately.
class AtlasFavoriteButton extends StatelessWidget {
  const AtlasFavoriteButton({
    super.key,
    required this.store,
    required this.name,
  });
  final AtlasFavoritesStore store;
  final String name;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final selected = store.favorites.contains(name);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            key: const ValueKey('atlas-favorite-action'),
            onPressed: store.canChange
                ? () => store.setFavorite(name, !selected)
                : null,
            icon: Icon(selected ? Icons.star : Icons.star_border),
            label: Text(
              store.failed
                  ? 'Preferiti non verificati'
                  : store.busy
                  ? (store.ready ? 'Salvataggio…' : 'Caricamento preferiti…')
                  : !store.ready
                  ? 'Caricamento preferiti…'
                  : selected
                  ? 'Preferito'
                  : 'Aggiungi ai preferiti',
            ),
          ),
          if (store.failed)
            TextButton(
              key: const ValueKey('atlas-favorite-reload'),
              onPressed: store.busy ? null : () => store.reload(),
              child: const Text('Rileggi preferiti'),
            ),
        ],
      );
    },
  );
}
