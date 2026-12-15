/// Returns `data` from a `success/message/data` response.
///
/// Throws a [FormatException] if the body has any other shape.
Object? unwrapData(Object? body) {
  if (body is Map<String, dynamic> &&
      body['success'] == true &&
      body.containsKey('data')) {
    return body['data'];
  }
  throw const FormatException('Unexpected API response');
}
