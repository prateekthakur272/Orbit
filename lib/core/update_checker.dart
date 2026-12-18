import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:orbit_flutter/core/app_config.dart';
import 'package:orbit_flutter/core/prefs.dart';

/// Result of a single update check.
class UpdateResult {
  const UpdateResult({required this.version, required this.isDismissed, this.error});

  /// The newer version (e.g. `"1.0.1"`), or null when already up to date.
  final String? version;

  /// True when [version] was previously dismissed with "Later".
  final bool isDismissed;

  /// Why the check could not be completed (offline, rate limited…); null when it ran.
  final String? error;

  bool get failed => error != null;
  bool get hasUpdate => version != null;
  bool get shouldShowDialog => hasUpdate && !isDismissed;
}

/// Checks GitHub Releases for a newer version of the app. Orbit's only network request, and only
/// when the user leaves "Check for updates automatically" on or asks for one.
class UpdateChecker {
  UpdateChecker(this.prefs);
  final PrefsModel prefs;

  Map<String, String> get _headers => {'User-Agent': '${AppConfig.NAME}/${AppMetadata.version}'};

  /// Checks the `releases/latest` web page first (it redirects to the newest tag and isn't subject to the REST API's
  /// 60 requests/hour limit); the REST API is the fallback.
  Future<UpdateResult> check(String currentVersion, {String latestUrl = AppConfig.RELEASES_URL, String apiUrl = AppConfig.RELEASES_API_URL}) async {
    String? tag;
    var noReleases = false;
    final problems = <String>[];
    try {
      final r = await _latestFromRedirect(latestUrl);
      tag = r.tag;
      noReleases = r.none;
      if (tag == null && !noReleases) problems.add(r.problem!);
    } catch (e) {
      problems.add(_describe(e));
    }
    if (tag == null && !noReleases) {
      try {
        tag = await _latestFromApi(apiUrl);
        problems.clear();
      } catch (e) {
        problems.add(_describe(e));
      }
    }
    if (tag == null) {
      return UpdateResult(version: null, isDismissed: false, error: noReleases || problems.isEmpty ? null : problems.last);
    }
    final remote = tag.replaceFirst(RegExp(r'^v'), '');
    if (!isNewer(remote, currentVersion)) return const UpdateResult(version: null, isDismissed: false);
    return UpdateResult(version: remote, isDismissed: prefs.dismissedUpdate == remote);
  }

  Future<({String? tag, bool none, String? problem})> _latestFromRedirect(String url) async {
    final client = http.Client();
    try {
      final req = http.Request('GET', Uri.parse(url))
        ..followRedirects = false
        ..headers.addAll(_headers);
      final res = await client.send(req).timeout(const Duration(seconds: 10));
      await res.stream.drain<void>();
      if (res.statusCode < 300 || res.statusCode >= 400) return (tag: null, none: false, problem: 'GitHub answered ${res.statusCode}');
      final location = res.headers['location'];
      if (location == null) return (tag: null, none: false, problem: 'GitHub sent no release link');
      final path = Uri.parse(location).pathSegments;
      final at = path.lastIndexOf('tag');
      if (at >= 0 && at + 1 < path.length) return (tag: Uri.decodeComponent(path[at + 1]), none: false, problem: null);
      // Redirected to the releases list: the project has no published release yet.
      return (tag: null, none: true, problem: null);
    } finally {
      client.close();
    }
  }

  Future<String?> _latestFromApi(String url) async {
    final res = await http.get(Uri.parse(url), headers: {'Accept': 'application/vnd.github+json', ..._headers}).timeout(const Duration(seconds: 10));
    if (res.statusCode == 403 || res.statusCode == 429) throw StateError('GitHub is limiting requests from this network, try again later');
    if (res.statusCode != 200) throw StateError('GitHub answered ${res.statusCode}');
    final tag = (jsonDecode(res.body) as Map<String, dynamic>)['tag_name'];
    if (tag is! String) throw StateError('GitHub sent no release');
    return tag;
  }

  String _describe(Object e) => switch (e) {
        StateError() => e.message,
        TimeoutException() => 'GitHub did not answer in time',
        SocketException() || http.ClientException() => 'no connection to GitHub',
        _ => 'unexpected answer from GitHub',
      };

  void dismissVersion(String version) => prefs.dismissedUpdate = version;
  void clearDismissed() => prefs.dismissedUpdate = null;

  /// True when [remote] is semantically newer than [local].
  static bool isNewer(String remote, String local) {
    int part(String v, int i) => int.tryParse(v.split('.').elementAtOrNull(i) ?? '0') ?? 0;
    for (var i = 0; i < 3; i++) {
      final r = part(remote, i), l = part(local, i);
      if (r > l) return true;
      if (r < l) return false;
    }
    return false;
  }
}
