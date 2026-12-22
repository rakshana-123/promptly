import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/view_model.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(children: [
        for (final m in ThemeMode.values)
          RadioListTile(value: m, groupValue: lib.theme, title: Text('${m.name[0].toUpperCase()}${m.name.substring(1)} theme'), onChanged: (v) => lib.setTheme(v!)),
        ListTile(title: const Text('Clear cache'), onTap: () {
          PaintingBinding.instance.imageCache.clear();
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cache cleared')));
        }),
        ListTile(title: const Text('Reset app data'), onTap: () async {
          final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
            title: const Text('Delete saved, liked and collections?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
            ],
          ));
          if (ok == true) await lib.reset();
        }),
        const AboutListTile(applicationName: 'Promptly', applicationVersion: '1.0.0', child: Text('About Promptly')),
      ]),
    );
  }
}
