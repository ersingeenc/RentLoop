import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../models/product_detail.dart';
import '../models/product_page.dart';
import '../models/reservation.dart';
import '../services/product_api_service.dart';

class ProductRepository {
  const ProductRepository(this._api);

  final ProductApiService _api;

  Future<ProductPage> getProducts({
    int? categoryId,
    String? query,
    int page = 0,
    int size = 20,
  }) {
    return _api.getProducts(
      categoryId: categoryId,
      query: query,
      page: page,
      size: size,
    );
  }

  Future<ProductPage> getOwnerProducts({int page = 0, int size = 20}) =>
      _api.getOwnerProducts(page: page, size: size);

  Future<ProductDetail> getProduct(int productId) {
    return _api.getProduct(productId);
  }

  Future<ProductPage> getFavorites({int page = 0, int size = 20}) {
    return _api.getFavorites(page: page, size: size);
  }

  Future<void> addFavorite(int productId) {
    return _api.addFavorite(productId);
  }

  Future<void> removeFavorite(int productId) {
    return _api.removeFavorite(productId);
  }

  Future<Reservation> createReservation({
    required int productId,
    required DateTime startDate,
    required DateTime endDate,
  }) => _api.createReservation(
    productId: productId,
    startDate: startDate,
    endDate: endDate,
  );

  Future<List<Reservation>> getMyReservations() => _api.getMyReservations();

  Future<List<Reservation>> getOwnerReservations() =>
      _api.getOwnerReservations();

  Future<void> changeReservation(int id, String action, String? reason) =>
      _api.changeReservation(id, action, reason);

  Future<ReservationDetail> reservation(int id) => _api.reservation(id);
  Future<List<ClosedPeriod>> availability(int product) =>
      _api.availability(product);
  Future<List<ClosedPeriod>> blocks(int product) => _api.blocks(product);

  Future<void> block(int product, DateTime start, DateTime end, String note) =>
      _api.block(product, start, end, note);

  Future<void> unblock(int product, int id) => _api.unblock(product, id);

  Future<ProductDetail> createProduct({
    required int categoryId,
    required String title,
    required String description,
    required double dailyPrice,
    required String city,
    required String district,
    required String addressLine,
    int? addressId,
    required XFile image,
  }) {
    return _api.createProduct(
      categoryId: categoryId,
      title: title,
      description: description,
      dailyPrice: dailyPrice,
      city: city,
      district: district,
      addressLine: addressLine,
      addressId: addressId,
      image: image,
    );
  }

  Future<Uint8List> getProductImage(String imageUrl) {
    return _api.getProductImage(imageUrl);
  }
}
