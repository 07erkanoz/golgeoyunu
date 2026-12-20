// Perde efekt sesleri: sahnenin zaman eksenindeki (satır sırası + satır
// içi oran) olaylara bağlı sesler. Deprem, örs, çığ, gök gürültüsü gibi
// olaylar çizildiği an duyulur.
//
// Zaman ekseni geri gitmediği için (bkz. Narration.sceneProgress) her ses
// `önceki < u ≤ şimdi` olduğu karede bir kez çalar.
import 'perde.dart';

/// Sahnede [u] anında çalan bir ses. [every] > 0 ise [u]'dan [until]'e dek
/// sahne saatinin her [every] saniyesinde yinelenir ([phase] kaydırma).
class PerdeCue {
  const PerdeCue(
    this.u,
    this.sound, {
    this.volume = 0.6,
    this.pan = 0,
    this.every = 0,
    this.phase = 0,
    this.until = 0,
  });

  final double u;
  final String sound;
  final double volume;
  final double pan;
  final double every;
  final double phase;
  final double until;
}

/// Sahneden sahneye sesler. Değerler sahne çizimlerindeki eşiklerden
/// alınmıştır (yorumda dosya).
const perdeCues = <PerdeScene, List<PerdeCue>>{
  // perde_acilis.dart: kibrit 0,03, alev 0,05; şehir yanar 1,02; Kandilci
  // kandili söndürür (_d3: 2,46 ↔ u 2,22), zincir 2,36; kavanoz ipi 3,04;
  // ateşböcekleri saçılır 3,10+.
  PerdeScene.prologue: [
    PerdeCue(0.03, 'match', volume: 0.7),
    PerdeCue(0.05, 'fire', volume: 0.35),
    PerdeCue(1.02, 'fire', volume: 0.7),
    PerdeCue(2.22, 'fizzle', volume: 0.6),
    PerdeCue(2.36, 'chain', volume: 0.6),
    PerdeCue(3.04, 'creak', volume: 0.5),
    PerdeCue(3.10, 'firefly', volume: 0.4),
    PerdeCue(4.02, 'firefly', volume: 0.4),
  ],
  // perde.dart _galata: kanatlar 1,3; bayırda sekiz düşüş 2,085–2,72;
  // rüzgâr tutar 2,72; kuleden atlar 3,05; sürgün gemisi 4,5.
  PerdeScene.galata: [
    PerdeCue(1.3, 'glide', volume: 0.4),
    PerdeCue(2.118, 'land', volume: 0.3),
    PerdeCue(2.198, 'land', volume: 0.3),
    PerdeCue(2.277, 'land', volume: 0.3),
    PerdeCue(2.357, 'land', volume: 0.3),
    PerdeCue(2.436, 'land', volume: 0.3),
    PerdeCue(2.515, 'land', volume: 0.3),
    PerdeCue(2.595, 'land', volume: 0.3),
    PerdeCue(2.674, 'land', volume: 0.3),
    PerdeCue(2.72, 'gust', volume: 0.7),
    PerdeCue(3.05, 'glide', volume: 0.6),
    PerdeCue(4.5, 'creak', volume: 0.4),
  ],
  // perde.dart _skyroad: fişek 1,05; söner 2,02, denize düşer 2,18;
  // Hüdhüd 4,04; Tulpar 5,02.
  PerdeScene.skyroad: [
    PerdeCue(1.05, 'fire', volume: 0.8),
    PerdeCue(1.05, 'gust', volume: 0.5),
    PerdeCue(2.02, 'fizzle', volume: 0.5),
    PerdeCue(2.18, 'splash', volume: 0.8),
    PerdeCue(2.72, 'clap', volume: 0.35),
    PerdeCue(4.04, 'bird', volume: 0.5),
    PerdeCue(5.02, 'gust', volume: 0.5),
  ],
  // perde.dart _kaf: zümrüt dağ 0,05; Simurg 1,45; kuş kolu 2,02.
  PerdeScene.kaf: [
    PerdeCue(0.05, 'grind', volume: 0.35),
    PerdeCue(1.45, 'memory', volume: 0.45),
    PerdeCue(2.02, 'bird', volume: 0.5),
    PerdeCue(3.3, 'bird', volume: 0.4),
  ],
  // perde_east.dart _mirrorTale: aynada Simurg 0,3; zincirli el 2,05;
  // tipi 5,0; kavanoz titrer 5,5.
  PerdeScene.mirror: [
    PerdeCue(0.02, 'bird', volume: 0.45),
    PerdeCue(0.3, 'memory', volume: 0.45),
    PerdeCue(2.05, 'chain', volume: 0.5),
    PerdeCue(2.72, 'glide', volume: 0.4),
    PerdeCue(5.0, 'gust', volume: 0.8),
    PerdeCue(5.5, 'sting', volume: 0.5),
  ],
  // perde_east.dart _floodScene: güvercin 0,55; kuzgun 2,06; güvercin
  // 2,42; Kandilci zinciri 3,25; Ak Ana sudan 5,08.
  PerdeScene.flood: [
    PerdeCue(0.55, 'bird', volume: 0.45),
    PerdeCue(1.05, 'drip', volume: 0.4),
    PerdeCue(2.06, 'crow', volume: 0.6),
    PerdeCue(2.42, 'bird', volume: 0.5),
    PerdeCue(3.25, 'chain', volume: 0.6),
    PerdeCue(5.08, 'splash', volume: 0.5),
  ],
  // perde_east.dart: taş baş gözünü açar 0,72; deprem 2,55
  // (_agGodsTomb), baş yuvarlanır 2,6; Kandilciler 4,3.
  PerdeScene.gods: [
    PerdeCue(0.72, 'grind', volume: 0.4),
    PerdeCue(2.55, 'thunder', volume: 0.8),
    PerdeCue(2.6, 'crumble', volume: 0.8),
    PerdeCue(2.95, 'land', volume: 0.6),
    PerdeCue(4.3, 'sting', volume: 0.5),
  ],
  // perde_east.dart _dawnTale: kartallar 1,05; ok 1,8; İbrahim'in ateşi
  // 2,3, güle döner 2,62; deprem 4,02, taş dev 4,1.
  PerdeScene.dawn: [
    PerdeCue(1.05, 'glide', volume: 0.5),
    PerdeCue(1.8, 'throw', volume: 0.5),
    PerdeCue(2.3, 'fire', volume: 0.7),
    PerdeCue(2.62, 'solve', volume: 0.4),
    PerdeCue(4.02, 'thunder', volume: 0.8),
    PerdeCue(4.1, 'grind', volume: 0.6),
  ],
  // perde_east.dart _krCaravan: usta zincirde 0,9; alev çalınır 2,1;
  // görüntü kırılır 2,58; palanlar dökülür 4,2 / 4,42.
  PerdeScene.caravan: [
    PerdeCue(0.1, 'memory', volume: 0.4),
    PerdeCue(0.9, 'chain', volume: 0.55),
    PerdeCue(2.1, 'fizzle', volume: 0.5),
    PerdeCue(2.58, 'shatter', volume: 0.6),
    PerdeCue(4.75, 'crumble', volume: 0.5),
    PerdeCue(4.97, 'crumble', volume: 0.5),
  ],
  // perde_east.dart _krDragons: ejderler dalar 1,0; kar 2,4; fırtına 3,6.
  PerdeScene.dragons: [
    PerdeCue(1.0, 'growl', volume: 0.7),
    PerdeCue(2.32, 'bell', volume: 0.35),
    PerdeCue(3.6, 'gust', volume: 0.7),
  ],
  // perde_east.dart _krAvalanche: dağın kalbi (time·1,6) 2,15'e dek; dağ
  // nefes alır 2,08; ejderin gözü 2,72; çığ 3,02; kurt 4,36.
  PerdeScene.avalanche: [
    PerdeCue(
      1.0,
      'drum',
      volume: 0.25,
      every: 0.625,
      phase: 0.0625,
      until: 2.0,
    ),
    PerdeCue(2.08, 'breath', volume: 0.6),
    PerdeCue(2.72, 'growl', volume: 0.7),
    PerdeCue(3.02, 'thunder', volume: 0.9),
    PerdeCue(3.02, 'crumble', volume: 0.9),
    PerdeCue(4.36, 'howl', volume: 0.7),
  ],
  // perde_east.dart _fairiesScene: kıvılcım 2,05; dev savaşı 3,15; demir
  // kapı 4,0; Albastı 4,1.
  PerdeScene.fairies: [
    PerdeCue(2.05, 'firefly', volume: 0.45),
    PerdeCue(2.2, 'glide', volume: 0.4),
    PerdeCue(3.15, 'crumble', volume: 0.5),
    PerdeCue(4.0, 'gate', volume: 0.6),
    PerdeCue(4.1, 'growl', volume: 0.5),
  ],
  // perde_east.dart _undergroundScene: yer yarılır 2,08; dev yatar 2,3;
  // taş kapı 3,15; kuyu ipi 4,05; ensede nefes 4,42.
  PerdeScene.underground: [
    PerdeCue(2.08, 'crumble', volume: 0.7),
    PerdeCue(2.3, 'land', volume: 0.5),
    PerdeCue(3.15, 'grind', volume: 0.7),
    PerdeCue(4.05, 'creak', volume: 0.4),
    PerdeCue(4.42, 'breath', volume: 0.55),
    PerdeCue(4.6, 'growl', volume: 0.45),
  ],
  // perde_yeralti.dart Ötüken: kök sarar 0,1; topraktan 1,02; Umay 3,25;
  // Karabasan 5,05, geri çekilir 6,1; ışık 6,0.
  PerdeScene.otuken: [
    PerdeCue(0.1, 'creak', volume: 0.45),
    PerdeCue(1.02, 'crumble', volume: 0.35),
    PerdeCue(1.5, 'bird', volume: 0.3),
    PerdeCue(3.25, 'glide', volume: 0.45),
    PerdeCue(5.05, 'sting', volume: 0.6),
    PerdeCue(6.0, 'solve', volume: 0.45),
    PerdeCue(6.1, 'fizzle', volume: 0.4),
  ],
  // perde_yeralti.dart Ak Ana: taşın ardında su 0,4; kara kaz 1,05; Ak Ana
  // 2,05; Kişi düşer 3,44; dalış 4,58.
  PerdeScene.akAna: [
    PerdeCue(0.4, 'drip', volume: 0.4),
    PerdeCue(1.05, 'glide', volume: 0.45),
    PerdeCue(2.05, 'splash', volume: 0.4),
    PerdeCue(3.44, 'splash', volume: 0.7),
    PerdeCue(4.3, 'breath', volume: 0.5),
    PerdeCue(4.83, 'splash', volume: 0.6),
  ],
  // perde_yeralti.dart Erlik: Kişi düşer, Erlik olur 0,4; kafesler 3,0;
  // Körmösler 3,2.
  PerdeScene.erlik: [
    PerdeCue(0.4, 'land', volume: 0.5),
    PerdeCue(0.4, 'growl', volume: 0.7),
    PerdeCue(1.3, 'memory', volume: 0.4),
    PerdeCue(3.0, 'creak', volume: 0.4),
    PerdeCue(3.2, 'bats', volume: 0.4),
  ],
  // perde_yeralti.dart Ergenekon: demircinin çekici (perde_tasvir.dart
  // _tasvirDemirci, time·0,9) satır 3 ve 5'te; dağ erir 4,0; ustanın eli
  // (sin(time·5,5)) 5,45–6,2; körükler susar 6,05.
  PerdeScene.ergenekon: [
    PerdeCue(3.02, 'bell', volume: 0.25, every: 1.1111, until: 3.82),
    PerdeCue(4.0, 'fire', volume: 0.7),
    PerdeCue(4.3, 'howl', volume: 0.5),
    PerdeCue(5.02, 'bell', volume: 0.25, every: 1.1111, until: 5.82),
    PerdeCue(6.05, 'fizzle', volume: 0.45),
    PerdeCue(6.15, 'grind', volume: 0.5),
  ],
  // perde_son.dart _gokLines: kam davulu (_kamFig, time·1,1; satır 4'te
  // time·1,5); Sâye yükselir 2,1; Yel Ana 3,05; bulutların üstüne 4,15.
  PerdeScene.gok: [
    PerdeCue(0.05, 'drum', volume: 0.4, every: 0.9091, until: 0.95),
    PerdeCue(1.05, 'drum', volume: 0.4, every: 0.9091, until: 1.95),
    PerdeCue(2.1, 'glide', volume: 0.45),
    PerdeCue(3.05, 'gust', volume: 0.5),
    PerdeCue(4.05, 'drum', volume: 0.6, every: 0.6667, until: 4.95),
    PerdeCue(4.15, 'jump', volume: 0.5),
  ],
  // perde_son.dart _ulgenLines: Yel Ana 0,1; satır 2 şimşekleri (_flash
  // seed 0, rate 0,8); satır 4 Süge Toyon (seed 0,2, rate 1,1); kötü
  // ruhlar kaçar 4,1.
  PerdeScene.ulgen: [
    PerdeCue(0.1, 'gust', volume: 0.45),
    PerdeCue(2.05, 'thunder', volume: 0.6, every: 1.25, until: 2.95),
    PerdeCue(3.05, 'glide', volume: 0.45),
    PerdeCue(
      4.05,
      'thunder',
      volume: 0.7,
      every: 0.9091,
      phase: 0.7273,
      until: 4.95,
    ),
    PerdeCue(4.1, 'bats', volume: 0.4),
  ],
  // perde_son.dart _semaLines: Tulpar iner 0,05; ustanın kandili söner
  // 4,2; kurt uluması 5,15.
  PerdeScene.sema: [
    PerdeCue(0.05, 'glide', volume: 0.45),
    PerdeCue(4.2, 'fizzle', volume: 0.5),
    PerdeCue(5.15, 'howl', volume: 0.8),
  ],
  // perde_son.dart _kubbeLines: ustanın kandili titrer (satır 3).
  PerdeScene.yesilKubbe: [PerdeCue(3.05, 'fire_warn', volume: 0.4)],
  // perde_east.dart _endingScene / perde_tasvir.dart: kandil avuçlarda
  // 6,35; söner 8,0; ışık doğar 10,1; güneş parçası yerine 11,0; Hüdhüd
  // 12,05.
  PerdeScene.epilogue: [
    PerdeCue(6.35, 'memory', volume: 0.4),
    PerdeCue(8.0, 'fizzle', volume: 0.7),
    PerdeCue(10.1, 'memory', volume: 0.55),
    PerdeCue(10.8, 'glide', volume: 0.5),
    PerdeCue(11.0, 'solve', volume: 0.7),
    PerdeCue(12.05, 'bird', volume: 0.5),
  ],
};

/// [scene]'de zaman ekseni [from]'dan [to]'ya, sahne saati [t0]'dan
/// [t1]'e ilerlerken çalması gereken sesler.
Iterable<PerdeCue> perdeCuesBetween(
  PerdeScene scene,
  double from,
  double to,
  double t0,
  double t1,
) sync* {
  final cues = perdeCues[scene];
  if (cues == null || to <= from) return;
  for (final c in cues) {
    if (c.every <= 0) {
      if (from < c.u && c.u <= to) yield c;
      continue;
    }
    if (to <= c.u || from >= c.until) continue;
    // Yinelenen ses: aralıktaki saatte bir vuruş sınırı geçildiyse.
    if (((t1 - c.phase) / c.every).floor() >
        ((t0 - c.phase) / c.every).floor()) {
      yield c;
    }
  }
}
