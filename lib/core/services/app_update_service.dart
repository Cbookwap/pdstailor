import 'dart:io';
import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppUpdateService {
  // Replace with your GitHub repository details
  static const String githubOwner = 'Cbookwap';
  static const String githubRepo = 'pdstailor';
  static const String githubApiUrl =
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  // For PRIVATE repositories only - leave empty for public repos
  // Get token from: GitHub → Settings → Developer settings → Personal access tokens
  // Token needs 'repo' scope for private repositories
  static const String githubToken =
      ''; // Add your token here if repo is private

  final Dio _dio = Dio();

  /// Check if a new version is available
  Future<UpdateInfo?> checkForUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // Fetch latest release from GitHub
      final headers = <String, String>{};
      if (githubToken.isNotEmpty) {
        headers['Authorization'] = 'token $githubToken';
        headers['Accept'] = 'application/vnd.github.v3+json';
      }

      final response = await _dio.get(
        githubApiUrl,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final latestVersion = (data['tag_name'] as String).replaceAll('v', '');
        final releaseNotes =
            data['body'] as String? ?? 'Bug fixes and improvements';
        final publishedAt = DateTime.parse(data['published_at']);

        // Find the APK asset
        String? downloadUrl;
        final assets = data['assets'] as List;
        for (var asset in assets) {
          final name = asset['name'] as String;
          if (name.endsWith('.apk')) {
            downloadUrl = asset['browser_download_url'];
            break;
          }
        }

        if (downloadUrl == null) {
          return null; // No APK found
        }

        // Compare versions
        if (_isNewerVersion(currentVersion, latestVersion)) {
          return UpdateInfo(
            currentVersion: currentVersion,
            latestVersion: latestVersion,
            downloadUrl: downloadUrl,
            releaseNotes: releaseNotes,
            publishedAt: publishedAt,
            fileSize: _getFileSizeFromAssets(assets),
          );
        }
      }

      return null; // No update available
    } catch (e) {
      print('Error checking for updates: $e');
      return null;
    }
  }

  /// Compare version strings (e.g., "1.0.0" vs "1.1.0")
  bool _isNewerVersion(String current, String latest) {
    final currentParts = current.split('.').map(int.parse).toList();
    final latestParts = latest.split('.').map(int.parse).toList();

    for (int i = 0; i < 3; i++) {
      if (latestParts[i] > currentParts[i]) return true;
      if (latestParts[i] < currentParts[i]) return false;
    }
    return false;
  }

  String _getFileSizeFromAssets(List assets) {
    for (var asset in assets) {
      if ((asset['name'] as String).endsWith('.apk')) {
        final bytes = asset['size'] as int;
        return _formatBytes(bytes);
      }
    }
    return 'Unknown';
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Download and install update
  Future<bool> downloadAndInstall(
    String downloadUrl,
    Function(double progress) onProgress,
  ) async {
    try {
      // Request storage permission
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          // Try with manage external storage for Android 11+
          if (await Permission.manageExternalStorage.request().isGranted) {
            // Continue
          } else {
            return false;
          }
        }
      }

      // Get download directory
      final dir = await getExternalStorageDirectory();
      final filePath = '${dir!.path}/tailor_assistant_update.apk';

      // Delete old APK if exists
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }

      // Download the APK
      await _dio.download(
        downloadUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            onProgress(received / total);
          }
        },
      );

      // Install the APK
      if (Platform.isAndroid) {
        final result = await OpenFile.open(filePath);
        return result.type == ResultType.done;
      }

      return false;
    } catch (e) {
      print('Error downloading update: $e');
      return false;
    }
  }

  /// Save last update check time
  Future<void> saveLastUpdateCheck() async {
    final box = await Hive.openBox('app_settings');
    await box.put('lastUpdateCheck', DateTime.now().toIso8601String());
  }

  /// Get last update check time
  Future<DateTime?> getLastUpdateCheck() async {
    final box = await Hive.openBox('app_settings');
    final lastCheck = box.get('lastUpdateCheck');
    if (lastCheck != null) {
      return DateTime.parse(lastCheck);
    }
    return null;
  }

  /// Check if should check for updates (once per day)
  Future<bool> shouldCheckForUpdates() async {
    final lastCheck = await getLastUpdateCheck();
    if (lastCheck == null) return true;

    final now = DateTime.now();
    final difference = now.difference(lastCheck);
    return difference.inHours >= 24; // Check once per day
  }

  /// Skip this version
  Future<void> skipVersion(String version) async {
    final box = await Hive.openBox('app_settings');
    await box.put('skippedVersion', version);
  }

  /// Check if version was skipped
  Future<bool> isVersionSkipped(String version) async {
    final box = await Hive.openBox('app_settings');
    final skipped = box.get('skippedVersion');
    return skipped == version;
  }
}

class UpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final String downloadUrl;
  final String releaseNotes;
  final DateTime publishedAt;
  final String fileSize;

  UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.downloadUrl,
    required this.releaseNotes,
    required this.publishedAt,
    required this.fileSize,
  });

  Map<String, dynamic> toJson() => {
    'currentVersion': currentVersion,
    'latestVersion': latestVersion,
    'downloadUrl': downloadUrl,
    'releaseNotes': releaseNotes,
    'publishedAt': publishedAt.toIso8601String(),
    'fileSize': fileSize,
  };

  factory UpdateInfo.fromJson(Map<String, dynamic> json) => UpdateInfo(
    currentVersion: json['currentVersion'],
    latestVersion: json['latestVersion'],
    downloadUrl: json['downloadUrl'],
    releaseNotes: json['releaseNotes'],
    publishedAt: DateTime.parse(json['publishedAt']),
    fileSize: json['fileSize'],
  );
}
