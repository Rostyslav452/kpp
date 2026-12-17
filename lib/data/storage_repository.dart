import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PickedImage {
  const PickedImage(this.name, this.bytes);

  final String name;
  final Uint8List bytes;

  String get extension => name.split('.').last.toLowerCase();
}

class ImagePickException implements Exception {
  const ImagePickException(this.message);

  final String message;
}

Future<PickedImage?> pickImage() async {
  final file = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (file == null) return null;
  final image = PickedImage(file.name, await file.readAsBytes());
  if (!['jpg', 'jpeg', 'png'].contains(image.extension)) {
    throw const ImagePickException('Only JPG and PNG images are allowed.');
  }
  if (image.bytes.length > 5 * 1024 * 1024) {
    throw const ImagePickException('The image must be smaller than 5 MB.');
  }
  return image;
}

abstract class StorageRepository {
  Future<String> uploadImage({
    required String folder,
    required String userId,
    required PickedImage image,
  });
}

class SupabaseStorageRepository implements StorageRepository {
  SupabaseStorageRepository({SupabaseClient? client, this.bucket = 'images'})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  final String bucket;

  @override
  Future<String> uploadImage({
    required String folder,
    required String userId,
    required PickedImage image,
  }) async {
    final path = '$folder/$userId/${DateTime.now().millisecondsSinceEpoch}.${image.extension}';
    await _client.storage.from(bucket).uploadBinary(
          path,
          image.bytes,
          fileOptions: FileOptions(
            contentType: image.extension == 'png' ? 'image/png' : 'image/jpeg',
          ),
        );
    return _client.storage.from(bucket).getPublicUrl(path);
  }
}
