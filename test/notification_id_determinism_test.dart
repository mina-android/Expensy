import 'package:expensy/services/notification_service.dart';
import 'package:expensy/services/lended_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Notification deterministic IDs & partitions', () {
    test('NotificationService produces identical IDs across repeated calls', () {
      final svc = NotificationService();
      const id = '1730000123456_abc';
      expect(svc.debugNotifId(id), equals(svc.debugNotifId(id)));
      expect(svc.debugAdvanceId(id), equals(svc.debugAdvanceId(id)));
      expect(svc.debugNotifId(id), isNot(equals(svc.debugAdvanceId(id))));
    });

    test('NotificationService IDs stay within disjoint 100k..899k ranges', () {
      final svc = NotificationService();
      for (int i = 0; i < 50; i++) {
        final id = 'rec_uuid_$i';
        final mainId = svc.debugNotifId(id);
        final advId = svc.debugAdvanceId(id);
        expect(mainId, inInclusiveRange(100000, 499999));
        expect(advId, inInclusiveRange(500000, 899999));
      }
    });

    test('LendedNotificationService IDs are deterministic and in 3.5M..3.89M range', () {
      final svc = LendedNotificationService();
      const id = 'lended_entry_xyz';
      expect(svc.debugNotifId(id), equals(svc.debugNotifId(id)));
      expect(svc.debugNotifId(id), inInclusiveRange(3500000, 3899999));
    });
  });
}
