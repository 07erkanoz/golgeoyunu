import 'dart:math' as math;

/// Oyunun görüntüyü etkileyen rastgeleliği tek kaynaktan alır.
///
/// Oyunda her açılış farklıdır (saatten tohum). Testler [seed] ile sabit bir
/// tohum verir; bileşenler hep aynı sırayla kurulduğundan aynı bölüm, aynı
/// adım sayısında piksel piksel aynı kareyi çizer (görsel regresyon testleri).
///
/// Ses gibi görüntüyü değiştirmeyen rastgelelik buraya bağlanmaz: sesin
/// yüklenme zamanı oynaktır, ana kaynağı tüketirse sırayı bozar.
abstract final class GameRng {
  static math.Random _master = math.Random();

  /// Bundan sonra kurulan her şey bu tohumdan türer.
  static void seed(int value) => _master = math.Random(value);

  /// Bileşenin kendi üreteci (ana kaynaktan tohumlanır).
  static math.Random create() => math.Random(_master.nextInt(1 << 32));

  /// Kuruluşta bir kez çekilen değerler (ör. canlandırma evresi) için.
  static double nextDouble() => _master.nextDouble();
}
