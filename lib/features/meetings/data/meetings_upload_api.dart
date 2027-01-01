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

  Future<String> startStreamingUpload({
    required String backendMeetingId,
    required String contentType,
  }) async {
    final response = await _dio.post(
      '/audio/streaming/start',
      data: {'meeting_id': backendMeetingId, 'content_type': contentType},
    );
    return response.data['audio_id'] as String;
  }

  Future<void> uploadChunk({
    required String audioId,
    required int chunkIndex,
    required File file,
    required String contentType,
  }) async {
    final formData = FormData.fromMap({
      'chunk_index': chunkIndex,
      'file': await MultipartFile.fromFile(file.path, contentType: DioMediaType.parse(contentType)),
    });
    await _dio.post('/audio/$audioId/chunks', data: formData);
  }

  /// A 409 here means the backend already considers this recording
  /// finalized (e.g. a previous attempt's response was lost but the call
  /// actually went through) -- treated as success by the caller, not
  /// surfaced as [AlreadyFinalizedException] only where that distinction
  /// matters.
  Future<void> finalizeStream({required String audioId}) async {
    try {
      await _dio.post('/audio/$audioId/finalize-stream');
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw AlreadyFinalizedException();
      }
      rethrow;
    }
  }

  /// For a streaming recording, registerMeeting is called right at the
  /// start of capture (so chunks have somewhere to upload against) --
  /// before ended_at is known, and registerMeeting is a no-op on a
  /// meeting that already exists. Nothing else ever tells the backend
  /// the meeting actually finished, so its status would stay "recording"
  /// forever without this call (idempotent: safe to call again).
  Future<void> completeMeeting({required String backendMeetingId}) async {
    await _dio.post('/meetings/$backendMeetingId/complete');
  }

  /// Called when a streaming-enabled recording is discarded, so the
  /// already-registered backend meeting (and its uploaded chunks/storage)
  /// don't linger forever with nothing ever telling the backend it's gone.
  /// A 404 means it's already gone (e.g. a retried call) -- treated as
  /// success.
  Future<void> deleteMeeting({required String backendMeetingId}) async {
    try {
      await _dio.delete('/meetings/$backendMeetingId');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return;
      rethrow;
    }
  }
}

/// Thrown by [MeetingsUploadApi.finalizeStream] when the backend reports
/// (via 409) that this recording was already finalized -- callers should
/// treat this the same as a successful finalize, not as a failure to retry.
class AlreadyFinalizedException implements Exception {}

class UploadUrlInfo {
  const UploadUrlInfo({required this.uploadUrl, required this.audioId});
  final String uploadUrl;
  final String audioId;
}
