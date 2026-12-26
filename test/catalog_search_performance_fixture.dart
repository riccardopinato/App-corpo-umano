// Test-only consumer of Golden PERFORMANCE_REGRESSION_FIXTURES v1.
// Reference: App-Factory-Core@be73f82f3006687340b6078e18035722b0e968c4
// reference_engines/lib/src/performance_fixtures.dart (FNV-1a, ceil percentile).
// Host observations only, no timing threshold or device certification.
import 'dart:convert';
import 'dart:io';

import 'package:edu_01/content_expansion.dart';
import 'package:flutter_test/flutter_test.dart';

const _referenceSha = 'be73f82f3006687340b6078e18035722b0e968c4';
const _fixturePath = 'test/catalog_search_performance_fixture.dart';
const _sourcePath = 'lib/content_expansion.dart';
const _smokePath = 'test/content_smoke_test.dart';
const _seed = 42;
const _largeCount = 5000;
const _warmups = 1;
const _samples = 5;

int _digest(List<String> values) {
  var hash = 0x811c9dc5;
  for (final item in values) {
    for (final unit in item.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    hash ^= 0xff;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}

int _percentile(List<int> samples, double rank) {
  final sorted = [...samples]..sort();
  return sorted[((sorted.length - 1) * rank).ceil()];
}

// Mirrors the existing catalog page's filter and invokes the real production
// matches implementation. It measures data filtering, not rendering or typing.
List<String> _filter(
  List<ExpandedContentEntry> entries,
  String query, [
  ExpandedContentType? type,
]) =>
    entries
        .where((entry) => (type == null || entry.type == type) && entry.matches(query))
        .map((entry) => entry.id)
        .toList();

List<ExpandedContentEntry> _generate() {
  final longField = List.filled(1024, 'x').join();
  return List.generate(_largeCount, (i) {
    final category = (i + _seed) % 4;
    return ExpandedContentEntry(
      id: 'synthetic-$i',
      name: category.isEven ? 'Needle entry $i' : 'Other entry $i',
      region: 'Synthetic region',
      description: i % 13 == 0 ? longField : 'Synthetic description',
      function: 'Synthetic function',
      type: category < 2 ? ExpandedContentType.muscle : ExpandedContentType.joint,
    );
  }, growable: false);
}

Map<String, Object> _measure({
  required String operation,
  required List<String> expected,
  required List<String> Function() perform,
}) {
  void verify(List<String> output) {
    if (output.length != expected.length ||
        List.generate(expected.length, (i) => i).any(
          (i) => output[i] != expected[i],
        ) ||
        _digest(output) != _digest(expected)) {
      throw StateError('INCONSISTENT_OUTPUT: $operation');
    }
  }

  for (var i = 0; i < _warmups; i++) {
    verify(perform());
  }
  final timings = <int>[];
  for (var i = 0; i < _samples; i++) {
    final watch = Stopwatch()..start();
    final output = perform();
    watch.stop();
    verify(output);
    timings.add(watch.elapsedMicroseconds);
  }
  return {
    'operation': operation,
    'warmupIterations': _warmups,
    'sampleMicros': timings,
    'p50Micros': _percentile(timings, 0.50),
    'p95Micros': _percentile(timings, 0.95),
    'outputCount': expected.length,
    'integrityDigest': _digest(expected),
  };
}

Future<String?> _git(List<String> args) async {
  try {
    final result = await Process.run('git', args);
    if (result.exitCode != 0) return null;
    final value = (result.stdout as String).trim();
    return value.isEmpty ? null : value;
  } on ProcessException {
    return null;
  }
}

/// Explicit registration because today's existing Android CI executes only
/// content_smoke_test.dart; no second workflow or changed CI is needed.
void registerCatalogSearchPerformanceFixtureTests() {
  test('catalog fixture refuses to measure incorrect result identities', () {
    expect(
      () => _measure(
        operation: 'incorrect',
        expected: const ['expected'],
        perform: () => const ['wrong'],
      ),
      throwsA(isA<StateError>().having(
        (error) => error.message, 'message', 'INCONSISTENT_OUTPUT: incorrect',
      )),
    );
  });

  test('expanded catalog search deterministic actual and large source fixture', () async {
    // Independently enumerate the expected source identities from the pinned
    // 98-entry catalog (no medical/content assertions or new editorial data).
    final sourceIds = <String>[
      for (var i = 1; i <= 48; i++) 'm${i.toString().padLeft(2, '0')}',
      for (var i = 1; i <= 7; i++) 'j${i.toString().padLeft(2, '0')}',
      for (var i = 1; i <= 8; i++) 'l${i.toString().padLeft(2, '0')}',
      for (var i = 1; i <= 7; i++) 'ly${i.toString().padLeft(2, '0')}',
      for (var i = 1; i <= 8; i++) 'r${i.toString().padLeft(2, '0')}',
      for (var quadrant = 5; quadrant <= 8; quadrant++)
        for (var tooth = 1; tooth <= 5; tooth++) 'd$quadrant$tooth',
    ];
    expect(sourceIds, hasLength(98));
    expect(expandedContent.map((entry) => entry.id), orderedEquals(sourceIds));
    expect(_filter(expandedContent, '   '), orderedEquals(sourceIds));
    expect(_filter(const [], 'needle'), isEmpty);
    expect(_filter(expandedContent, ' MASS ETERE '), isEmpty);
    expect(_filter(expandedContent, ' MASSETERE ', ExpandedContentType.joint), isEmpty);

    final actual = _measure(
      operation: 'hot_bundled_catalog_query_no_result_cache_claim',
      expected: const ['m01'],
      perform: () => _filter(expandedContent, ' MASSETERE '),
    );

    // Modulo-4 distribution is deliberately not random. With seed 42, matches
    // are i = 2, 6, 10... for the muscle category and keyword. The expected
    // vector is calculated independently of the generator/predicate.
    final expected = [
      for (var i = 2; i < _largeCount; i += 4) 'synthetic-$i',
    ];
    expect(expected, hasLength(1250));
    final cold = _measure(
      operation: 'cold_generate_large_fixture_and_filter',
      expected: expected,
      perform: () => _filter(_generate(), ' NEEDLE ', ExpandedContentType.muscle),
    );

    final fixed = _generate();
    expect(fixed.map((e) => e.id).toSet().length, _largeCount);
    final hot = _measure(
      operation: 'hot_large_unchanged_fixture_filter_no_result_cache_claim',
      expected: expected,
      perform: () => _filter(fixed, ' NEEDLE ', ExpandedContentType.muscle),
    );
    expect(_filter(fixed, 'missing-query'), isEmpty);

    final env = Platform.environment;
    final sourceSha = await _git(['rev-parse', 'HEAD']);
    final sourceBlob = await _git(['hash-object', _sourcePath]);
    final fixtureBlob = await _git(['hash-object', _fixturePath]);
    final smokeBlob = await _git(['hash-object', _smokePath]);
    final lockBlob = await _git(['hash-object', 'pubspec.lock']);
    final trackedLockBlob = await _git(['rev-parse', 'HEAD:pubspec.lock']);
    final repository = env['GITHUB_REPOSITORY'];
    final runId = env['GITHUB_RUN_ID'];
    if (env['GITHUB_ACTIONS'] == 'true') {
      final sha = RegExp(r'^[a-f0-9]{40}$');
      for (final value in [sourceSha, sourceBlob, fixtureBlob, smokeBlob, lockBlob]) {
        expect(value, matches(sha));
      }
      expect(sourceBlob, await _git(['rev-parse', 'HEAD:$_sourcePath']));
      expect(fixtureBlob, await _git(['rev-parse', 'HEAD:$_fixturePath']));
      expect(smokeBlob, await _git(['rev-parse', 'HEAD:$_smokePath']));
      // Current CI regenerates an untracked lockfile. Record its content hash
      // as observed environment input, not a fictional pinned source blob.
      if (trackedLockBlob != null) expect(lockBlob, trackedLockBlob);
      expect(repository, isNotEmpty);
      expect(runId, isNotEmpty);
    }

    final receipt = {
      'authority': 'SOURCE_HOST_PERFORMANCE_FIXTURE_NOT_DEVICE_CERTIFIED',
      'referenceSha': _referenceSha,
      'sourceSHA': sourceSha,
      'sourceGitBlob': sourceBlob,
      'fixtureGitBlob': fixtureBlob,
      'smokeGitBlob': smokeBlob,
      'lockfileObservedGitBlob': lockBlob,
      'lockfileTrackedAtHead': trackedLockBlob != null,
      'fixtures': [
        {
          'id': 'corpo-actual-expanded-catalog-98',
          'generatorVersion': 1,
          'seed': null,
          'count': 98,
          'distribution': 'actual_immutable_catalog_no_rng',
          'expectedIntegrity': _digest(const ['m01']),
        },
        {
          'id': 'corpo-synthetic-expanded-catalog-large',
          'generatorVersion': 1,
          'seed': _seed,
          'count': _largeCount,
          'distribution': 'modulo4_categories_and_sparse_1024char_fields',
          'expectedIntegrity': _digest(expected),
        },
      ],
      'runnerProfile': {
        'os': Platform.operatingSystem,
        'osVersion': Platform.operatingSystemVersion,
        'runnerOS': env['RUNNER_OS'],
        'runnerArch': env['RUNNER_ARCH'],
        'imageOS': env['ImageOS'],
        'imageVersion': env['ImageVersion'],
        'dart': Platform.version,
      },
      'workflowRunURL': repository == null || runId == null
          ? null : 'https://github.com/$repository/actions/runs/$runId',
      'runAttempt': env['GITHUB_RUN_ATTEMPT'],
      'thresholdPolicy': 'correctness_only_no_latency_threshold',
      'results': [actual, cold, hot],
    };
    // ignore: avoid_print
    print('CORPO_CATALOG_PERFORMANCE_RECEIPT ${jsonEncode(receipt)}');
  }, timeout: const Timeout(Duration(minutes: 2)));
}
