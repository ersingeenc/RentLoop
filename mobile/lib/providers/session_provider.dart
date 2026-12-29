import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/auth_session.dart';
import '../models/auth_user.dart';

final sessionProvider = NotifierProvider<SessionController, AuthUser?>(
  SessionController.new,
);

class SessionController extends Notifier<AuthUser?> {
  AuthSession? _tokens;
  int _generation = 0;

  @override
  AuthUser? build() => null;

  int get generation => _generation;
  AuthSession? get tokens => _tokens;

  void start(AuthSession session) {
    _generation++;
    _tokens = session;
    state = session.user;
  }

  void renew(AuthSession session) {
    if (session.user.id != state?.id) return;
    _tokens = session;
    state = session.user;
  }

  void updateProfile(AuthUser user) {
    if (user.id == state?.id) state = user;
  }

  void clear() {
    _generation++;
    _tokens = null;
    state = null;
  }
}
