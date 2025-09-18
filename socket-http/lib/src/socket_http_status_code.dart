enum SocketHttpStatusCode {
    ok(code: 200, message: 'OK'),
    created(code: 201, message: 'Created'),
    badRequest(code: 400, message: 'Bad request'),
    notFound(code: 404, message: 'Not found'),
    internalServerError(code: 500, message: 'Internal server error');

    const SocketHttpStatusCode({required this.code, required this.message});

    final int code;
    final String message;
}