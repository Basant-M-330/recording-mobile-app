import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

/// Talks to the real `/meetings` and `/audio/*` endpoints from the backend
/// API contract (see docs/backend_setup.md in the meetmind-backend repo).
/// If a call fails (offline, backend down, transient error),
/// [UploadQueueProcessor] catches it and reschedules with backoff rather
/// than losing the recording. Nothing here fabricates a response.
class MeetingsUploadApi {
  MeetingsUploadApi({required ApiClient apiClient}) : _dio = apiClient.dio;

  final Dio _dio;

  Future<String> registerMeeting({
    required String meetingId,
    required String title,
    required DateTime startedAt,
    DateTime? endedAt,
  }) async {
    final response = await _dio.post(
      '/meetings',
      data: {
        'client_meeting_id': meetingId,
        'title': title,
        'started_at': startedAt.toUtc().toIso8601String(),
        if (endedAt != null) 'ended_at': endedAt.toUtc().toIso8601String(),
      },
    );
    return response.data['id'] as String;
  }

  Future<UploadUrlInfo> requestUploadUrl({
    required String backendMeetingId,
    required String contentType,
  }) async {
    final response = await _dio.post(
      '/audio/upload-url',
      data: {'meeting_id': backendMeetingId, 'content_type': contentType},
    );
    return UploadUrlInfo(
      uploadUrl: response.data['upload_url'] as String,
      audioId: response.data['audio_id'] as String,
    );
  }

  Future<void> uploadFileToUrl({required String uploadUrl, required File file, required String contentType}) async {
    await Dio().put(
      uploadUrl,
      data: file.openRead(),
      options: Options(
        headers: {
          Headers.contentLengthHeader: await file.length(),
          Headers.contentTypeHeader: contentType,
        },
      ),
    );
  }

  Future<void> completeUpload({required String audioId}) async {
    await _dio.post('/audio/complete-upload', data: {'audio_id': audioId});
  }
}

class UploadUrlInfo {
  const UploadUrlInfo({required this.uploadUrl, required this.audioId});
  final String uploadUrl;
  final String audioId;
}
