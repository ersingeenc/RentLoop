import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../models/address.dart';
import '../models/auth_user.dart';
import '../models/notice.dart';
import '../repositories/account_repository.dart';
import '../services/account_api_service.dart';

final accountProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(AccountApiService(ref.watch(dioProvider))),
);

final profileProvider = FutureProvider.autoDispose<AuthUser>(
  (ref) => ref.watch(accountProvider).profile(),
);

final addressesProvider = FutureProvider.autoDispose<List<Address>>(
  (ref) => ref.watch(accountProvider).addresses(),
);

typedef NoticeQuery = ({int page, bool unread});
final noticesProvider = FutureProvider.autoDispose
    .family<NoticePage, NoticeQuery>(
      (ref, query) =>
          ref.watch(accountProvider).notices(query.page, query.unread),
    );
