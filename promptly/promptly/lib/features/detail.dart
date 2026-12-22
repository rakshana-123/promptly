import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/view_model.dart';

class DetailScreen extends ConsumerStatefulWidget {
  const DetailScreen(this.id, {super.key});
  final String id;
  @override
  ConsumerState<DetailScreen> createState() => _DetailState();
}

class _DetailState extends ConsumerState<DetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(libraryProvider).remember('recent', widget.id));
  }

  @override
  Widget build(BuildContext context) {
    final lib = ref.watch(libraryProvider);
    final all = ref.watch(promptsProvider).valueOrNull;
    if (all == null) return const Scaffold();
    final p = all.firstWhere((p) => p.id == widget.id);
    final saved = lib.list('saved').contains(p.id), liked = lib.list('liked').contains(p.id);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Hero(tag: p.id, child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(p.image, height: 280, width: double.infinity, fit: BoxFit.cover))),
        const SizedBox(height: 16),
        Text(p.title, style: Theme.of(context).textTheme.headlineSmall),
        Text('${p.category}. Copied ${lib.copies(p)} times'),
        const SizedBox(height: 8),
        Text(p.description),
        Wrap(spacing: 8, children: [for (final t in p.tags) Chip(label: Text(t))]),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF6366F1))),
          child: SelectableText.rich(TextSpan(
            style: const TextStyle(fontFamily: 'monospace', color: Colors.white, height: 1.5),
            children: [
              for (final m in RegExp(r'\[[^\]]*\]|[^\[]+|\[').allMatches(p.prompt))
                TextSpan(text: m[0], style: m[0]!.endsWith(']') ? const TextStyle(color: Color(0xFF22C55E)) : null),
            ],
          )),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.copy),
          label: const Text('Copy prompt'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: p.prompt));
            lib.countCopy(p.id);
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt copied successfully')));
          },
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          IconButton(tooltip: 'Save', icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border), onPressed: () => lib.toggle('saved', p.id)),
          IconButton(tooltip: 'Like', icon: Icon(liked ? Icons.favorite : Icons.favorite_border), onPressed: () => lib.toggle('liked', p.id)),
          IconButton(tooltip: 'Share', icon: const Icon(Icons.share), onPressed: () => Share.share(p.prompt)),
          PopupMenuButton<String>(
            tooltip: 'Add to collection',
            icon: const Icon(Icons.playlist_add),
            onSelected: (n) => lib.toggleIn(n, p.id),
            itemBuilder: (_) => [for (final e in lib.collections.entries) CheckedPopupMenuItem(value: e.key, checked: e.value.contains(p.id), child: Text(e.key))],
          ),
        ]),
      ]),
    );
  }
}
