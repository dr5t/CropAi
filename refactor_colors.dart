import 'dart:io';

void main() async {
  final libDir = Directory('lib');
  final files = libDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));

  for (final file in files) {
    if (file.path.contains('app_theme.dart')) continue;
    String content = await file.readAsString();
    bool changed = false;
    final replacements = {
      'Colors.white70': 'Theme.of(context).colorScheme.onSurface.withOpacity(0.7)',
      'Colors.white54': 'Theme.of(context).colorScheme.onSurface.withOpacity(0.54)',
      'Colors.white38': 'Theme.of(context).colorScheme.onSurface.withOpacity(0.38)',
      'Colors.white24': 'Theme.of(context).colorScheme.onSurface.withOpacity(0.24)',
      'Colors.white10': 'Theme.of(context).colorScheme.onSurface.withOpacity(0.1)',
      'Colors.white': 'Theme.of(context).colorScheme.onSurface',
      'AppColors.glassWhite': 'Theme.of(context).cardTheme.color!',
      'AppColors.glassBorder': '(Theme.of(context).cardTheme.shape as RoundedRectangleBorder).side.color',
    };

    for (final entry in replacements.entries) {
      if (content.contains(entry.key)) {
        content = content.replaceAll('const TextStyle', 'TextStyle');
        content = content.replaceAll('const Icon', 'Icon');
        content = content.replaceAll(entry.key, entry.value);
        changed = true;
      }
    }

    if (changed) {
      await file.writeAsString(content);
      print('Updated ${file.path}');
    }
  }
}
