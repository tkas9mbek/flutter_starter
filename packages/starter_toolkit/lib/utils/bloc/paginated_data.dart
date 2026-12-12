import 'package:equatable/equatable.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';

/// Immutable page of items with pagination metadata and helpers to append and merge pages.
class PaginatedData<T> extends Equatable {
  const PaginatedData({
    required this.page,
    required this.pagesCount,
    required this.items,
    required this.itemsCount,
    required this.perPage,
  });

  factory PaginatedData.fromApi(PaginatedListItems<T> data, {int page = 1}) =>
      PaginatedData(
        page: page,
        pagesCount: data.countPages,
        items: data.elements,
        itemsCount: data.countItems,
        perPage: data.pageLimit,
      );

  final int page;
  final int pagesCount;
  final int itemsCount;
  final int perPage;
  final List<T> items;

  bool get isEmpty => items.isEmpty;

  bool get reachedEnd => page == pagesCount;

  bool get canLoadMore => page < pagesCount;

  int get length => items.length;

  int get nextPage => page + 1;

  @override
  List<Object> get props => [page, pagesCount, items, itemsCount, perPage];

  PaginatedData<T> copyWith({
    int? page,
    int? pagesCount,
    List<T>? items,
    int? itemsCount,
    int? perPage,
  }) => PaginatedData(
    page: page ?? this.page,
    pagesCount: pagesCount ?? this.pagesCount,
    items: items ?? this.items,
    itemsCount: itemsCount ?? this.itemsCount,
    perPage: perPage ?? this.perPage,
  );

  PaginatedData<T> merge(PaginatedData<T> data) => copyWith(
    page: nextPage,
    perPage: data.perPage,
    pagesCount: data.pagesCount,
    itemsCount: data.itemsCount,
    items: [...items, ...data.items],
  );

  PaginatedData<T> add(T item) =>
      copyWith(items: [...items, item], itemsCount: itemsCount + 1);

  PaginatedData<T> addToStart(T item) =>
      copyWith(items: [item, ...items], itemsCount: itemsCount + 1);

  /// Drops every item equal to [item] and lowers [itemsCount] by the number removed.
  PaginatedData<T> remove(T item) => removeWhere((element) => element == item);

  /// Drops the items matching [test] and lowers [itemsCount] by the number removed.
  PaginatedData<T> removeWhere(bool Function(T item) test) {
    final kept = items.where((item) => !test(item)).toList();
    final removedCount = items.length - kept.length;
    if (removedCount == 0) {
      return this;
    }

    return copyWith(items: kept, itemsCount: itemsCount - removedCount);
  }

  /// Replaces each item matching [test] with [transform] applied to it; [itemsCount] stays.
  PaginatedData<T> update(
    bool Function(T item) test,
    T Function(T item) transform,
  ) => copyWith(
    items: items.map((item) => test(item) ? transform(item) : item).toList(),
  );

  /// Converts every item with [convert], keeping the page metadata.
  PaginatedData<R> map<R>(R Function(T item) convert) => PaginatedData(
    page: page,
    pagesCount: pagesCount,
    items: items.map(convert).toList(),
    itemsCount: itemsCount,
    perPage: perPage,
  );
}
