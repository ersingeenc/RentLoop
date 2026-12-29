import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../models/product_detail.dart';
import '../models/product_page.dart';
import '../models/reservation.dart';

class ProductApiService {
  const ProductApiService(this._dio);

  final Dio _dio;

  Future<ProductPage> getProducts({
    int? categoryId,
    String? query,
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/products',
      queryParameters: {
        if (categoryId != null) 'categoryId': categoryId,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        'page': page,
        'size': size,
      },
    );

    final body = response.data;
    if (body == null) {
      throw const FormatException('Ürün listesi sunucudan alınamadı.');
    }

    return ProductPage.fromJson(body);
  }

  Future<ProductPage> getOwnerProducts({int page = 0, int size = 20}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/owner/products',
      queryParameters: {'page': page, 'size': size},
    );
    final body = response.data;
    if (body == null)
      throw const FormatException('İlanların sunucudan alınamadı.');
    return ProductPage.fromJson(body);
  }

  Future<ProductDetail> getProduct(int productId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/products/$productId',
    );

    final body = response.data;
    if (body == null) {
      throw const FormatException('Ürün bilgisi sunucudan alınamadı.');
    }

    return ProductDetail.fromJson(body);
  }

  Future<ProductPage> getFavorites({int page = 0, int size = 20}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/me/favorites',
      queryParameters: {'page': page, 'size': size},
    );
    final body = response.data;
    if (body == null) {
      throw const FormatException('Favoriler sunucudan alınamadı.');
    }
    return ProductPage.fromJson(body);
  }

  Future<void> addFavorite(int productId) async {
    await _dio.put<void>('/api/v1/me/favorites/$productId');
  }

  Future<void> removeFavorite(int productId) async {
    await _dio.delete<void>('/api/v1/me/favorites/$productId');
  }

  Future<Reservation> createReservation({
    required int productId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/reservations',
      data: {
        'productId': productId,
        'startDate': dateKey(startDate),
        'endDate': dateKey(endDate),
      },
    );
    final body = response.data;
    if (body == null)
      throw const FormatException('Kiralama talebi oluşturulamadı.');
    return Reservation.fromJson(body);
  }

  Future<List<Reservation>> getMyReservations() async {
    final response = await _dio.get<List<dynamic>>('/api/v1/me/reservations');
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Reservation.fromJson)
        .toList(growable: false);
  }

  Future<List<Reservation>> getOwnerReservations() async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/owner/reservations',
    );
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Reservation.fromJson)
        .toList(growable: false);
  }

  Future<void> changeReservation(int id, String action, String? reason) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/v1/reservations/$id/$action',
      data: reason == null ? null : {'reason': reason},
    );
  }

  Future<ReservationDetail> reservation(int id) async {
    final result = await _dio.get<Map<String, dynamic>>(
      '/api/v1/reservations/$id',
    );
    return ReservationDetail.fromJson(result.data!);
  }

  Future<List<ClosedPeriod>> availability(int product) async {
    final start = istanbulToday();
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/products/$product/availability',
      queryParameters: {
        'startDate': dateKey(start),
        'endDate': dateKey(shiftDate(start, 396)),
      },
    );
    return (response.data!['blockedRanges'] as List)
        .cast<Map<String, dynamic>>()
        .map(ClosedPeriod.fromJson)
        .toList();
  }

  Future<List<ClosedPeriod>> blocks(int product) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/owner/products/$product/blocks',
    );
    return response.data!
        .cast<Map<String, dynamic>>()
        .map(ClosedPeriod.fromJson)
        .toList();
  }

  Future<void> block(
    int product,
    DateTime start,
    DateTime end,
    String note,
  ) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/v1/owner/products/$product/blocks',
      data: {
        'startDate': dateKey(start),
        'endDate': dateKey(end),
        'reason': note.trim(),
      },
    );
  }

  Future<void> unblock(int product, int id) async {
    await _dio.delete<void>('/api/v1/owner/products/$product/blocks/$id');
  }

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
  }) async {
    final formData = FormData.fromMap({
      'categoryId': categoryId.toString(),
      'title': title.trim(),
      'description': description.trim(),
      'dailyPrice': dailyPrice.toStringAsFixed(2),
      'city': city.trim(),
      'district': district.trim(),
      'addressLine': addressLine.trim(),
      if (addressId != null) 'addressId': addressId.toString(),
      'image': await MultipartFile.fromFile(image.path, filename: image.name),
    });

    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/owner/products',
      data: formData,
    );

    final body = response.data;
    if (body == null) {
      throw const FormatException('İlan sunucuda oluşturulamadı.');
    }

    return ProductDetail.fromJson(body);
  }

  Future<Uint8List> getProductImage(String imageUrl) async {
    final response = await _dio.get<List<int>>(
      imageUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('Ürün fotoğrafı sunucudan alınamadı.');
    }
    return Uint8List.fromList(bytes);
  }
}
