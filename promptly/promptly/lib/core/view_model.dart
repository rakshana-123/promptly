import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/asset_repository.dart';
import '../domain/prompt.dart';

final repositoryProvider = Provider<PromptRepository>((_) => AssetPromptRepository());
final promptsProvider = FutureProvider((ref) => ref.watch(repositoryProvider).prompts());
final prefsProvider = Provider<SharedPreferences>((_) => throw UnimplementedError());
final libraryProvider = ChangeNotifierProvider((ref) => Library(Hive.box('user'), ref.watch(prefsProvider)));

class Library extends ChangeNotifier {
  Library(this.box, this.prefs);
  final Box box;
  final SharedPreferences prefs;

  List<String> list(String key) => List<String>.from(box.get(key, defaultValue: []));
  Map<String, List<String>> get collections => {
        for (final e in Map.from(box.get('collections', defaultValue: {
          'Favorite Prompts': [], 'AI Images': [], 'Website Designs': [], 'Marketing Prompts': []
        })).entries)
          e.key as String: List<String>.from(e.value)
      };

  void _put(String key, Object value) {
    box.put(key, value);
    notifyListeners();
  }

  void toggle(String key, String id) {
    final l = list(key);
    l.contains(id) ? l.remove(id) : l.insert(0, id);
    _put(key, l);
  }

  void remember(String key, String value) =>
      _put(key, [value, ...list(key).where((v) => v != value)].take(10).toList());

  int copies(Prompt p) => p.copies + (box.get('copy_${p.id}', defaultValue: 0) as int);
  void countCopy(String id) => _put('copy_$id', (box.get('copy_$id', defaultValue: 0) as int) + 1);

  void saveCollections(Map<String, List<String>> c) => _put('collections', c);
  void addCollection(String name) =>
      saveCollections(collections..putIfAbsent(name, () => []));
  void renameCollection(String old, String name) {
    final c = collections;
    if (name == old || c.containsKey(name)) return;
    c[name] = c.remove(old)!;
    saveCollections(c);
  }
  void deleteCollection(String name) => saveCollections(collections..remove(name));
  void toggleIn(String name, String id) {
    final c = collections;
    c[name]!.contains(id) ? c[name]!.remove(id) : c[name]!.add(id);
    saveCollections(c);
  }

  ThemeMode get theme => ThemeMode.values.byName(prefs.getString('theme') ?? 'dark');
  void setTheme(ThemeMode m) {
    prefs.setString('theme', m.name);
    notifyListeners();
  }

  Future<void> reset() async {
    await box.clear();
    await prefs.clear();
    notifyListeners();
  }
}
