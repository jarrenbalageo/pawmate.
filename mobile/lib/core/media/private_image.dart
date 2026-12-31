import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../network/api_client.dart';

/// Loads authenticated images. Photo URLs are unique per upload, so they cache safely.
class PrivateImageCache {
  PrivateImageCache(this._api);

  static const _limit = 60;
  final ApiClient _api;
  final _entries = <String, Future<Uint8List?>>{};

  Future<Uint8List?> load(String path) {
    final cached = _entries.remove(path);
    if (cached != null) return _entries[path] = cached;
    if (_entries.length >= _limit) _entries.remove(_entries.keys.first);
    return _entries[path] = _api
        .getBytes(path)
        .then(
          (result) => result.fold((_) {
            _entries.remove(path);
            return null;
          }, (bytes) => bytes),
        );
  }

  void clear() => _entries.clear();
}

class PrivateImageScope extends InheritedWidget {
  const PrivateImageScope({
    super.key,
    required this.cache,
    required super.child,
  });

  final PrivateImageCache cache;

  @override
  bool updateShouldNotify(PrivateImageScope old) => old.cache != cache;
}

class PrivateImage extends StatelessWidget {
  const PrivateImage({
    super.key,
    required this.path,
    required this.label,
    this.fallback = Icons.image_outlined,
    this.fit = BoxFit.cover,
  });

  final String? path;
  final String label;
  final IconData fallback;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppColors.sandSoft,
      child: Center(
        child: FractionallySizedBox(
          widthFactor: 0.4,
          heightFactor: 0.4,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 64, maxHeight: 64),
              child: SizedBox.expand(
                child: FittedBox(
                  child: Icon(fallback, color: AppColors.sandInk),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final cache = context
        .dependOnInheritedWidgetOfExactType<PrivateImageScope>()
        ?.cache;
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: path == null || cache == null
          ? placeholder
          : FutureBuilder(
              key: ValueKey(path),
              future: cache.load(path!),
              builder: (context, snapshot) => snapshot.data == null
                  ? placeholder
                  : Image.memory(
                      snapshot.data!,
                      fit: fit,
                      width: double.infinity,
                      height: double.infinity,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
            ),
    );
  }
}
