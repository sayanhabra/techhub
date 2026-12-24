import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/qr_barcode/data/datasources/qr_barcode_history_datasource.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_barcode_history_item.dart';

enum QrHistoryOriginFilter { all, generated, scanned }

enum QrHistorySymbologyFilter { all, qr, barcode }

enum QrHistorySortOrder { newestFirst, oldestFirst }

@immutable
class QrBarcodeHistoryState {
  const QrBarcodeHistoryState({
    this.items = const [],
    this.isLoading = false,
    this.errorMessage,
    this.searchQuery = '',
    this.originFilter = QrHistoryOriginFilter.all,
    this.symbologyFilter = QrHistorySymbologyFilter.all,
    this.favoritesOnly = false,
    this.sortOrder = QrHistorySortOrder.newestFirst,
  });

  final List<QrBarcodeHistoryItem> items;
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery;
  final QrHistoryOriginFilter originFilter;
  final QrHistorySymbologyFilter symbologyFilter;
  final bool favoritesOnly;
  final QrHistorySortOrder sortOrder;

  List<QrBarcodeHistoryItem> get filteredItems {
    final q = searchQuery.trim().toLowerCase();
    final filtered = items.where((item) {
      if (favoritesOnly && !item.isFavorite) return false;
      if (originFilter == QrHistoryOriginFilter.generated &&
          item.itemKind != QrBarcodeHistoryKind.generated) {
        return false;
      }
      if (originFilter == QrHistoryOriginFilter.scanned &&
          item.itemKind != QrBarcodeHistoryKind.scanned) {
        return false;
      }
      if (symbologyFilter == QrHistorySymbologyFilter.qr && item.isBarcode) {
        return false;
      }
      if (symbologyFilter == QrHistorySymbologyFilter.barcode &&
          !item.isBarcode) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack =
            '${item.displayTitle} ${item.content} ${item.displayFormat} ${item.contentType.label}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final cmp = a.createdAt.compareTo(b.createdAt);
      return sortOrder == QrHistorySortOrder.newestFirst ? -cmp : cmp;
    });
    return filtered;
  }

  QrBarcodeHistoryState copyWith({
    List<QrBarcodeHistoryItem>? items,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? searchQuery,
    QrHistoryOriginFilter? originFilter,
    QrHistorySymbologyFilter? symbologyFilter,
    bool? favoritesOnly,
    QrHistorySortOrder? sortOrder,
  }) {
    return QrBarcodeHistoryState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
      originFilter: originFilter ?? this.originFilter,
      symbologyFilter: symbologyFilter ?? this.symbologyFilter,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

final qrBarcodeHistoryDatasourceProvider = Provider<QrBarcodeHistoryDatasource>(
  (ref) {
    return SharedPrefsQrBarcodeHistoryDatasource(
      ref.watch(sharedPreferencesProvider),
    );
  },
);

/// Controller managing unified generated + scanned QR/Barcode history,
/// favorites, search, filtering, and sorting.
class QrBarcodeHistoryController extends Notifier<QrBarcodeHistoryState> {
  @override
  QrBarcodeHistoryState build() {
    Future.microtask(load);
    return const QrBarcodeHistoryState(isLoading: true);
  }

  Future<void> load() async {
    try {
      final items = await ref
          .read(qrBarcodeHistoryDatasourceProvider)
          .readAll();
      if (!ref.mounted) return;
      state = state.copyWith(items: items, isLoading: false, clearError: true);
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load history: $error',
      );
    }
  }

  /// Adds an item. When [userConsented] is `false`, sensitive items (Wi-Fi / UPI)
  /// are intentionally skipped and never persisted automatically.
  Future<bool> addItem(
    QrBarcodeHistoryItem item, {
    bool userConsented = false,
  }) async {
    if (item.isSensitive && !userConsented) {
      return false;
    }
    try {
      final ds = ref.read(qrBarcodeHistoryDatasourceProvider);
      await ds.save(item);
      final updated = await ds.readAll();
      if (!ref.mounted) return true;
      state = state.copyWith(items: updated, clearError: true);
      return true;
    } catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(errorMessage: 'Unable to save item: $error');
      return false;
    }
  }

  Future<void> toggleFavorite(String id) async {
    try {
      final ds = ref.read(qrBarcodeHistoryDatasourceProvider);
      await ds.toggleFavorite(id);
      final updated = await ds.readAll();
      if (!ref.mounted) return;
      state = state.copyWith(items: updated, clearError: true);
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(errorMessage: 'Unable to update favorite: $error');
    }
  }

  Future<void> deleteById(String id) async {
    try {
      final ds = ref.read(qrBarcodeHistoryDatasourceProvider);
      await ds.deleteById(id);
      final updated = await ds.readAll();
      if (!ref.mounted) return;
      state = state.copyWith(items: updated, clearError: true);
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(errorMessage: 'Unable to delete item: $error');
    }
  }

  Future<void> clearAll() async {
    try {
      final ds = ref.read(qrBarcodeHistoryDatasourceProvider);
      await ds.clearAll();
      if (!ref.mounted) return;
      state = state.copyWith(items: const [], clearError: true);
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(errorMessage: 'Unable to clear history: $error');
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setOriginFilter(QrHistoryOriginFilter filter) {
    state = state.copyWith(originFilter: filter);
  }

  void setSymbologyFilter(QrHistorySymbologyFilter filter) {
    state = state.copyWith(symbologyFilter: filter);
  }

  void toggleFavoritesOnly() {
    state = state.copyWith(favoritesOnly: !state.favoritesOnly);
  }

  void toggleSortOrder() {
    state = state.copyWith(
      sortOrder: state.sortOrder == QrHistorySortOrder.newestFirst
          ? QrHistorySortOrder.oldestFirst
          : QrHistorySortOrder.newestFirst,
    );
  }
}

final qrBarcodeHistoryControllerProvider =
    NotifierProvider<QrBarcodeHistoryController, QrBarcodeHistoryState>(
      QrBarcodeHistoryController.new,
    );
