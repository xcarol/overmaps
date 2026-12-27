import 'dart:io';

bool isPlatformNetworkError(dynamic error) {
  return error is SocketException ||
      error is HandshakeException ||
      error is HttpException ||
      error is TlsException;
}
