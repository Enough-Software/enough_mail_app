import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'service.dart';

/// Provides the app-wide [NotificationService].
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService.instance,
);
