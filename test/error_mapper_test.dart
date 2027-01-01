import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedlab_notebook/core/errors/error_mapper.dart';
import 'package:seedlab_notebook/core/errors/failures.dart';

void main() {
  DioException dioError(DioExceptionType type) => DioException(
        requestOptions: RequestOptions(path: '/'),
        type: type,
      );

  test('transformTimeout maps to TimeoutFailure', () {
    final failure =
        ErrorMapper.map(dioError(DioExceptionType.transformTimeout));
    expect(failure, isA<TimeoutFailure>());
  });

  test('every Dio error type maps to a Failure without throwing', () {
    for (final type in DioExceptionType.values) {
      expect(
        () => ErrorMapper.map(dioError(type)),
        returnsNormally,
        reason: 'DioExceptionType.$type threw',
      );
    }
  });
}