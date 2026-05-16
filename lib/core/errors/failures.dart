abstract class Failure {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code});
}

class StorageFailure extends Failure {
  const StorageFailure(super.message, {super.code});
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.code});
}

class ImageFailure extends Failure {
  const ImageFailure(super.message, {super.code});
}

class WeatherFailure extends Failure {
  const WeatherFailure(super.message, {super.code});
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.code});
}
