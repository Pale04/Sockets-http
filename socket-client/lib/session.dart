import 'dart:io';
import 'dart:typed_data';

import 'package:socket_http/socket_http.dart';

class Session {
    static final Session _instance = Session._internal();

    late final String _localIp;
    final String _serverIp = 'localhost';
    final int _port = 4000;
    late final Socket _socket;

    String get ip => _localIp;
    Socket get socket => _socket;

    factory Session() {
        return _instance;
    }

    Session._internal();

    Future<void> startSession() async {
        await _initializeLocalIp();
        await _initilizeSocket();

        _socket.listen(
            (Uint8List data) async {
                final serverResponse = String.fromCharCodes(data);
                stdout.writeln('------------------------------------------');
                stdout.writeln('Response:\n\n$serverResponse');
                stdout.writeln('------------------------------------------');

                SocketHttpResponse response = SocketHttpResponse.fromString(serverResponse);
                if (response.body != null && response.body!.trim().isNotEmpty) {
                    await _saveResource(response);
                }
            },
            onError: (error) {
                stdout.writeln('An unexpected error ocurred.\n$error');
                _socket.destroy();
            }
        );
    }

    Future<void> _initializeLocalIp() async {
        List<NetworkInterface> interfaces = await NetworkInterface.list(
            type: InternetAddressType.any,
            includeLinkLocal: false
        );

        for (var interface in interfaces) {
            for (var address in interface.addresses) {
                if (address.type == InternetAddressType.IPv4 && !address.isLoopback) {
                    _localIp = address.address;
                }
            }
        }
    }

    Future<void> _initilizeSocket() async {
        _socket = await Socket.connect(_serverIp, _port);
    }

    void close() {
        _socket.destroy();
    }

    Future<void> _saveResource(SocketHttpResponse response) async {
        String? mimeType = response.headers['Content-Type'];
        String? content = response.body ?? '';

        if (mimeType == null || mimeType.trim().isEmpty || content.trim().isEmpty) {
            stdout.writeln('An error ocurred while attempting to save the resource. Plesar check the HTTP response.');
        }

        final String id = DateTime.now().millisecondsSinceEpoch.toString();
        File newFile = File('.n/downloads/$id.${mimeType!.split('/')[1]}');
        
        try {
            await newFile.create();
            await newFile.writeAsString(content);
            stdout.write('Resource saved at ${newFile.absolute}\n');
        } catch (e) {
            stderr.writeln('An error ocurred while attempting to save the resource. Plesar check the HTTP response:\n$e');
        }
    } 
}