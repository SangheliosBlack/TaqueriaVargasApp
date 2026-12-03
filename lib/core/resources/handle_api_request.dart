import 'package:dio/dio.dart';
import 'package:taqueria_vargas/core/constants/app_constants.dart';
import 'package:taqueria_vargas/core/utils/errors/datasource_exception.dart';

Future<T> handleApiRequest<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (dioError) {
    final message = dioError.message ?? "";

    if (dioError.response?.statusCode == 401) {
      throw ServerException(
        message: AppConstants.dioNotAuthorized,
        statusCode: 401,
        originalError: dioError,
      );
    }

    if (dioError.type == DioExceptionType.connectionTimeout) {
      throw NetworkException(
        message: AppConstants.dioExceptionTimeOut,
        originalError: dioError,
        statusCode: 408,
      );
    } else if (dioError.type == DioExceptionType.badResponse) {
      final statusCode = dioError.response?.statusCode;

      throw ServerException(
        message: _serverErrorMessage(dioError),
        statusCode: statusCode ?? 0,
        originalError: dioError,
      );
    } else if (dioError.type == DioExceptionType.unknown) {
      throw NetworkException(
        message: AppConstants.dioExceptionNoInternetConnection,
        originalError: dioError,
      );
    } else {
      throw UnknownException(
        message: message,
        originalError: dioError,
        statusCode: 401,
      );
    }
  } catch (e) {
    throw UnknownException(
      message: '${AppConstants.unknowErrorMessage}: $e',
      originalError: e,
      statusCode: 500,
    );
  }
}

String _serverErrorMessage(DioException error) {
  final responseData = error.response?.data;

  if (responseData is Map) {
    final responseMessage = responseData['message'];
    if (responseMessage is String && responseMessage.trim().isNotEmpty) {
      return responseMessage;
    }
  }

  final statusMessage = error.response?.statusMessage;
  if (statusMessage != null && statusMessage.trim().isNotEmpty) {
    return statusMessage;
  }

  final errorMessage = error.message;
  if (errorMessage != null && errorMessage.trim().isNotEmpty) {
    return errorMessage;
  }

  return 'El servidor devolvió un error (${error.response?.statusCode ?? 0})';
}
