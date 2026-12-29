import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../models/member_page.dart';
import '../models/product_category.dart';
import '../repositories/admin_repository.dart';
import '../services/admin_api_service.dart';

final adminProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(AdminApiService(ref.watch(dioProvider))),
);

final adminCategoriesProvider =
    FutureProvider.autoDispose<List<ProductCategory>>(
      (ref) => ref.watch(adminProvider).categories(),
    );

typedef MemberQuery = ({String q, int page});
final membersProvider = FutureProvider.autoDispose
    .family<MemberPage, MemberQuery>(
      (ref, query) => ref.watch(adminProvider).users(query.q, query.page),
    );
