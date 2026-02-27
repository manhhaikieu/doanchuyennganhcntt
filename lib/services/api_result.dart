class ApiResult<T> {
  final T? data;
  final String? error;
  bool get isOk => error == null;

  const ApiResult._({this.data, this.error});

  factory ApiResult.ok(T data) => ApiResult._(data: data);
  factory ApiResult.err(String message) => ApiResult._(error: message);
}

class Page<T> {
  final List<T> items;
  final String? nextCursor;
  const Page({required this.items, this.nextCursor});
}
