import 'package:flutter/services.dart';

import '../../models/look.dart';
import 'look_parser.dart';

/// Loads every look under `assets/looks/`.
///
/// A new look needs no code: put its JSON file in that folder (the folder is
/// already listed in pubspec.yaml) and it is picked up, ordered by file name.
class LookRepository {
  LookRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const folder = 'assets/looks/';

  final AssetBundle _bundle;

  Future<List<Look>> loadAll() async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    final paths = manifest
        .listAssets()
        .where((path) => path.startsWith(folder) && path.endsWith('.json'))
        .toList()
      ..sort();

    return [
      for (final path in paths)
        LookParser.parse(await _bundle.loadString(path), sourceName: path),
    ];
  }
}
