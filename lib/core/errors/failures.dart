sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Failure &&
              other.runtimeType == runtimeType &&
              other.message == message;

  @override
  int get hashCode => Object.hash(runtimeType, message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'The request took too long']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong. Try again.']);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class PermissionFailure extends Failure {
  const PermissionFailure(
      [super.message = 'You do not have access to this item']);
}

class DevicePermissionFailure extends Failure {
  const DevicePermissionFailure([
    super.message = 'Camera or storage access is needed',
  ]);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Item not found']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Could not read or save the file']);
}

class RuleFailure extends Failure {
  const RuleFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong. Try again.']);
}