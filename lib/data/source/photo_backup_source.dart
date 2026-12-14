import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';

class PhotoBackupSource {
  PhotoBackupSource({Dio? dio})
      : _dio = dio ??
      Dio(
        BaseOptions(
          baseUrl:
          'https://api.cloudinary.com/v1_1/${AppConstants.cloudinaryCloudName}',
          connectTimeout: AppConstants.requestTimeout,
          sendTimeout: AppConstants.cloudinaryUploadTimeout,
          receiveTimeout: AppConstants.cloudinaryUploadTimeout,
          responseType: ResponseType.json,
        ),
      );

  final Dio _dio;

  Future<String> upload({
    required String uid,
    required String experimentId,
    required String photoId,
    required File file,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path),
      'upload_preset': AppConstants.cloudinaryUploadPreset,
      'folder': 'seedlab/$uid/$experimentId',
      'public_id': photoId,
    });

    final response = await _dio.post<dynamic>('/image/upload', data: form);
    final data = response.data;
    if (data is Map && data['secure_url'] is String) {
      return data['secure_url'] as String;
    }
    throw const ServerFailure('Upload failed');
  }

  Future<void> delete(String url) async {}

}