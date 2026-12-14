import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../utils/platform_info.dart';

/// Checks whether a newer LA8DKA build is out. CI numbers every build: the
/// app gets build number 1000 + the workflow run, and the release title ends
/// in "build <run>" (.github/workflows/hes-build.yml). So the installed and
/// the published build can be compared without anything else.
class UpdateRelease {
  final String tag;
  final Uri page;

  const UpdateRelease(this.tag, this.page);
}

const String _repo = 'hanseinar/meshcore-open';

/// The release this build comes from, or null where there is none (iOS,
/// Linux, macOS, web).
UpdateRelease? releaseForPlatform() {
  if (PlatformInfo.isAndroid) {
    return UpdateRelease(
      'la8dka-latest',
      Uri.https('github.com', '/$_repo/releases/tag/la8dka-latest'),
    );
  }
  if (PlatformInfo.isWindows) {
    return UpdateRelease(
      'la8dka-windows-latest',
      Uri.https('github.com', '/$_repo/releases/tag/la8dka-windows-latest'),
    );
  }
  return null;
}

/// The CI run in the app's build number, or null for a local build.
int? runFromBuildNumber(String buildNumber) {
  final n = int.tryParse(buildNumber.trim());
  if (n == null || n <= 1000) return null;
  return n - 1000;
}

/// The CI run in a release title such as "MeshCore Open LA8DKA, build 212".
int? runFromReleaseTitle(String title) {
  final match = RegExp(r'build\s+(\d+)\s*$').firstMatch(title.trim());
  return match == null ? null : int.tryParse(match.group(1)!);
}

enum UpdateState { upToDate, newer, localBuild }

class UpdateCheckResult {
  final UpdateState state;
  final int? installedRun;
  final int latestRun;
  final DateTime? publishedAt;
  final Uri page;

  const UpdateCheckResult({
    required this.state,
    required this.installedRun,
    required this.latestRun,
    required this.publishedAt,
    required this.page,
  });
}

UpdateCheckResult compareBuilds({
  required int? installedRun,
  required int latestRun,
  required DateTime? publishedAt,
  required Uri page,
}) {
  final UpdateState state;
  if (installedRun == null) {
    state = UpdateState.localBuild;
  } else if (latestRun > installedRun) {
    state = UpdateState.newer;
  } else {
    state = UpdateState.upToDate;
  }
  return UpdateCheckResult(
    state: state,
    installedRun: installedRun,
    latestRun: latestRun,
    publishedAt: publishedAt,
    page: page,
  );
}

class UpdateCheckException implements Exception {
  final String message;
  const UpdateCheckException(this.message);

  @override
  String toString() => message;
}

/// Reads the release from the GitHub API and compares it with this build.
Future<UpdateCheckResult> checkForUpdate(
  UpdateRelease release, {
  http.Client? client,
  Future<String> Function()? buildNumber,
}) async {
  final installed = runFromBuildNumber(
    buildNumber != null
        ? await buildNumber()
        : (await PackageInfo.fromPlatform()).buildNumber,
  );
  final owned = client == null;
  final http.Client c = client ?? http.Client();
  try {
    final response = await c
        .get(
          Uri.https(
            'api.github.com',
            '/repos/$_repo/releases/tags/${release.tag}',
          ),
          headers: const {'Accept': 'application/vnd.github+json'},
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw UpdateCheckException('HTTP ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final latest = runFromReleaseTitle((json['name'] as String?) ?? '');
    if (latest == null) {
      throw const UpdateCheckException('No build number in the release');
    }
    final published = DateTime.tryParse(
      (json['published_at'] as String?) ?? '',
    );
    return compareBuilds(
      installedRun: installed,
      latestRun: latest,
      publishedAt: published?.toLocal(),
      page: release.page,
    );
  } finally {
    if (owned) c.close();
  }
}
