import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/app_update_service.dart';

final updateServiceProvider = Provider<AppUpdateService>((ref) {
  return AppUpdateService();
});

final updateCheckProvider = FutureProvider<UpdateInfo?>((ref) async {
  final service = ref.read(updateServiceProvider);

  // Check if we should check for updates
  final shouldCheck = await service.shouldCheckForUpdates();
  if (!shouldCheck) {
    return null;
  }

  // Check for updates
  final updateInfo = await service.checkForUpdate();

  // Save last check time
  await service.saveLastUpdateCheck();

  // Check if version was skipped
  if (updateInfo != null) {
    final isSkipped = await service.isVersionSkipped(updateInfo.latestVersion);
    if (isSkipped) {
      return null;
    }
  }

  return updateInfo;
});

// Manual update check (for settings screen)
final manualUpdateCheckProvider = FutureProvider.autoDispose<UpdateInfo?>((
  ref,
) async {
  final service = ref.read(updateServiceProvider);
  return await service.checkForUpdate();
});
