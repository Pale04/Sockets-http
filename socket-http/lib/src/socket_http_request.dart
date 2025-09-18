import 'socket_http_method.dart';

class SocketHttpRequest {
    final SocketHttpMethod method;
    final String target;
    final String protocol = 'HTTP/1.1';
    
    final Map<String, String> headers;

    final String body;

    SocketHttpRequest._({
        required this.method,
        required this.target,
        required this.headers,
        required this.body
    });

    factory SocketHttpRequest.fromString(String request) {
        if (request.trim().isEmpty) {
            throw FormatException('Empty string');
        }
        
        int startLineLimit = request.indexOf('\n');
        List<String> startLine = request.substring(0, startLineLimit).split(' ');

        int headersLimit = request.indexOf('\n\n');
        List<String> headersLines = request.substring(startLineLimit + 1, headersLimit).split('\n');
        Map<String, String> headers = {};
        for(String header in headersLines) {
            List<String> words = header.split(RegExp(': *'));
            headers[words[0]] = words[1];
        }

        String body = request.substring(headersLimit + 2, request.length);

        return SocketHttpRequestBuilder()
            .setMethod(startLine[0] == 'GET' ? SocketHttpMethod.get : SocketHttpMethod.post)
            .setTarget(startLine[1])
            .setHeaders(headers)
            .setBody(body)
            .build();
    }

    @override
    String toString() {
        String requestMethod = method.name.toUpperCase();
        String requestHeaders = '';
        for (MapEntry header in headers.entries) {
            requestHeaders = '$requestHeaders${header.key}: ${header.value}\n';
        }
        return '$requestMethod $target $protocol\n$requestHeaders\n$body';
    }
}

class SocketHttpRequestBuilder {
    SocketHttpMethod? _method;
    String? _target;
    Map<String, String>? _headers;
    String? _body;

    SocketHttpRequestBuilder setMethod(SocketHttpMethod method) {
        _method = method;
        return this;
    }

    SocketHttpRequestBuilder setTarget(String target) {
        _target = target;
        return this;
    }

    SocketHttpRequestBuilder setHeaders(Map<String, String> headers) {
        _headers = headers;
        return this;
    }

    SocketHttpRequestBuilder setBody(String body) {
        _body = body;
        return this;
    }

    SocketHttpRequest build() {
        if (_method != null) {
            return SocketHttpRequest._(
                method: _method!, 
                target: _target ?? '/',
                headers: _headers ?? {},
                body: _body ?? ''
            );
        } else {
            throw StateError('The request must has http method');
        }
    }
}
