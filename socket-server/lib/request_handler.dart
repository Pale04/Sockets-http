import 'dart:convert';
import 'package:socket_http/socket_http.dart';
import 'dart:typed_data';
import 'dart:io';

class RequestHandler {
    static void handleRequest(Socket client) async {
        print('Connection from ${client.remoteAddress.address}:${client.remotePort}');

        client.listen(
            (Uint8List data) async {
                final message = String.fromCharCodes(data);
                SocketHttpRequest request = SocketHttpRequest.fromString(message);
                stdout.writeln('------------------------------------------------');
                stdout.writeln('New request:\n\n$request');
                stdout.writeln('------------------------------------------------');
                SocketHttpResponse response;
                if (request.method == SocketHttpMethod.get) {
                    response = await _obtainResource(request);
                } else {
                    response = await _saveResource(request);
                }

                response.headers['Date'] = makeDateFormatForHttpMessage(DateTime.now().toUtc());
                client.write(response.toString());
            },
            onError: (error) {
                print(error);
                client.close();
            }
        );
    }

    static Future<SocketHttpResponse> _obtainResource(SocketHttpRequest request) async {
        String? acceptedType = request.headers['Accept'];

        if(acceptedType == null) {
            return SocketHttpResponseBuilder()
                .setStatusCode(SocketHttpStatusCode.badRequest)
                .setBody('{msg: the "Accept" header must be part of the request}')
                .build();
        }

        String mimeType = acceptedType.split('/')[1];
        File file = File('./root${request.target}.$mimeType');

        if (await file.exists() == false) {
            return SocketHttpResponseBuilder()
                .setStatusCode(SocketHttpStatusCode.notFound)
                .build();
        }

        Map<String, String> headers = {};
        String body = await file.readAsString();
        headers['Content-Type'] = acceptedType;
        headers['Content-Length'] = '${utf8.encode(body).length}';

        return SocketHttpResponseBuilder()
            .setStatusCode(SocketHttpStatusCode.ok)
            .setHeaders(headers)
            .setBody(body)
            .build();
    }

    static Future<SocketHttpResponse> _saveResource(SocketHttpRequest request) async {
        String? mimeType = request.headers['Content-Type'];
        String content = request.body;

        if (mimeType == null || mimeType.trim().isEmpty || content.trim().isEmpty) {
            return SocketHttpResponseBuilder()
                .setStatusCode(SocketHttpStatusCode.badRequest)
                .build();
        }

        final String id = DateTime.now().millisecondsSinceEpoch.toString();
        File newFile = File('./root/$id.${mimeType.split('/')[1]}');
        
        try {
            await newFile.create();
            await newFile.writeAsString(content);
        } catch (e) {
            stderr.writeln('An error ocurred while attempting to create a file:\n$e');
            return SocketHttpResponseBuilder()
                .setStatusCode(SocketHttpStatusCode.internalServerError)
                .build();
        }

        Map<String, String> headers = {
            'Location': '/$id'
        };

        return SocketHttpResponseBuilder()
            .setStatusCode(SocketHttpStatusCode.created)
            .setHeaders(headers)
            .build();
    }
}