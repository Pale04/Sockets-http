import 'dart:io';
import 'package:socket_server/request_handler.dart';

void main() async {
    final server = await ServerSocket.bind(InternetAddress.anyIPv4, 4000);
    stdout.writeln('Server listening on Port: ${server.port}\n');

    server.listen(
        (client) {
            RequestHandler.handleRequest(client);
        },
        onError: (error) {
            print(error);
        }
    );
}