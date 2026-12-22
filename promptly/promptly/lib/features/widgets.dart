import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import '../core/view_model.dart';
import '../domain/prompt.dart';

class PromptGrid extends ConsumerWidget {
  const PromptGrid(this.items, {super.key});
  final List<Prompt> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryProvider);
    if (items.isEmpty) return const Center(child: Text('No prompts here yet. Browse Home to add some.'));
    final width = MediaQuery.sizeOf(context).width;
    return MasonryGridView.count(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      crossAxisCount: width > 600 ? 4 : 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      itemCount: items.length,
      itemBuilder: (context, i) {
        final p = items[i];
        final saved = lib.list('saved').contains(p.id);
        return Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/prompt/${p.id}'),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AspectRatio(
                aspectRatio: const [0.75, 1.0, 0.85][i % 3],
                child: Hero(tag: p.id, child: Image.asset(p.image, fit: BoxFit.cover, width: double.infinity, cacheWidth: 480)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              Row(children: [
                const SizedBox(width: 10),
                Expanded(child: Text('${p.category}\n♥ ${p.likes + (lib.list('liked').contains(p.id) ? 1 : 0)}', style: Theme.of(context).textTheme.bodySmall)),
                IconButton(
                  tooltip: saved ? 'Remove from saved' : 'Save',
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                  onPressed: () => lib.toggle('saved', p.id),
                ),
              ]),
            ]),
          ),
        ).animate().fadeIn(duration: 250.ms);
      },
    );
  }
}

Future<String?> askName(BuildContext context, [String initial = '']) {
  var value = initial;
  return showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Collection name'),
      content: TextFormField(initialValue: initial, autofocus: true, onChanged: (v) => value = v),
      actions: [TextButton(onPressed: () => Navigator.pop(c, value.trim().isEmpty ? null : value.trim()), child: const Text('Save'))],
    ),
  );
}
