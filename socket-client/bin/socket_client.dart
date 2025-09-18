import 'dart:io';
import 'package:socket_client/session.dart';
import 'package:socket_http/socket_http.dart';
import 'package:socket_client/utilities.dart';

void main() async {
    stdout.writeln('\n      SOCKETS HTTP APP');
    stdout.writeln('Send HTTP requests with sockets');
    stdout.writeln('-------------------------------');

    Session session = Session();
    try {
        await session.startSession();
    } on SocketException catch (e) {
        stdout.writeln('Server socket connection failed:\n$e\n');
        return;
    } catch (e) {
        stderr.writeln('Error while attempting to start the app:\n$e\n');
        return;
    }

    bool exit = false;
    while(!exit) {
        try {
            SocketHttpRequest request = await makeRequest();
            stdout.writeln('\n----------------------------------------------------------');
            stdout.writeln('You sent the following request:\n\n${request.toString()}');
            stdout.writeln('----------------------------------------------------------');
            session.socket.write(request.toString());
        } catch (e) {
            stdout.writeln('The request cannot continue. Try again\n');
        }

        await Future.delayed(Duration(seconds: 1));
        stdout.write('\nDo you want to make another request(y/n)? ');
        exit = stdin.readLineSync() == 'n';
    }

    session.close();
}