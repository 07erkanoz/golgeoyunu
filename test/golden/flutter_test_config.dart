// test/golden altındaki her test bu kurulumla koşar: gerçek yazı tipi
// (test ortamı yazıları kare blok çizer) ve küçük farkları bağışlayan
// karşılaştırıcı.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Değişen piksel oranı bunun altındaysa kare aynı sayılır. Kenar
/// yumuşatmadaki ufak oynamalar geçer; bir figürün yer değiştirmesi geçmez.
const double kGoldenTolerance = 0.003;

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFonts();
  goldenFileComparator = TolerantGoldenComparator(
    Uri.file('${Directory.current.path}/test/golden/golden_test.dart'),
  );
  await testMain();
}

Future<void> _loadFonts() async {
  // Oyun yazıları 'Roboto' adını ister; depodaki Noto Sans onun yerine geçer.
  final roboto = FontLoader('Roboto');
  for (final f in ['NotoSans-Regular', 'NotoSans-Italic', 'NotoSans-Bold']) {
    final bytes = File('test/fonts/$f.ttf').readAsBytesSync();
    roboto.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await roboto.load();
  // Başlığın gömülü yazı tipi (oyunda pubspec'ten gelir).
  final rakkas = FontLoader('Rakkas')
    ..addFont(rootBundle.load('assets/fonts/Rakkas-Regular.ttf'));
  await rakkas.load();
}

/// Değişen piksel oranı [tolerance] altındaysa geçer; geçmezse fark
/// görüntülerini test/golden/failures altına yazar.
class TolerantGoldenComparator extends LocalFileComparator {
  TolerantGoldenComparator(super.testFile, {this.tolerance = kGoldenTolerance});

  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
