import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander/core/data/network.dart';
import 'package:wander/core/data/pack_file_backend.dart';
import 'package:wander/core/data/packs.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('城市包下载后写入文件、元数据，删除时同步清理', () async {
    final directory = await Directory.systemTemp.createTemp('wander-pack-test');
    addTearDown(() => directory.delete(recursive: true));

    const manifest = {
      'packs': [
        {
          'id': 'tokyo',
          'cityKey': 'city_name',
          'version': '1.0.0',
          'updatedAt': '2026-12-23T09:00:00+09:00',
          'sizeBytes': 10,
          'url': 'tokyo.json',
        },
      ],
    };
    const pack = {
      'id': 'tokyo',
      'version': '1.0.0',
      'spots': [],
    };

    final client = MockClient((request) async {
      if (request.url.path.endsWith('/index.json')) {
        return http.Response(jsonEncode(manifest), 200);
      }
      return http.Response(jsonEncode(pack), 200);
    });

    final preferences = await SharedPreferences.getInstance();
    final repository = PackRepository(
      ApiClient(client: client),
      ResponseCache(preferences: preferences),
      preferences: preferences,
      files: PackFileBackend(rootPath: directory.path),
    );

    final manifests = await repository.fetchManifest();
    expect(manifests.single.id, 'tokyo');

    final metadata = await repository.download(
      manifests.single,
      onProgress: (received, total) {
        expect(received, greaterThan(0));
      },
    );

    expect(metadata.version, '1.0.0');
    expect(metadata.sizeBytes, utf8.encode(jsonEncode(pack)).length);
    final packFile = File(
      '${directory.path}${Platform.pathSeparator}wander_packs'
      '${Platform.pathSeparator}tokyo.json',
    );
    expect(await packFile.exists(), isTrue);

    var installed = await repository.installed();
    expect(installed.single.id, 'tokyo');

    await repository.remove('tokyo');
    expect(await packFile.exists(), isFalse);
    installed = await repository.installed();
    expect(installed, isEmpty);
  });

  test('下载内容与清单 ID 不一致时拒绝写入', () async {
    final directory = await Directory.systemTemp.createTemp('wander-bad-pack');
    addTearDown(() => directory.delete(recursive: true));

    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({'id': 'paris', 'version': '1.0.0'}),
        200,
      ),
    );
    final preferences = await SharedPreferences.getInstance();
    final repository = PackRepository(
      ApiClient(client: client),
      ResponseCache(preferences: preferences),
      preferences: preferences,
      files: PackFileBackend(rootPath: directory.path),
    );

    final manifest = CityPackManifest(
      id: 'tokyo',
      cityKey: 'city_name',
      version: '1.0.0',
      updatedAt: DateTime(2026),
      url: 'https://example.com/tokyo.json',
      sizeBytes: 10,
    );

    expect(
      () => repository.download(manifest),
      throwsA(isA<ApiException>()),
    );
  });
}
