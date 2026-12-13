import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class UploadedProductImage {
  const UploadedProductImage({required this.url, required this.publicId});

  final String url;
  final String publicId;
}

/// Uploads public product photos with the configured unsigned Cloudinary preset.
/// These identifiers are public client settings; never put the API secret here.
class CloudinaryImageUploader {
  const CloudinaryImageUploader({http.Client? client}) : _client = client;

  static const _cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'vpa1iuam',
  );
  static const _uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'hymwdj2m',
  );
  static const maxImageBytes = 8 * 1024 * 1024;

  final http.Client? _client;

  Future<UploadedProductImage> upload({
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (bytes.isEmpty) throw StateError('The selected photo is empty.');
    if (bytes.length > maxImageBytes) {
      throw StateError('Choose a photo smaller than 8 MB.');
    }

    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final uri = Uri.https(
      'api.cloudinary.com',
      '/v1_1/$_cloudName/image/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: safeName.isEmpty ? 'product.jpg' : safeName,
        ),
      );

    final ownsClient = _client == null;
    final client = _client ?? http.Client();
    try {
      final response = await client.send(request);
      final body = await response.stream.bytesToString();
      final decoded = jsonDecode(body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final errorObject = decoded is Map<String, dynamic>
            ? decoded['error']
            : null;
        final message = errorObject is Map<String, dynamic>
            ? errorObject['message']
            : null;
        throw StateError(
          message?.toString() ?? 'Cloudinary photo upload failed.',
        );
      }
      if (decoded is! Map<String, dynamic> ||
          decoded['secure_url'] is! String ||
          decoded['public_id'] is! String) {
        throw StateError('Cloudinary returned an incomplete photo URL.');
      }

      return UploadedProductImage(
        url: decoded['secure_url'] as String,
        publicId: decoded['public_id'] as String,
      );
    } finally {
      if (ownsClient) client.close();
    }
  }
}
