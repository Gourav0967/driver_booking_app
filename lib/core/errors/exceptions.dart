abstract class Exceptions  {
  final String error;
  const Exceptions(this.error);
}

final class ServerException extends Exceptions{
  new(super.error);
}

