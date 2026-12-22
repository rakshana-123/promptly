import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/view_model.dart';
import '../domain/prompt.dart';
import 'widgets.dart';
import 'settings.dart';

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int tab = 0, shown = 20, seed = 0;
  String query = '';
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void open(String title, List<Prompt> Function() items) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => Consumer(builder: (_, ref, __) {
            ref.watch(libraryProvider);
            return Scaffold(appBar: AppBar(title: Text(title)), body: PromptGrid(items()));
          })));

  @override
  Widget build(BuildContext context) {
    final lib = ref.watch(libraryProvider);
    final data = ref.watch(promptsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Promptly'), actions: [
        IconButton(tooltip: 'Settings', icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
      ]),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load prompts: $e')),
        data: (all) => [() => home(all), () => find(all, lib), () => categories(all), () => boards(all, lib), () => library(all, lib)][tab](),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.category_outlined), label: 'Categories'),
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Collections'),
          NavigationDestination(icon: Icon(Icons.bookmarks_outlined), label: 'Library'),
        ],
      ),
    );
  }

  Widget home(List<Prompt> all) {
    final items = [...all];
    if (seed > 0) items.shuffle(Random(seed));
    return RefreshIndicator(
      onRefresh: () async => setState(() { seed++; shown = 20; }),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 400 && shown < items.length) setState(() => shown += 20);
          return false;
        },
        child: PromptGrid(items.take(shown).toList()),
      ),
    );
  }

  Widget find(List<Prompt> all, Library lib) {
    Widget chips(String label, List<String> words) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(label),
            for (final w in words)
              ActionChip(label: Text(w), onPressed: () => setState(() { search.text = w; query = w; lib.remember('searches', w); })),
          ]),
        );
    final suggestions = {for (final p in all) p.category}
        .where((c) => c.toLowerCase().contains(query.toLowerCase())).take(4).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: search,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Title, category or tag'),
          onChanged: (v) => setState(() => query = v),
          onSubmitted: (v) { if (v.trim().isNotEmpty) lib.remember('searches', v.trim()); },
        ),
      ),
      if (query.isEmpty) ...[chips('Recent', lib.list('searches')), chips('Trending', ['Cinematic', 'Flutter', 'Resume', 'Reels'])]
      else chips('Suggestions', suggestions),
      Expanded(child: PromptGrid(query.isEmpty ? all.take(10).toList() : all.where((p) => p.matches(query)).toList())),
    ]);
  }

  Widget categories(List<Prompt> all) {
    final cats = {for (final p in all) p.category: p.image};
    return GridView.count(
      crossAxisCount: 2, padding: const EdgeInsets.all(12), mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.6,
      children: [
        for (final e in cats.entries)
          Card(
            margin: EdgeInsets.zero, clipBehavior: Clip.antiAlias,
            child: Ink.image(
              image: AssetImage(e.value), fit: BoxFit.cover,
              child: InkWell(
                onTap: () => open(e.key, () => all.where((p) => p.category == e.key).toList()),
                child: Center(child: Text(e.key, textAlign: TextAlign.center, style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, shadows: [Shadow(blurRadius: 8)]))),
              ),
            ),
          ),
      ],
    );
  }

  List<Prompt> pick(List<Prompt> all, List<String> ids) =>
      [for (final id in ids) ...all.where((p) => p.id == id)];

  Widget boards(List<Prompt> all, Library lib) => ListView(children: [
        ListTile(leading: const Icon(Icons.add), title: const Text('New collection'), onTap: () async {
          final n = await askName(context);
          if (n != null) lib.addCollection(n);
        }),
        for (final e in lib.collections.entries)
          ListTile(
            title: Text(e.key),
            subtitle: Text('${e.value.length} prompts'),
            onTap: () => open(e.key, () => pick(all, lib.collections[e.key] ?? [])),
            trailing: PopupMenuButton<String>(
              onSelected: (a) async {
                if (a == 'delete') {
                  lib.deleteCollection(e.key);
                  return;
                }
                final n = await askName(context, e.key);
                if (n != null) lib.renameCollection(e.key, n);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('Rename')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
      ]);

  Widget library(List<Prompt> all, Library lib) => ListView(children: [
        for (final s in const {'Saved prompts': 'saved', 'Liked prompts': 'liked', 'Recently viewed': 'recent'}.entries)
          ListTile(
            title: Text(s.key),
            subtitle: Text('${lib.list(s.value).length} prompts'),
            onTap: () => open(s.key, () => pick(all, lib.list(s.value))),
          ),
        ListTile(title: const Text('Collections'), onTap: () => setState(() => tab = 3)),
      ]);
}
