import 'package:socket_http/src/socket_http_status_code.dart';

class SocketHttpResponse {
    final String protocol = 'HTTP/1.1';
    final SocketHttpStatusCode statusCode;
        
    final Map<String, String> headers;

    final String? body;

    SocketHttpResponse._({
        required this.statusCode,
        required this.headers,
        required this.body
    });

    factory SocketHttpResponse.fromString(String response) {
        if (response.trim().isEmpty) {
            throw FormatException('Empty string');
        }
        
        int statusLineLimit = response.indexOf('\n');
        List<String> statusLine = response.substring(0, statusLineLimit).split(' ');
        SocketHttpStatusCode statusCode = SocketHttpStatusCode.values.firstWhere((s) => s.code == int.parse(statusLine[1]));

        int headersLimit = response.indexOf('\n\n');
        List<String> headersLines = response.substring(statusLineLimit + 1, headersLimit).split('\n');
        Map<String, String> headers = {};
        for(String header in headersLines) {
            List<String> words = header.split(RegExp(': *'));
            headers[words[0]] = words[1];
        }

        String body = response.substring(headersLimit + 2, response.length);

        return SocketHttpResponseBuilder()
            .setStatusCode(statusCode)
            .setHeaders(headers)
            .setBody(body)
            .build();
    }

    @override
    String toString() {
        String requestHeaders = '';
        for (MapEntry header in headers.entries) {
            requestHeaders = '$requestHeaders${header.key}: ${header.value}\n';
        }
        return '$protocol ${statusCode.code} ${statusCode.message}\n$requestHeaders\n$body';
    }
}

class SocketHttpResponseBuilder {
    SocketHttpStatusCode? _statusCode;
    Map<String, String>? _headers;
    String? _body;

    SocketHttpResponseBuilder setStatusCode(SocketHttpStatusCode status) {
        _statusCode = status;
        return this;
    }

    SocketHttpResponseBuilder setHeaders(Map<String, String> headers) {
        _headers = headers;
        return this;
    }

    SocketHttpResponseBuilder setBody(String body) {
        _body = body;
        return this;
    }

    SocketHttpResponse build() {
        if (_statusCode != null) {
            return SocketHttpResponse._(
                statusCode: _statusCode!, 
                headers: _headers ?? {},
                body: _body ?? ''
            );
        } else {
            throw StateError('The request must has status code');
        }
    }
}
