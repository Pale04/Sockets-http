import 'dart:io';
import 'dart:convert';
import 'package:socket_client/session.dart';
import 'package:socket_http/socket_http.dart';

Future<SocketHttpRequest> makeRequest() async {
    stdout.write('\nDo you want to consult(1) or publish(2) a file? ');
    SocketHttpMethod method = stdin.readLineSync() == '2' ? SocketHttpMethod.post : SocketHttpMethod.get;
    stdout.write('Where do you want to ${method == SocketHttpMethod.get ? 'consult' : 'publish'}(URI)? ');
    final target = stdin.readLineSync() ?? '/';

    Map<String, String> headers = {};
    headers['Host'] = Session().ip;
    
    String body = '';
    if (method == SocketHttpMethod.get) {
        stdout.write('What type of resource do you expect(html/css/js)? ');
        String type = stdin.readLineSync() ?? 'html';
        headers['Accept'] = 'text/$type';
    } else {
        stdout.write('Specify the file path (.html, .css, .js files only): ');
        final path = stdin.readLineSync();
        
        if (path != null) {
            final file = File(path);
            if(file.existsSync() && (path.endsWith('.html') || path.endsWith('.css') || path.endsWith('.js'))) {
                body = await file.readAsString();
                headers['Content-Type'] = 'text/${path.substring(path.lastIndexOf('.') + 1)}';
                headers['Content-Length'] = '${utf8.encode(body).length}';
            } else {
                stdout.writeln('\nAn error asociated with the path ocurred');
                throw StdinException('An error ocurred with the file in $path');
            }
        }
    }
    headers['Date'] = makeDateFormatForHttpMessage(DateTime.now().toUtc());

    return SocketHttpRequestBuilder()
        .setMethod(method)
        .setTarget(target)
        .setHeaders(headers)
        .setBody(body)
        .build();
}