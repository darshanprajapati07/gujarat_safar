/// One page of a list. [cursor] is opaque to the app: pass it back as `after`
/// to get the next page. (Named to avoid Flutter's own `Page`.)
class PagedResult<T> {
  const PagedResult({
    required this.items,
    this.cursor,
    this.hasMore = false,
  });

  final List<T> items;
  final Object? cursor;
  final bool hasMore;
}