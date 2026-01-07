import 'dart:async';
import 'push_action.dart';

class PushBus {
  PushBus._();
  static final PushBus I = PushBus._();

  final _c = StreamController<PushAction>.broadcast();
  Stream<PushAction> get stream => _c.stream;

  void emit(PushAction a) => _c.add(a);
  void dispose() => _c.close();
}
