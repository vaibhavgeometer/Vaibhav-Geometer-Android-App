import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_models.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_providers.dart';
import 'package:vaibhav_geometer_app/src/model/settings/app_settings.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_models.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_providers.dart';
import 'package:vaibhav_geometer_app/src/styles/app_theme.dart';

enum SyncStatus { idle, syncing, synced, readonly, error }

class CloudSyncState {
  const CloudSyncState({
    this.syncCode,
    this.apiUrl = AppConstants.defaultSyncApiUrl,
    this.lastSyncTime,
    this.autoSyncEnabled = true,
    this.status = SyncStatus.idle,
    this.statusMessage = '',
    this.isProtectedRemote = false,
    this.isReadOnly = false,
    this.writeTokens = const {},
    this.revisions = const {},
  });

  final String? syncCode;
  final String apiUrl;
  final String? lastSyncTime;
  final bool autoSyncEnabled;
  final SyncStatus status;
  final String statusMessage;
  final bool isProtectedRemote;
  final bool isReadOnly;
  final Map<String, String> writeTokens;
  final Map<String, int> revisions;

  bool get isConnected => syncCode != null && syncCode!.isNotEmpty;

  String? get currentWriteToken => syncCode == null ? null : writeTokens[cleanCodeKey(syncCode!)];

  String get shareablePass {
    if (!isConnected) return '';
    final token = currentWriteToken;
    if (token != null && token.isNotEmpty) return '$syncCode.$token';
    return syncCode!;
  }

  String get shareableUrl {
    if (!isConnected) return '';
    return '${AppConstants.websiteBaseUrl}/?sync=${Uri.encodeComponent(shareablePass)}';
  }

  static String cleanCodeKey(String code) =>
      code.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  CloudSyncState copyWith({
    String? syncCode,
    bool clearSyncCode = false,
    String? apiUrl,
    String? lastSyncTime,
    bool? autoSyncEnabled,
    SyncStatus? status,
    String? statusMessage,
    bool? isProtectedRemote,
    bool? isReadOnly,
    Map<String, String>? writeTokens,
    Map<String, int>? revisions,
  }) {
    return CloudSyncState(
      syncCode: clearSyncCode ? null : (syncCode ?? this.syncCode),
      apiUrl: apiUrl ?? this.apiUrl,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
      status: status ?? this.status,
      statusMessage: statusMessage ?? this.statusMessage,
      isProtectedRemote: isProtectedRemote ?? this.isProtectedRemote,
      isReadOnly: isReadOnly ?? this.isReadOnly,
      writeTokens: writeTokens ?? this.writeTokens,
      revisions: revisions ?? this.revisions,
    );
  }
}

/// Unified Cloud Sync v3.0 — byte-compatible with vaibhavgeometer.github.io/js/unified_sync.js
/// and https://jam-cloud-sync.vaibhav27182.workers.dev/api/sync.
class CloudSyncNotifier extends Notifier<CloudSyncState> {
  static const _syncChars = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
  static const _tokenChars = '23456789ABCDEFGHJKMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz';

  final Random _rng = Random.secure();

  @override
  CloudSyncState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final tokens = <String, String>{};
    final rawTokens = prefs.getString(AppConstants.prefSyncWriteTokens);
    if (rawTokens != null && rawTokens.isNotEmpty) {
      try {
        (jsonDecode(rawTokens) as Map).forEach((k, v) {
          tokens[k.toString()] = v.toString();
        });
      } catch (_) {}
    }

    final revisions = <String, int>{};
    final rawRevs = prefs.getString(AppConstants.prefSyncRevisions);
    if (rawRevs != null && rawRevs.isNotEmpty) {
      try {
        (jsonDecode(rawRevs) as Map).forEach((k, v) {
          if (v is num) revisions[k.toString()] = v.toInt();
        });
      } catch (_) {}
    }

