import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../models/product_category.dart';
import '../models/product_detail.dart';
import '../models/product_page.dart';
import '../models/reservation.dart';
import '../repositories/category_repository.dart';
import '../repositories/product_repository.dart';
import '../services/category_api_service.dart';
import '../services/product_api_service.dart';

final categoryApiServiceProvider = Provider<CategoryApiService>((ref) {
  return CategoryApiService(ref.watch(dioProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(categoryApiServiceProvider));
});

final categoriesProvider = FutureProvider<List<ProductCategory>>((ref) {
  return ref.watch(categoryRepositoryProvider).getActiveCategories();
});

final productApiServiceProvider = Provider<ProductApiService>((ref) {
  return ProductApiService(ref.watch(dioProvider));
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(productApiServiceProvider));
});

final productsByCategoryProvider = FutureProvider.autoDispose
    .family<ProductPage, int?>((ref, categoryId) {
      return ref
          .watch(productRepositoryProvider)
          .getProducts(categoryId: categoryId);
    });

final productDetailProvider = FutureProvider.autoDispose
    .family<ProductDetail, int>((ref, productId) {
      return ref.watch(productRepositoryProvider).getProduct(productId);
    });

final favoritesProvider = FutureProvider.autoDispose<ProductPage>((ref) {
  return ref.watch(productRepositoryProvider).getFavorites();
});

final myReservationsProvider = FutureProvider.autoDispose<List<Reservation>>((
  ref,
) {
  return ref.watch(productRepositoryProvider).getMyReservations();
});

final incomingReservationsProvider =
    FutureProvider.autoDispose<List<Reservation>>((ref) {
      return ref.watch(productRepositoryProvider).getOwnerReservations();
    });

final myProductsProvider = FutureProvider.autoDispose.family<ProductPage, int>((
  ref,
  page,
) {
  return ref.watch(productRepositoryProvider).getOwnerProducts(page: page);
});

final productImageBytesProvider = FutureProvider.autoDispose
    .family<Uint8List, String>((ref, imageUrl) {
      return ref.watch(productRepositoryProvider).getProductImage(imageUrl);
    });

final reservationProvider = FutureProvider.autoDispose
    .family<ReservationDetail, int>(
      (ref, id) => ref.watch(productRepositoryProvider).reservation(id),
    );

final availabilityProvider = FutureProvider.autoDispose
    .family<List<ClosedPeriod>, int>(
      (ref, id) => ref.watch(productRepositoryProvider).availability(id),
    );

final blocksProvider = FutureProvider.autoDispose
    .family<List<ClosedPeriod>, int>(
      (ref, id) => ref.watch(productRepositoryProvider).blocks(id),
    );

final searchProvider = FutureProvider.autoDispose
    .family<ProductPage, (String, int)>(
      (ref, query) => ref
          .watch(productRepositoryProvider)
          .getProducts(query: query.$1, page: query.$2),
    );
