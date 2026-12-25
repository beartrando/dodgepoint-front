/// Сервер не ответил (TASK-196): выключен, перезапускается или нет сети. Токены и прочее
/// сохранённое при этом верны — запрос нужно повторить.
class ServerUnavailableException implements Exception {
  final Object cause;

  const ServerUnavailableException(this.cause);

  @override
  String toString() => 'ServerUnavailableException: $cause';
}