    final rawCode = prefs.getString(AppConstants.prefSyncCode);
    final validCode = (rawCode != null && rawCode.isNotEmpty && _isValidSyncCode(rawCode))
        ? rawCode
        : null;
    if (rawCode != null && rawCode.isNotEmpty && validCode == null) {
      prefs.remove(AppConstants.prefSyncCode);
    }
    final apiUrl = prefs.getString(AppConstants.prefSyncApiUrl);
    return CloudSyncState(
      syncCode: validCode,
      apiUrl: (apiUrl != null && apiUrl.isNotEmpty) ? apiUrl : AppConstants.defaultSyncApiUrl,
      lastSyncTime: prefs.getString(AppConstants.prefSyncLastTime),
      autoSyncEnabled: prefs.getBool(AppConstants.prefSyncAutoEnabled) ?? true,
      writeTokens: tokens,
      revisions: revisions,
    );
  }

  static bool _isValidSyncCode(String code) {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.contains(':') || trimmed.contains('/') || trimmed.contains('?')) return false;
    if (!RegExp(r'^[A-Za-z0-9-]+$').hasMatch(trimmed)) return false;
    final cleaned = CloudSyncState.cleanCodeKey(trimmed);
    return cleaned.length >= 4 && cleaned.length <= 24;
  }

  String _randomFrom(String alphabet, int len) {
    final buf = StringBuffer();
    for (var i = 0; i < len; i++) {
      buf.write(alphabet[_rng.nextInt(alphabet.length)]);
    }
    return buf.toString();
  }

  String generatePassCode() => 'VP-${_randomFrom(_syncChars, 4)}-${_randomFrom(_syncChars, 4)}';
  String _generateWriteToken() => _randomFrom(_tokenChars, 24);

  String _normalizeCode(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    // Handle URLs like ?sync=VP-XXXX-XXXX.token or #sync=VP-XXXX-XXXX.token
    final uriMatch = RegExp(r'[?&#]sync=([^&#]+)').firstMatch(trimmed);
    final candidate = uriMatch != null ? Uri.decodeComponent(uriMatch.group(1)!) : trimmed;
    // Reject raw URLs without a ?sync= parameter instead of turning them into "HTTPS://..."
    if (uriMatch == null &&
        (candidate.contains('://') || candidate.contains('/') || candidate.contains('?'))) {
      return '';
    }
    final codePart = candidate.split('.').first.trim().toUpperCase();
    final cleaned = codePart.replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (cleaned.length == 10 && cleaned.startsWith('VP')) {
      return 'VP-${cleaned.substring(2, 6)}-${cleaned.substring(6, 10)}';
    }
    if (cleaned.length == 8 && !codePart.contains('-')) {
      return 'VP-${cleaned.substring(0, 4)}-${cleaned.substring(4, 8)}';
    }
    return _isValidSyncCode(codePart) ? codePart : '';
  }

  String? _extractToken(String input) {
    final trimmed = input.trim();
    final uriMatch = RegExp(r'[?&#]sync=([^&#]+)').firstMatch(trimmed);
    final candidate = uriMatch != null ? Uri.decodeComponent(uriMatch.group(1)!) : trimmed;
    final dotIdx = candidate.indexOf('.');
    if (dotIdx == -1) return null;
    final token = candidate.substring(dotIdx + 1).trim();
    if (token.length >= 16 && token.length <= 128) return token;
    return null;
  }

  Future<void> _persistMeta() async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (state.syncCode == null || state.syncCode!.isEmpty) {
      await prefs.remove(AppConstants.prefSyncCode);
    } else {
      await prefs.setString(AppConstants.prefSyncCode, state.syncCode!);
    }
    await prefs.setString(AppConstants.prefSyncApiUrl, state.apiUrl);
    if (state.lastSyncTime != null) {
      await prefs.setString(AppConstants.prefSyncLastTime, state.lastSyncTime!);
    }
    await prefs.setBool(AppConstants.prefSyncAutoEnabled, state.autoSyncEnabled);
    await prefs.setString(AppConstants.prefSyncWriteTokens, jsonEncode(state.writeTokens));
    await prefs.setString(AppConstants.prefSyncRevisions, jsonEncode(state.revisions));
  }

  Future<void> createNewSyncPass() async {
    final code = generatePassCode();
    final token = _generateWriteToken();
    final key = CloudSyncState.cleanCodeKey(code);
    final tokens = Map<String, String>.from(state.writeTokens)..[key] = token;
    state = state.copyWith(
      syncCode: code,
      writeTokens: tokens,
      isProtectedRemote: false,
      isReadOnly: false,
      statusMessage: 'Created new pass $code',
    );
    await _persistMeta();
    await syncNow(pushFirst: true);
  }

  Future<void> linkExistingPass(String rawInput) async {
    final code = _normalizeCode(rawInput);
    final key = CloudSyncState.cleanCodeKey(code);
    if (key.length < 4) {
      state = state.copyWith(
        status: SyncStatus.error,
        statusMessage: 'Enter a valid sync code (e.g. VP-XXXX-XXXX).',
      );
      return;
    }
    final token = _extractToken(rawInput);
    final tokens = Map<String, String>.from(state.writeTokens);
    if (token != null) tokens[key] = token;
    state = state.copyWith(syncCode: code, writeTokens: tokens, statusMessage: 'Linking $code...');
    await _persistMeta();
    await syncNow();
  }

  Future<void> disconnect() async {
    state = state.copyWith(
      clearSyncCode: true,
      status: SyncStatus.idle,
      statusMessage: 'Disconnected from Cloud Sync (local progress kept).',
      isReadOnly: false,
      isProtectedRemote: false,
    );
    await _persistMeta();
  }

  Future<void> setApiUrl(String url) async {
    final cleaned = url.trim().isEmpty ? AppConstants.defaultSyncApiUrl : url.trim();
    state = state.copyWith(apiUrl: cleaned);
    await _persistMeta();
  }

  Future<void> setAutoSyncEnabled(bool enabled) async {
    state = state.copyWith(autoSyncEnabled: enabled);
    await _persistMeta();
  }

  Map<String, dynamic> _buildLocalPayload() {
    final jam = ref.read(jamTrackerProvider);
    final unpg = ref.read(unpgTrackerProvider);
    final settings = ref.read(appSettingsProvider);
    final themeStr = settings.themeMode == AppThemeMode.light ? 'light' : 'dark';

    return {
      'app': 'VAIBHAV_PORTAL_UNIFIED_SYNC',
      'version': '3.0',
      'syncCode': state.syncCode,
      'updatedAt': DateTime.now().toIso8601String(),
      'jam': {
        'tracker': {
          'questions': jam.questions.map((k, v) => MapEntry(k, v.toJson())),
          'oosMarkedUnnecessary': jam.oosMarkedUnnecessary,
          'lastUpdated': jam.lastUpdated,
        },
        'scores': jam.scores,
      },
      'unpg': {
        'tracker': {
          'solved': unpg.solved.map((k, v) => MapEntry(k, v.toJson())),
          'difficulty': unpg.difficulty,
          'lastUpdated': unpg.lastUpdated,
        },
        'scores': unpg.scores,
      },
      'preferences': {'theme': themeStr},
    };
  }

  Future<void> syncNow({bool pushFirst = false, int retryCount = 0}) async {
    if (!state.isConnected) return;
    final rawCode = CloudSyncState.cleanCodeKey(state.syncCode!);
    final base = state.apiUrl.replaceAll(RegExp(r'/+$'), '');
    final endpoint = Uri.parse('$base/${Uri.encodeComponent(rawCode)}');

    state = state.copyWith(status: SyncStatus.syncing, statusMessage: 'Syncing with cloud...');

    try {
      Map<String, dynamic> mergedPayload = _buildLocalPayload();
      int? remoteRevision = state.revisions[rawCode];
      bool isProtected = state.isProtectedRemote;

      final existingToken = state.writeTokens[rawCode];
      final getHeaders = <String, String>{'Accept': 'application/json'};
      if (existingToken != null && existingToken.isNotEmpty) {
        getHeaders['Authorization'] = 'Bearer $existingToken';
      }

      if (!pushFirst) {
        final getResp = await http
            .get(endpoint, headers: getHeaders)
            .timeout(const Duration(seconds: 10));

        if (getResp.statusCode == 429) {
          state = state.copyWith(
            status: SyncStatus.error,
            statusMessage: 'Rate limited by cloud API. Please wait a minute.',
          );
          return;
        }

        if (getResp.statusCode == 200) {
          final revHeader = int.tryParse(getResp.headers['x-sync-revision'] ?? '');
          isProtected = getResp.headers['x-sync-protected'] == 'true';
          final decoded = jsonDecode(getResp.body) as Map<String, dynamic>;
          remoteRevision =
              revHeader ?? (decoded['revision'] is num ? (decoded['revision'] as num).toInt() : 1);

          final normalized = _normalizeCloudPayload(decoded);
          if (normalized != null) {
            mergedPayload = _mergePayloads(mergedPayload, normalized);
            await _applyPayloadLocally(mergedPayload);
          }

          if (isProtected && (existingToken == null || existingToken.isEmpty)) {
            final revs = Map<String, int>.from(state.revisions)..[rawCode] = remoteRevision;
            state = state.copyWith(
              status: SyncStatus.readonly,
              isProtectedRemote: true,
              isReadOnly: true,
              revisions: revs,
              lastSyncTime: DateTime.now().toIso8601String(),
              statusMessage: 'Pulled latest progress (read-only: write token missing).',
            );
            await _persistMeta();
            return;
          }
        } else if (getResp.statusCode == 404) {
          isProtected = false;
          remoteRevision = null;
        } else {
          throw Exception('GET failed with HTTP ${getResp.statusCode}');
        }
      }

      // Claim a write token automatically for new / unprotected records
      final tokens = Map<String, String>.from(state.writeTokens);
      var token = tokens[rawCode];
      if (token == null || token.isEmpty) {
        if (!isProtected) {
          token = _generateWriteToken();
          tokens[rawCode] = token;
        } else {
          state = state.copyWith(
            status: SyncStatus.readonly,
            isProtectedRemote: true,
            isReadOnly: true,
            statusMessage: 'Write token required to push to this protected pass.',
          );
          return;
        }
      }

      final postHeaders = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      if (remoteRevision != null && remoteRevision > 0) {
        postHeaders['If-Match'] = '"$remoteRevision"';
        mergedPayload['expectedRevision'] = remoteRevision;
      }

      final postResp = await http
          .post(endpoint, headers: postHeaders, body: jsonEncode(mergedPayload))
          .timeout(const Duration(seconds: 10));

      if (postResp.statusCode == 409 && retryCount < 1) {
        // Optimistic concurrency conflict -> pull, merge, and retry once
        await syncNow(pushFirst: false, retryCount: retryCount + 1);
        return;
      }

      if (postResp.statusCode == 403) {
        state = state.copyWith(
          status: SyncStatus.readonly,
          isProtectedRemote: true,
          isReadOnly: true,
          statusMessage: 'Read-only: invalid or missing write token for this pass.',
        );
        return;
      }

      if (postResp.statusCode == 429) {
        state = state.copyWith(
          status: SyncStatus.error,
          statusMessage: 'Rate limited. Saved locally; try again in a minute.',
        );
        return;
      }

      if (postResp.statusCode < 200 || postResp.statusCode >= 300) {
        throw Exception('POST failed with HTTP ${postResp.statusCode}');
      }

      final bodyJson = jsonDecode(postResp.body) as Map<String, dynamic>;
      final nextRev = (bodyJson['revision'] is num)
          ? (bodyJson['revision'] as num).toInt()
          : (remoteRevision ?? 0) + 1;

      final revs = Map<String, int>.from(state.revisions)..[rawCode] = nextRev;
      state = state.copyWith(
        status: SyncStatus.synced,
        isProtectedRemote: bodyJson['protected'] == true,
        isReadOnly: false,
        writeTokens: tokens,
        revisions: revs,
        lastSyncTime: DateTime.now().toIso8601String(),
        statusMessage: 'Synced rev #$nextRev successfully.',
      );
      await _persistMeta();
    } catch (e) {
      state = state.copyWith(
        status: SyncStatus.error,
        statusMessage: 'Sync error: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    }
  }

  Map<String, dynamic>? _normalizeCloudPayload(Map<String, dynamic> raw) {
    Map<String, dynamic> src = raw;
    if (raw['data'] is Map) {
      final d = (raw['data'] as Map).map((k, v) => MapEntry(k.toString(), v));
      if (d['portal'] == 'UNPG_SEM_5' || d['tracker'] != null || d['jam'] != null) {
        src = d;
      }
    }
    if (src['app'] == 'VAIBHAV_PORTAL_UNIFIED_SYNC' || src['jam'] != null || src['unpg'] != null) {
      return src;
    }
    if (src['questions'] is Map) {
      return {
        'jam': {
          'tracker': {
            'questions': src['questions'],
            'oosMarkedUnnecessary': src['oosMarkedUnnecessary'] == true,
            'lastUpdated': src['lastUpdated'],
          },
          'scores': <String, dynamic>{},
        },
        'unpg': {
          'tracker': {'solved': <String, dynamic>{}, 'difficulty': <String, dynamic>{}},
          'scores': <String, dynamic>{},
        },
      };
    }
    if (src['portal'] == 'UNPG_SEM_5' || src['tracker'] is Map) {
      return {
        'jam': {
          'tracker': {'questions': <String, dynamic>{}, 'oosMarkedUnnecessary': false},
          'scores': <String, dynamic>{},
        },
        'unpg': {
          'tracker':
              src['tracker'] ?? {'solved': <String, dynamic>{}, 'difficulty': <String, dynamic>{}},
          'scores': src['scores'] ?? <String, dynamic>{},
        },
      };
    }
    return null;
  }

  Map<String, dynamic> _mergePayloads(Map<String, dynamic> local, Map<String, dynamic> cloud) {
    // Merge JAM questions
    final lJam = (local['jam'] as Map)['tracker'] as Map;
    final cJam = ((cloud['jam'] as Map?)?['tracker'] as Map?) ?? {};
    final lQ = Map<String, dynamic>.from((lJam['questions'] as Map?) ?? {});
    final cQ = (cJam['questions'] as Map?) ?? {};
    cQ.forEach((k, v) {
      if (v is! Map) return;
      final qId = k.toString();
      final cMap = v.map((a, b) => MapEntry(a.toString(), b));
      final existing = lQ[qId];
      if (existing is! Map) {
        lQ[qId] = cMap;
      } else {
        final lMap = existing.map((a, b) => MapEntry(a.toString(), b));
        final solved = lMap['solved'] == true || cMap['solved'] == true;
        final solvedAt = lMap['solved'] == true
            ? (lMap['solvedAt'] ?? cMap['solvedAt'])
            : cMap['solvedAt'];
        lQ[qId] = {
          'solved': solved,
          'solvedAt': ?solvedAt,
          if ((lMap['difficulty'] ?? cMap['difficulty']) != null)
            'difficulty': lMap['difficulty'] ?? cMap['difficulty'],
          if (lMap['unnecessary'] == true || cMap['unnecessary'] == true) 'unnecessary': true,
        };
      }
    });

    final jamScores = <String, dynamic>{
      ...((cloud['jam'] as Map?)?['scores'] as Map? ?? {}).map((k, v) => MapEntry(k.toString(), v)),
      ...((local['jam'] as Map)['scores'] as Map? ?? {}).map((k, v) => MapEntry(k.toString(), v)),
    };

    // Merge UNPG tracker
    final lUnpg = (local['unpg'] as Map)['tracker'] as Map;
    final cUnpg = ((cloud['unpg'] as Map?)?['tracker'] as Map?) ?? {};
    final unpgSolved = <String, dynamic>{
      ...((cUnpg['solved'] as Map?) ?? {}).map((k, v) => MapEntry(k.toString(), v)),
      ...((lUnpg['solved'] as Map?) ?? {}).map((k, v) => MapEntry(k.toString(), v)),
    };
    final unpgDiff = <String, dynamic>{
      ...((cUnpg['difficulty'] as Map?) ?? {}).map((k, v) => MapEntry(k.toString(), v)),
      ...((lUnpg['difficulty'] as Map?) ?? {}).map((k, v) => MapEntry(k.toString(), v)),
    };
    final unpgScores = <String, dynamic>{
      ...((cloud['unpg'] as Map?)?['scores'] as Map? ?? {}).map(
        (k, v) => MapEntry(k.toString(), v),
      ),
      ...((local['unpg'] as Map)['scores'] as Map? ?? {}).map((k, v) => MapEntry(k.toString(), v)),
    };

    return {
      'app': 'VAIBHAV_PORTAL_UNIFIED_SYNC',
      'version': '3.0',
      'syncCode': state.syncCode,
      'updatedAt': DateTime.now().toIso8601String(),
      'jam': {
        'tracker': {
          'questions': lQ,
          'oosMarkedUnnecessary':
              lJam['oosMarkedUnnecessary'] == true || cJam['oosMarkedUnnecessary'] == true,
          'lastUpdated': DateTime.now().toIso8601String(),
        },
        'scores': jamScores,
      },
      'unpg': {
        'tracker': {
          'solved': unpgSolved,
          'difficulty': unpgDiff,
          'lastUpdated': DateTime.now().toIso8601String(),
        },
        'scores': unpgScores,
      },
      'preferences': local['preferences'],
    };
  }

  Future<void> _applyPayloadLocally(Map<String, dynamic> payload) async {
    final jamMap = payload['jam'] as Map?;
    if (jamMap != null) {
      final jt = jamMap['tracker'] as Map?;
      final qMap = <String, JamQuestionTrackEntry>{};
      if (jt?['questions'] is Map) {
        (jt!['questions'] as Map).forEach((k, v) {
          if (v is Map) {
            qMap[k.toString()] = JamQuestionTrackEntry.fromJson(
              v.map((a, b) => MapEntry(a.toString(), b)),
            );
          }
        });
      }
      final scores = <String, String>{};
      if (jamMap['scores'] is Map) {
        (jamMap['scores'] as Map).forEach((k, v) {
          scores[k.toString()] = v.toString();
        });
      }
      await ref
          .read(jamTrackerProvider.notifier)
          .applyCloudState(
            questions: qMap,
            scores: scores,
            oosMarkedUnnecessary: jt?['oosMarkedUnnecessary'] == true,
            lastUpdated: jt?['lastUpdated']?.toString(),
          );
    }

    final unpgMap = payload['unpg'] as Map?;
    if (unpgMap != null) {
      final ut = unpgMap['tracker'] as Map?;
      final solved = <String, UnpgSolvedEntry>{};
      if (ut?['solved'] is Map) {
        (ut!['solved'] as Map).forEach((k, v) {
          final e = UnpgSolvedEntry.fromDynamic(v);
          if (e.solved) solved[k.toString()] = e;
        });
      }
      final diff = <String, String>{};
      if (ut?['difficulty'] is Map) {
        (ut!['difficulty'] as Map).forEach((k, v) {
          if (v != null && v.toString().isNotEmpty) diff[k.toString()] = v.toString();
        });
      }
      final scores = <String, Map<String, dynamic>>{};
      if (unpgMap['scores'] is Map) {
        (unpgMap['scores'] as Map).forEach((k, v) {
          if (v is Map) {
            scores[k.toString()] = v.map((a, b) => MapEntry(a.toString(), b));
          }
        });
      }
      await ref
          .read(unpgTrackerProvider.notifier)
          .applyCloudState(
            solved: solved,
            difficulty: diff,
            scores: scores,
            lastUpdated: ut?['lastUpdated']?.toString(),
          );
    }
  }
}

final cloudSyncProvider = NotifierProvider<CloudSyncNotifier, CloudSyncState>(
  CloudSyncNotifier.new,
);
