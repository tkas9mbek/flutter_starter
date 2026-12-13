// Good: one of the public declarations matches; an acronym splits like `HTTPApiClient` → `http_api_client`.
class HttpApiClientOptions {}

class HTTPApiClient {}

class _Private {}

extension HttpApiClientX on HTTPApiClient {
  _Private get private => _Private();
}
