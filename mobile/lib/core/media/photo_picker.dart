import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../errors/failure.dart';
import '../errors/result.dart';

abstract interface class PhotoPicker {
  /// Returns null when the user cancels.
  Future<Result<Uint8List?>> pick();
}

class GalleryPhotoPicker implements PhotoPicker {
  final _picker = ImagePicker();

  @override
  Future<Result<Uint8List?>> pick() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      return Ok(await file?.readAsBytes());
    } catch (e) {
      developer.log('Photo picker failed: ${e.runtimeType}', name: 'media');
      return const Err(
        ValidationFailure(
          'We couldn’t open that photo. Check photo access in your settings.',
        ),
      );
    }
  }
}
