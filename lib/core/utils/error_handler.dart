import '../errors/failures.dart';
import '../constants/app_constants.dart';

class ErrorHandler {
  static String getErrorMessage(Failure failure) {
    switch (failure.runtimeType) {
      case NetworkFailure:
        return failure.message ?? AppConstants.networkErrorMessage;
      case AuthenticationFailure:
        return failure.message ?? AppConstants.authenticationErrorMessage;
      case ServerFailure:
        return failure.message ?? 'Server error occurred';
      case CacheFailure:
        return failure.message ?? 'Local storage error occurred';
      default:
        return failure.message ?? AppConstants.genericErrorMessage;
    }
  }

  static Failure handleException(dynamic exception) {
    if (exception.toString().contains('SocketException') ||
        exception.toString().contains('NetworkException')) {
      return NetworkFailure(AppConstants.networkErrorMessage);
    }

    if (exception.toString().contains('401') ||
        exception.toString().contains('Unauthorized')) {
      return AuthenticationFailure(AppConstants.authenticationErrorMessage);
    }

    if (exception.toString().contains('500') ||
        exception.toString().contains('Server')) {
      return ServerFailure('Server error occurred');
    }

    return UnknownFailure(exception.toString());
  }
}
