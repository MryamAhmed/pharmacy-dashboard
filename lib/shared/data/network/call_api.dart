// Package imports:
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

// Project imports:
import '../models/failure.dart';

/// Wraps a Dio request that returns a single object payload.
///
/// Supports two response shapes:
/// - Wrapped: `{ "success": true, "data": { ... } }`
/// - Direct:  `{ "_id": "...", ... }`
Future<Either<Failure, T>> callApi<T>({
  required Future<Response<dynamic>> Function() request,
  required T Function(Map<String, dynamic> data) mapSuccess,
}) async {
  try {
    final response = await request();
    final status = response.statusCode ?? 0;
    final body = response.data;

    if (status < 200 || status >= 300 || body is! Map<String, dynamic>) {
      return Left(Failure.fromResponse(response));
    }

    // Wrapped format
    if (body['success'] == true && body['data'] is Map<String, dynamic>) {
      return Right(mapSuccess(body['data'] as Map<String, dynamic>));
    }

    // Direct format
    return Right(mapSuccess(body));
  } catch (e) {
    return Left(await Failure.fromException(e));
  }
}

/// Wraps a Dio request that returns a list payload.
///
/// Supports two response shapes:
/// - Wrapped: `{ "success": true, "data": [ ... ] }`
/// - Direct:  `[ { ... }, ... ]`
Future<Either<Failure, List<T>>> callApiList<T>({
  required Future<Response<dynamic>> Function() request,
  required T Function(Map<String, dynamic> data) mapItem,
}) async {
  try {
    final response = await request();
    final status = response.statusCode ?? 0;
    final body = response.data;

    if (status < 200 || status >= 300) {
      return Left(Failure.fromResponse(response));
    }

    List<dynamic> rawList;

    // Wrapped format
    if (body is Map<String, dynamic> &&
        body['success'] == true &&
        body['data'] is List<dynamic>) {
      rawList = body['data'] as List<dynamic>;
    }
    // Direct format
    else if (body is List<dynamic>) {
      rawList = body;
    } else {
      return Left(Failure.fromResponse(response));
    }

    return Right(
      rawList.whereType<Map<String, dynamic>>().map(mapItem).toList(),
    );
  } catch (e) {
    return Left(await Failure.fromException(e));
  }
}

/// Wraps a Dio request whose response payload has no data to parse.
///
/// A 2xx counts as success **unless** the server says otherwise:
/// - the body is a map with `"success": false` → failure carrying the
///   server's `message`;
/// - [expectedData] is given and the body's `data` is a bool that differs
///   from it (e.g. verify answers `data: true`, unverify `data: false`) →
///   the server did not apply the change, so it is a failure too.
///
/// A body with no `success` key (empty / 204 / other shapes) is still
/// accepted, so endpoints whose exact reply is unknown keep working.
Future<Either<Failure, Unit>> callApiNoData({
  required Future<Response<dynamic>> Function() request,
  bool? expectedData,
}) async {
  try {
    final response = await request();
    final status = response.statusCode ?? 0;
    final body = response.data;
    if (status < 200 || status >= 300) {
      return Left(Failure.fromResponse(response));
    }
    if (body is Map<String, dynamic>) {
      // `success: false` → Failure.fromResponse reads the server's message.
      if (body['success'] == false) {
        return Left(Failure.fromResponse(response));
      }
      final data = body['data'];
      if (expectedData != null && data is bool && data != expectedData) {
        final message = body['message'];
        return Left(
          Failure(
            statusCode: status,
            message: message is String ? message : null,
          ),
        );
      }
    }
    return const Right(unit);
  } catch (e) {
    return Left(await Failure.fromException(e));
  }
}
