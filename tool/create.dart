// Run with the Dart SDK alone. Generated projects have no workspace paths.
import 'dart:io';

const revision = 'f44b3d7e1266da68fba1366fb9e5c7512ac8c035';
const starters = ['zero', 'web', 'flutter_material', 'flutter_cupertino'];
const usage = '''
Usage: dart tool/create.dart <template> <new_directory>
Templates: zero, web, flutter_material, flutter_cupertino
Example: dart tool/create.dart zero ../audio_settings
The directory name becomes the Dart package name. Use lowercase_with_underscores.''';

void main(List<String> args) {
  if (args.length == 1 && ['--help', '-h'].contains(args.first)) {
    stdout.writeln(usage);
    return;
  }
  if (args.length != 2 || !starters.contains(args.first) || args.last.isEmpty) {
    stderr.writeln(usage);
    exitCode = 64;
    return;
  }

  final target = args.first;
  final destination = Directory(args.last).absolute;
  final name = destination.uri.pathSegments.where((part) => part.isNotEmpty).lastOrNull;
  if (name == null ||
      !RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name) ||
      const {'flutter', 'web', 'material_ui', 'cupertino_ui', 'flutter_test'}.contains(name) ||
      Directory.fromUri(Platform.script.resolve('../packages/$name')).existsSync()) {
    stderr.writeln(
      'Choose a lowercase Dart package name such as audio_settings. '
      'Avoid names that shadow Flutter, web or Native UI packages.',
    );
    exitCode = 64;
    return;
  }
  if (FileSystemEntity.typeSync(destination.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    stderr.writeln('Destination already exists. Choose a new directory.');
    exitCode = 64;
    return;
  }

  final templates = Platform.script.resolve('../templates/');
  final flutter = target.startsWith('flutter_');
  final files = <String, String>{};
  for (final part in ['common', if (flutter) 'flutter', target]) {
    final folder = Directory.fromUri(templates.resolve('$part/'));
    for (final file in folder.listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.tmpl')) continue;
      final relative = file.uri.toString().substring(folder.uri.toString().length);
      final path = relative.substring(0, relative.length - '.tmpl'.length);
      files[path] = file
          .readAsStringSync()
          .replaceAll('{{name}}', name)
          .replaceAll('{{ref}}', revision);
    }
  }

  destination.createSync(recursive: true);
  for (final entry in files.entries) {
    final file = File.fromUri(destination.uri.resolve(entry.key));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
  }
  final command = switch (target) {
    'zero' => 'dart run bin/main.dart --debug',
    'web' => 'dart run webdev serve --web-hot-reload',
    _ => 'flutter run -d chrome',
  };
  stdout.writeln(
    'Created $target in ${destination.path}. From that directory run\n'
    '  ${flutter ? "flutter" : "dart"} pub get\n  $command',
  );
}
