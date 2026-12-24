import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/painting.dart';

import '../settings.dart';
import 'audio.dart';
import 'creatures.dart';
import 'golge_game.dart';
import 'lesson.dart';
import 'palette.dart';
import 'perde.dart';
import 'perde_sesleri.dart';
import 'strings.dart';

/// Hikâye katmanı: siyah ekranda akan sinematik satırlar, bölüm başlıkları,
/// oyun içi fısıltılar ve hatıra sayacı.
///
/// Oyun içinde her yazının sabit bir yeri vardır, hiçbiri yer değiştirmez
/// ve birbirinin üstüne binmez: yer adı en üstte, ipucu hemen altında,
/// efsane kartı ortada, hikâye fısıltısı en altta.
class Narration extends Component with HasGameReference<GolgeGame> {
  Narration() : super(priority: 20);

  static const _lineIn = 1.2;
  static const _lineHold = 2.8;
  static const _lineOut = 1.0;

  /// Satır ekranda kalma süresi: uzun satırlar okunacak kadar kalır;
  /// seslendirilmişse ses bitene dek.
  double get _hold {
    if (_lines.isEmpty) return _lineHold;
    final line = _lines[_lineIndex.clamp(0, _lines.length - 1)];
    return math.max(
      math.max(_lineHold, line.length * 0.055),
      _lineVoice + 0.5 - _lineIn,
    );
  }

  /// Perdenin şu anki satırının ses süresi (yoksa 0).
  double _lineVoice = 0;

  /// Perdenin satırı başlarken sesi çalınır (anlatıcı okur).
  void _speakLine() {
    _lineVoice = 0;
    if (_lineIndex >= _lines.length) return;
    final index = _lineIndex;
    GameAudio.instance.speak(
      _lines[index],
      interrupt: true,
      onStart: (d) => _voiceStarted(index, d),
    );
  }

  /// Satırın sesi şimdi başladı, [seconds] sürecek. Ses geç başladıysa
  /// (yükleme) satır o kadar uzar: sesin bittiği an satır başından sayılır.
  void _voiceStarted(int index, double seconds) {
    if (_lineIndex == index && inCinematic) _lineVoice = _lineT + seconds;
  }

  /// Testler: o anki satırın sesi şimdi başlamış gibi (ses motoru testte
  /// çalmaz).
  void debugVoiceStarted(double seconds) => _voiceStarted(_lineIndex, seconds);

  /// Perde sahnesinin zaman ekseni: satır sırası + satır içindeki oran.
  /// Oran hiç geri gitmez: ses geç başlayıp satırı uzatırsa kalan kısım
  /// kalan süreye yayılır; atlanınca kalan kısım kapanışta hızla oynar.
  double get sceneProgress => _lineIndex + _lineFrac;

  /// Satır atlanınca kapanırken o satırın sesleri çalmaz.
  bool _cuesQuiet = false;

  /// Testler: perdede çalan her efekt sesi.
  void Function(String sound)? debugOnCue;

  /// Sahnenin [u0]'dan şimdiye geçtiği olayların sesleri.
  void _playCues(double u0, double t0) {
    final scene = _scene;
    if (scene == null || _cuesQuiet) return;
    for (final c in perdeCuesBetween(scene, u0, sceneProgress, t0, _sceneT)) {
      debugOnCue?.call(c.sound);
      GameAudio.instance.play(
        c.sound,
        volume: c.volume,
        pan: c.pan,
        minGapMs: 0,
      );
    }
  }

  /// Satır içindeki oran (0 → 1), kare kare ilerletilir.
  double _lineFrac = 0;

  void _advanceFrac(double dt) {
    final rest = _lineIn + _hold + _lineOut - _lineT;
    _lineFrac = rest <= 0
        ? 1
        : math.min(1, _lineFrac + dt * (1 - _lineFrac) / (rest + dt));
  }

  List<String> _lines = const [];
  int _lineIndex = 0;
  double _lineT = 0;
  double _backdrop = 0;
  VoidCallback? _onCinematicDone;

  /// Satırların altında oynayan perde sahnesi (yoksa siyah ekran).
  PerdeScene? _scene;
  double _sceneT = 0;

  String? _title;
  String _subtitle = '';
  String _place = '';

  /// Bölümün içinde yeni bir yere girince üstte beliren ad.
  String? _area;
  double _areaT = 0;

  /// Efsane varlığıyla ilk karşılaşma: adı, kim olduğu (tek cümle) ve
  /// Defter'e yazıldığı. Karşılaşma anında gösterilir (yalnız bölüm başlığı
  /// ve perde varken bekler); hikâye fısıltısını beklemez, kesmez: ikisi
  /// ayrı şeritlerde durur (kart ortada, fısıltı altta).
  void showMyth(String name, String who) => _myths.add((name, who));

  final _myths = <(String, String)>[];
  (String, String)? _myth;
  double _mythT = 0;
  double _mythLen = 5.0;

  /// Şu an gösterilen efsane kartının adı (testler için).
  String? get debugMyth => _myth?.$1;

  void showArea(String name) {
    _remember(RecentKind.place, name);
    _area = name;
    _areaT = 0;
  }

  double _titleT = 0;

  /// Bekleyen fısıltılar ve sıraya girdikleri an.
  final _whispers = <(String, double)>[];

  /// Söylenene dek sırada bekleyen anılar: oyuncu onları kendi bulup aldı,
  /// yeri geçildi diye atılmaz.
  final _anilar = <String>{};

  /// Başka söz konuşurken gelen tehlike uyarısı: sözü kesmez, yazısı hemen
  /// görünür.
  String? _uyari;
  double _uyariT = 0;

  /// Testler: ekrandaki fısıltının sesi şimdi başlamış, [sn] sürecekmiş gibi
  /// (ses motoru testte çalmaz).
  void debugFisiltiSesi(double sn) =>
      _whisperLen = _whisperVoice = _whisperT + sn;

  /// Ekrandaki uyarı yazısı (testler için).
  String? get debugUyari => _uyari;
  String? _whisper;
  double _whisperT = 0;

  /// Ekrandaki fısıltının süresi (sırada bekleyen varsa kısalır).
  double _whisperLen = 0;

  /// Anlatımın kendi saati (sıradakinin ne kadar beklediğini ölçer).
  double _clock = 0;

  /// Bu kadar bekleyen satır ekrana gelmez: o yer çoktan geçildi; "Az önce"
  /// panelinde okunur.
  static const double staleAfter = 20;

  double _counterT = 99;
  double _fireflyT = 99;

  bool get inCinematic => _lines.isNotEmpty;

  /// Perdeden dünyaya geçiş: perdenin son karesi (sahne, saati, ilerleyişi)
  /// ve geçişin saati. Kamera perdenin içine, Sâye'nin durduğu yere dalar;
  /// perde büyüyüp çözülürken altından bölüm açılır.
  (PerdeScene, double, double)? _out;
  double _outT = 0;
  static const double outDuration = 1.7;

  /// Geçiş sürüyor mu (testler için).
  bool get inPerdeOut => _out != null;

  /// Perde oynuyor mu: ekrandaki "Atla" düğmesi bunu dinler.
  final perdeOn = ValueNotifier<bool>(false);

  void playCinematic(
    List<String> lines,
    VoidCallback onDone, {
    bool instantBlack = false,
    PerdeScene? scene,
  }) {
    _lines = lines;
    _out = null;
    // Sahne önce: "Atla" düğmesi perdeOn değişince son perdeyi tanısın.
    _scene = lines.isEmpty ? null : scene;
    perdeOn.value = lines.isNotEmpty;
    _sceneT = 0;
    GameAudio.instance.perde(_scene != null);
    _lineIndex = 0;
    _lineT = 0;
    _lineFrac = 0;
    _cuesQuiet = false;
    _backdrop = instantBlack ? 1 : 0;
    _onCinematicDone = onDone;
    _whisper = null;
    _title = null;
    if (lines.isEmpty) {
      GameAudio.instance.stopVoice(clearQueue: true);
    } else {
      _speakLine();
    }
  }

  /// Perde atlanabilir mi: son perde (oyunun sonu) atlanmaz.
  bool get skippable => _scene != PerdeScene.epilogue;

  /// Bölüm içinde oynayan kısa sahne (perde değil): "Atla" onu geçer.
  VoidCallback? _sceneSkip;
  bool get inScene => _sceneSkip != null;

  void beginScene(VoidCallback skip) {
    _sceneSkip = skip;
    _scene = null;
    perdeOn.value = true;
  }

  void endScene() {
    _sceneSkip = null;
    if (!inCinematic) perdeOn.value = false;
  }

  /// Sahnenin tamamını atlar (Esc).
  void skipAll() {
    final scene = _sceneSkip;
    if (scene != null) {
      scene();
      return;
    }
    if (!inCinematic || !skippable) return;
    GameAudio.instance.stopVoice(clearQueue: true);
    _cuesQuiet = true;
    _lineIndex = _lines.length - 1;
    _lineVoice = 0;
    _lineT = _lineIn + _hold;
  }

  /// Satırı kapatmaya başla; zaten kapanıyorsa hemen sonrakine geç.
  void skip() {
    if (!inCinematic || !skippable) return;
    // Satır geçilince sesi de susar.
    GameAudio.instance.stopVoice(clearQueue: true);
    _cuesQuiet = true;
    _lineVoice = 0;
    final fadeOutStart = _lineIn + _hold;
    _lineT = _lineT < fadeOutStart
        ? fadeOutStart
        : fadeOutStart + _lineOut + 0.001;
  }

  /// Az önce ekrana gelenler (en yenisi sonda): okumayı kaçıran "i"
  /// düğmesinden yeniden okur. Bölüm değişince temizlenir.
  final recent = <RecentLine>[];

  /// İpucunun somut çözümü: "Az önce" panelinde katlı durur, istenince
  /// açılır (ekrana yazılmaz).
  void rememberSolution(String text) => _remember(RecentKind.solution, text);

  void _remember(RecentKind kind, String text) {
    if (text.trim().isEmpty) return;
    if (recent.isNotEmpty &&
        recent.last.text == text &&
        recent.last.kind == kind) {
      return;
    }
    recent.add(RecentLine(kind, text));
    if (recent.length > 24) recent.removeAt(0);
  }

  void showTitle(String title, String subtitle, [String place = '']) {
    recent.clear();
    _remember(RecentKind.title, '$title\n$subtitle');
    _title = title;
    _subtitle = subtitle;
    _place = place;
    _titleT = 0;
    // Önceki bölümün alan adı yeni bölümün başında kalmasın.
    _area = null;
  }

  /// Hikâye fısıltısı. Ayarlardan kapatılmışsa ekrana gelmez, yalnız
  /// "Az önce" paneline yazılır; [story] false olanlar (oynanışı da
  /// anlatanlar) her zaman söylenir.
  /// Uzun yazıyı ekranda tek tek akacak parçalara böler: önce satırlara,
  /// sonra cümlelere; kısa cümleler [max] harfi aşmadan birleşir (tırnak
  /// içi sözler ayrı parça).
  static List<String> chunks(String text, {int max = 80}) {
    final out = <String>[];
    for (final line in text.split('\n')) {
      final l = line.trim();
      if (l.isEmpty) continue;
      if (l.length <= max) {
        out.add(l);
        continue;
      }
      // Cümle sonlarında ve iki konuşanın sözü arasında bölünür; bir
      // kahramanın sözü başka sözle aynı parçaya girmez.
      final parts = l.split(RegExp(r'(?<=[.!?…;])\s+|(?<=”)\s+(?=“)'));
      var cur = '';
      for (final p in parts) {
        if (cur.isEmpty) {
          cur = p;
        } else if (cur.length + 1 + p.length <= max &&
            !p.startsWith('“') &&
            !cur.endsWith('”')) {
          cur = '$cur $p';
        } else {
          out.add(cur);
          cur = p;
        }
      }
      if (cur.isNotEmpty) out.add(cur);
    }
    return out;
  }

  /// Uzun perde satırının o an görünen parçası ([f] satırın 0-1 arası
  /// ilerleyişi): satır cümle cümle akar, her parça en çok iki satır;
  /// parçalar uzunluklarıyla orantılı sürer (sesle aşağı yukarı eş).
  static String chunkAt(String line, double f, {int max = 100}) {
    final parts = chunks(line, max: max);
    if (parts.length < 2) return line;
    final total = parts.fold(0, (a, p) => a + p.length);
    var acc = 0;
    for (final p in parts) {
      acc += p.length;
      if (f * total < acc) return p;
    }
    return parts.last;
  }

  /// Ekranda ya da kulakta başka söz var mı (bölüm başlığı, efsane kartı,
  /// fısıltı, anlatım sesi).
  bool get busy =>
      inCinematic ||
      _title != null ||
      _myth != null ||
      _myths.isNotEmpty ||
      _whisper != null ||
      _whispers.isNotEmpty ||
      GameAudio.instance.talking;

  /// Tek seferde tek söz: yeni söz öncekinin bitmesini bekler; konuşan söz
  /// hiçbir zaman yarıda kesilmez. [urgent] tehlike uyarısıdır: bir ses
  /// konuşuyorsa beklemeden yazıyla gösterilir, değilse sıranın önüne geçer.
  /// [ani] oyuncunun aldığı anıdır: sırası ne kadar sürse de söylenir.
  void whisper(
    String text, {
    bool story = true,
    bool urgent = false,
    bool ani = false,
  }) {
    if (story && !urgent && !Settings.storyWhispers) {
      _remember(RecentKind.story, text);
      return;
    }
    if (ani) _anilar.add(text);
    if (urgent) {
      if (GameAudio.instance.talking || _whisperVoice > _whisperT) {
        _remember(RecentKind.story, text);
        _uyari = text;
        _uyariT = 0;
        return;
      }
      _whisper = null;
      _whispers.insert(0, (text, _clock));
      return;
    }
    // Yazı ekranı kaplamasın: seslendirilmeyecek uzun yazı (düzeneğin şiiri,
    // olay anlatımı) cümle cümle, art arda gösterilir.
    if (!GameAudio.instance.speaks(text)) {
      for (final l in chunks(text)) {
        _whispers.add((l, _clock));
      }
      return;
    }
    _whispers.add((text, _clock));
  }

  /// Çok adımlı bir düzeneğin o anki adımı (yoksa null); her karede oyun
  /// belirler. Sol üstte küçük, kalıcı bir satır olarak yazılır.
  String? objective;
  TextPainter? _goalTp;
  String? _goalText;

  void _objectiveLine(Canvas canvas, String s, double unit) {
    if (s != _goalText) {
      _goalText = s;
      _goalTp = TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: 'Roboto',
            color: kText.withValues(alpha: 0.9),
            fontSize: math.max(12, unit * 0.022),
            height: 1.3,
            shadows: const [Shadow(blurRadius: 6, color: Color(0xFF000000))],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: math.max(240, game.size.x * 0.45));
    }
    final tp = _goalTp!;
    const left = 24.0;
    const top = 54.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left - 10, top - 6, tp.width + 20, tp.height + 12),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0x8C0A0605),
    );
    canvas.drawRect(
      Rect.fromLTWH(left - 10, top - 6, 3, tp.height + 12),
      Paint()..color = const Color(0xFFE0A15F),
    );
    tp.paint(canvas, const Offset(left, top));
  }

  /// Sahne değişince (yeni bölüm, menü) eski bölümün bekleyen fısıltıları
  /// ve ipuçları atılır; yeni bölümde bağlamsız belirmesinler.
  void resetScene() {
    GameAudio.instance.stopVoice(clearQueue: true);
    objective = null;
    recent.clear();
    _myths.clear();
    _myth = null;
    _whispers.clear();
    _anilar.clear();
    _uyari = null;
    _whisper = null;
    _hint = null;
    _ready = null;
    _readyAt = null;
    _lastHint = null;
    hintReady.value = false;
    _area = null;
  }

  /// İpucu: ekrana kendiliğinden yazılmaz. Sâye ipucu gerektiren bir yere
  /// gelince ipucu simgesi yanar ("ben buradayım" diye ara sıra kıpırdar);
  /// oyuncu simgeye dokununca (klavyede H) ipucu kısa bir süre üstte,
  /// yer adının altında görünür. Her ipucu "Az önce" panelinde de durur.
  /// Yeni gelen ipucu bekleyenin yerine geçer (oyuncunun şu an olduğu yer).
  /// [onShown] ipucu hazır olunca çağrılır. Yalnız perde sırasında `false`.
  bool hint(String text, {bool queue = false, VoidCallback? onShown}) {
    if (!queue && !canHint) return false;
    _remember(RecentKind.hint, text);
    onShown?.call();
    // İpuçları kapalı: simge yanmaz, yalnız panelde okunur.
    if (!Settings.hints) return true;
    if (_hint == text) return true;
    _ready = text;
    _lastHint = text;
    _readyAt = game.player?.center.clone();
    hintReady.value = true;
    return true;
  }

  /// Simge yandığında Sâye'nin durduğu yer: oradan uzaklaşınca simge söner
  /// (ipucu o yerin ipucu; okunmadıysa "Az önce" panelinde durur).
  Vector2? _readyAt;
  static const double hintReach = 320; // on kare

  void _expireHint() {
    final at = _readyAt;
    final p = game.player;
    if (_ready == null || at == null || p == null) return;
    if ((p.center - at).length > hintReach) {
      _ready = null;
      _readyAt = null;
      hintReady.value = false;
    }
  }

  /// Simge yanınca bekleyen ipucu; okunan son ipucu (simgeye yeniden
  /// dokununca tekrar gösterilir).
  String? _ready;
  String? _lastHint;

  /// İpucu simgesi yanık mı (bekleyen ipucu var).
  final hintReady = ValueNotifier<bool>(false);

  /// Simgeye dokunuldu: bekleyen ipucu (yoksa son okunan) gösterilir;
  /// ekrandaysa kapanır.
  void revealHint() {
    if (inCinematic) return;
    final text = _ready ?? (_hint == null ? _lastHint : null);
    if (text == null) {
      _hint = null;
      return;
    }
    _hint = text;
    _hintT = 0;
    _ready = null;
    hintReady.value = false;
  }

  /// Şu an yeni bir ipucu gösterilebilir mi?
  bool get canHint => !inCinematic;

  /// Bekleyen (simgede duran) ipucu (testler için).
  String? get debugReadyHint => _ready;

  String? get debugWhisper => _whisper;

  /// Ekrandaki fısıltı (en çok bir tane; testler için).
  List<String> get debugWhispers => [?_whisper];
  String? get debugHint => _hint;

  String? _hint;
  double _hintT = 0;
  double _hintDuration(String s) => 3.5 + s.length * 0.05;

  void pulseCounter() => _counterT = 0;

  void pulseFireflies() => _fireflyT = 0;

  /// Gölge hakları değişti: göstergeleri bir an parlar.
  void pulseShadow() => _shadowT = 0;
  double _shadowT = 99;

  /// Küçük gölge tasviri (baş, gövde; ayak noktası [feet]): hak varsa
  /// açık renkli ve ışıltılı, yoksa soluk bir çizgi.
  void _shadowIcon(Canvas c, Offset feet, double a, {bool glow = false}) {
    if (glow) {
      glowDot(
        c,
        feet - const Offset(0, 8),
        13,
        const Color(0xFFB8A0E0),
        0.35 * a,
      );
    }
    final p = Paint()
      ..color = (glow ? const Color(0xFFE6DCF8) : kText).withValues(alpha: a);
    if (!glow) {
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9;
    }
    c.drawCircle(feet - const Offset(0, 13), 3.2, p);
    c.drawPath(
      Path()
        ..moveTo(feet.dx - 2.6, feet.dy - 9.6)
        ..lineTo(feet.dx + 2.6, feet.dy - 9.6)
        ..lineTo(feet.dx + 4.4, feet.dy)
        ..lineTo(feet.dx - 4.4, feet.dy)
        ..close(),
      p,
    );
  }

  double _whisperDuration(String s) => 3.5 + s.length * 0.06;

  /// Sırada bekleyen varken: okunacak kadar.
  double _busyDuration(String s) => 2.4 + s.length * 0.04;

  @override
  void update(double dt) {
    _clock += dt;
    GameAudio.instance.updateVoice(dt);
    _expireHint();
    if (_out != null) {
      _outT += dt;
      if (_outT >= outDuration || inCinematic) _out = null;
    }
    if (inCinematic) {
      _backdrop = math.min(1, _backdrop + dt / 1.5);
      final u0 = sceneProgress, t0 = _sceneT;
      _lineT += dt;
      _sceneT += dt;
      _advanceFrac(dt);
      _playCues(u0, t0);
      if (_lineT > _lineIn + _hold + _lineOut) {
        _lineT = 0;
        _lineFrac = 0;
        _cuesQuiet = false;
        _lineIndex++;
        _speakLine();
        if (_lineIndex >= _lines.length) {
          _lines = const [];
          perdeOn.value = false;
          _backdrop = 0;
          if (_scene != null) GameAudio.instance.perde(false);
          // Perdeden dünyaya geçiş: son kare büyüyerek dünyaya karışır.
          if (_scene != null) {
            _out = (_scene!, _sceneT, _lineIndex.toDouble());
            _outT = 0;
          }
          _scene = null;
          final cb = _onCinematicDone;
          _onCinematicDone = null;
          cb?.call();
        }
      }
    }
    if (_title != null) {
      _titleT += dt;
      if (_titleT > 6) _title = null;
    }
    if (_area != null) {
      _areaT += dt;
      if (_areaT > 5) _area = null;
    }
    if (_myth == null) {
      if (_myths.isNotEmpty && _title == null && !inCinematic) {
        _myth = _myths.removeAt(0);
        _remember(RecentKind.legend, '${_myth!.$1}\n${_myth!.$2}');
        _mythT = 0;
        // Arka arkaya kart bekliyorsa her biri okunacak kadar kalır.
        _mythLen = _myths.isEmpty ? 5.0 : 4.0;
      }
    } else {
      _mythT += dt;
      if (_mythT > _mythLen) _myth = null;
    }
    _updateWhispers(dt);
    _yerA = (_yerA + (_yerAcik && !busy ? dt * 1.6 : -dt * 3)).clamp(0.0, 1.0);
    if (_hint != null) {
      _hintT += dt;
      if (_hintT > _hintDuration(_hint!)) _hint = null;
    }
    _counterT += dt;
    _fireflyT += dt;
    _shadowT += dt;
    _amacT += dt;
  }

  int _amacN = -1;
  double _amacT = 9;

  /// Beklerken yazılan yer bilgisi (yer_bilgi.dart): ad ve metin. Aynı yer
  /// sürdükçe kalır, null gelince söner.
  (String, String)? _yer;
  bool _yerAcik = false;
  double _yerA = 0;

  void yerBilgisi((String, String)? bilgi) {
    _yerAcik = bilgi != null;
    if (bilgi != null && (_yerA < 0.02 || _yer == null)) _yer = bilgi;
    if (bilgi != null && bilgi.$1 != _yer?.$1) _yerAcik = false;
  }

  /// Ekrandaki yer bilgisi (testler için).
  (String, String)? get debugYer => _yerA > 0.5 ? _yer : null;

  void _updateWhispers(double dt) {
    if (_uyari case final u?) {
      _uyariT += dt;
      if (_uyariT > _whisperDuration(u)) _uyari = null;
    }
    if (_whisper != null) _whisperT += dt;
    // Sırada bekleyen varsa ekrandaki okunacak kadar kalır; sesi yarım
    // kesilmez.
    if (_whispers.isNotEmpty && _whisper != null) {
      _whisperLen = math.max(
        _whisperVoice,
        math.min(
          _whisperLen,
          math.max(_busyDuration(_whisper!), _whisperT + 0.8),
        ),
      );
    }
    if (_whisper != null && _whisperT > _whisperLen) _whisper = null;
    if (_whispers.isEmpty || inCinematic) return;
    // Çok bekleyen satırlar ekrana gelmez (yer geçildi), panele düşer;
    // alınan anı ise bekler.
    _whispers.removeWhere((e) {
      if (_clock - e.$2 <= staleAfter || _anilar.contains(e.$1)) return false;
      _remember(RecentKind.story, e.$1);
      return true;
    });
    if (_whispers.isEmpty) return;
    // Tek seferde tek söz: önceki yazı ve ses bitmeden yenisi gelmez.
    if (_whisper != null || GameAudio.instance.talking) return;
    final shown = _whispers.removeAt(0).$1;
    _anilar.remove(shown);
    _whisper = shown;
    _remember(RecentKind.story, shown);
    _whisperT = 0;
    _whisperLen = _whisperDuration(shown);
    _whisperVoice = 0;
    // Seslendirilmişse okunur; yazı ses bitene dek kalır (ses sıradaysa
    // başladığı andan itibaren).
    GameAudio.instance.speak(
      shown,
      onStart: (d) {
        if (_whisper != shown) return;
        _whisperVoice = _whisperT + d + 0.8;
        _whisperLen = math.max(_whisperLen, _whisperVoice);
      },
    );
  }

  /// Ekrandaki fısıltının sesinin bittiği an (kendi saatine göre): sırada
  /// bekleyen olsa da yazı bundan önce kapanmaz.
  double _whisperVoice = 0;

  double _envelope(double t, double fadeIn, double hold, double fadeOut) {
    if (t < fadeIn) return t / fadeIn;
    if (t < fadeIn + hold) return 1;
    return (1 - (t - fadeIn - hold) / fadeOut).clamp(0.0, 1.0);
  }

  void _text(
    Canvas canvas,
    String s,
    Offset center,
    double fontSize,
    double alpha, {
    bool italic = false,
    double spacing = 0,
    double maxWidth = 900,
    Color color = kText,
    bool shadow = true,
    FontWeight weight = FontWeight.w300,
    double anchor = 0.5,
  }) {
    if (alpha <= 0) return;
    // Dizilmiş yazılar önbellekte: saydamlık 20 basamağa yuvarlanır, böylece
    // solma sırasında bile her karede yeniden dizilmez.
    final a = (alpha * 20).round() / 20;
    if (a <= 0) return;
    final key =
        '$s|$fontSize|$italic|$spacing|$maxWidth|${color.toARGB32()}|$a|$shadow|'
        '${weight.value}';
    var tp = _cache[key];
    if (tp == null) {
      if (_cache.length > 120) _clearCache();
      tp = _cache[key] = _layout(
        s,
        fontSize,
        a,
        italic,
        spacing,
        maxWidth,
        color,
        shadow,
        weight,
      );
    }
    // [anchor]: noktanın yazının neresine düştüğü (0 üst, 0.5 orta, 1 alt).
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height * anchor));
  }

  /// Dizilmiş metnin yüksekliği (önbellekten).
  double _yukseklik(String s, double fontSize, double maxWidth) {
    final key = 'boy|$s|$fontSize|$maxWidth';
    final tp = _cache[key] ??= _layout(
      s,
      fontSize,
      1,
      false,
      0,
      maxWidth,
      kText,
      true,
      FontWeight.w400,
    );
    return tp.height;
  }

  final _cache = <String, TextPainter>{};

  /// Önbellek boşaltılırken dizilmiş metinlerin yerel kaynakları da bırakılır.
  void _clearCache() {
    for (final tp in _cache.values) {
      tp.dispose();
    }
    _cache.clear();
  }

  /// İstem etiketi: sol üst köşede, koyu zemin, ılık kenar.
  void _prompt(
    Canvas canvas,
    String s,
    double w,
    double h,
    double unit,
    double alpha,
  ) {
    if (alpha <= 0) return;
    final a = (alpha * 20).round() / 20;
    // Sakin ama okunur: telefonda da küçülmez; yazı büyüklüğü ayarıyla büyür.
    final size = math.max(13.5, unit * 0.024) * Settings.textScale;
    final key = 'istem|$s|$size|$a';
    final tp = _cache[key] ??= _layout(
      s,
      size,
      a,
      false,
      0.3,
      w * 0.6,
      const Color(0xFFFFE9C4),
      false,
      FontWeight.w400,
    );
    // Hep aynı yerde: üstte ortada, yer adının altında.
    final bw = tp.width + 24;
    final bh = tp.height + 10;
    final left = (w - bw) / 2;
    final y = hintTop(h);
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, y, bw, bh),
      Radius.circular(math.min(bh / 2, 14)),
    );
    canvas.drawRRect(
      box,
      Paint()..color = const Color(0xFF140C09).withValues(alpha: 0.7 * a),
    );
    canvas.drawRRect(
      box,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFE0A15F).withValues(alpha: 0.4 * a),
    );
    tp.paint(canvas, Offset(left + 12, y + 5));
  }

  /// Perdeden dünyaya: perdenin son karesi Sâye'nin ekrandaki yerine doğru
  /// büyür (kamera perdeye dalar), kandilin ılık ışığı bir an parlar, perde
  /// çözülür; altta bölüm karanlıktan açılır.
  void _perdeOut(Canvas canvas, Size size, (PerdeScene, double, double) out) {
    final k = (_outT / outDuration).clamp(0.0, 1.0);
    // Yavaş başlar, hızlanır: perdeye dalış.
    final e = k * k * (3 - 2 * k);
    final r = PerdePainter.screenRect(size);
    // Dalış noktası: Sâye'nin ekrandaki yeri (yoksa perdenin ortası).
    var anchor = r.center;
    final p = game.player;
    if (p != null && p.isMounted) {
      final g = game.camera.localToGlobal(p.center);
      if (g.x.isFinite && g.y.isFinite) {
        anchor = Offset(
          g.x.clamp(0.0, size.width),
          g.y.clamp(0.0, size.height),
        );
      }
    }
    // Perdenin ortası dalış noktasına kayarken perde ekranı aşacak kadar
    // büyür.
    final fill = math.max(size.width / r.width, size.height / r.height);
    final scale = 1 + (fill * 1.8 - 1) * e;
    final from = Offset.lerp(r.center, anchor, e)!;
    final alpha = math.pow(1 - k, 1.6).toDouble();
    canvas.save();
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = Color.fromRGBO(0, 0, 0, alpha),
    );
    canvas.translate(from.dx, from.dy);
    canvas.scale(scale);
    canvas.translate(-r.center.dx, -r.center.dy);
    PerdePainter.paint(canvas, size, out.$1, out.$2 + _outT, out.$3, 1);
    canvas.restore();
    canvas.restore();
    // Kandilin ışığı perdeden taşar: bir an ılık bir parıltı.
    final glow = math.sin(math.pi * k) * 0.22;
    if (glow > 0.01) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.Gradient.radial(
            anchor,
            size.longestSide * 0.7,
            [
              Color.fromRGBO(255, 214, 150, glow),
              Color.fromRGBO(255, 170, 90, glow * 0.4),
              const Color(0x00000000),
            ],
            const [0, 0.4, 1],
          ),
      );
    }
  }

  /// Satır seslendiriliyor ve altyazı kapalı: yazısı gösterilmez.
  bool _voiced(String text) =>
      !Settings.subtitles && GameAudio.instance.speaks(text);

  /// İpucu şeridinin üst kenarı (yer adının altı; sol üstteki görev satırı
  /// ve ateşböceklerinin altında kalır).
  static double hintTop(double h) => math.max(h * 0.12, 88.0);

  TextPainter _layout(
    String s,
    double fontSize,
    double alpha,
    bool italic,
    double spacing,
    double maxWidth,
    Color color,
    bool shadow, [
    FontWeight weight = FontWeight.w300,
  ]) {
    return TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: color.withValues(alpha: alpha),
          fontSize: fontSize,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          fontWeight: weight,
          letterSpacing: spacing,
          height: 1.4,
          shadows: [
            if (shadow)
              Shadow(
                color: kInk.withValues(alpha: alpha * 0.85),
                offset: const Offset(1.2, 1.5),
              ),
          ],
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
  }

  @override
  void render(Canvas canvas) {
    final size = game.camera.viewport.size;
    final w = size.x;
    final h = size.y;
    final unit = math.min(h, w * 0.6);
    final out = _out;
    if (out != null && !inCinematic) _perdeOut(canvas, Size(w, h), out);

    if (inCinematic) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = kInk.withValues(alpha: _backdrop),
      );
      final line = _lines[_lineIndex];
      final a = _envelope(_lineT, _lineIn, _hold, _lineOut);
      final isEnd = line == line.toUpperCase();
      final scene = _scene;
      if (scene != null) {
        // Perde: satırlar altında, son satır (başlık) perdenin üstüne düşen
        // bir gölge yazı olarak.
        final progress = sceneProgress;
        // Açılışta oyunun adını ateşböcekleri yazar (levha asılmaz).
        final opening = scene == PerdeScene.prologue;
        if (opening) PerdePainter.openingTitle = S.of('gameTitle');
        PerdePainter.paint(
          canvas,
          Size(w, h),
          scene,
          _sceneT,
          progress,
          _backdrop,
        );
        final r = PerdePainter.screenRect(Size(w, h));
        if (isEnd) {
          // Perdenin adı perdeye bir göstermelik olarak konur.
          if (!opening) PerdePainter.gostermelik(canvas, r, line, _sceneT, a);
        } else if (!_voiced(line)) {
          // Ekranda en çok iki satır: uzun satır sesle birlikte cümle
          // cümle akar.
          final end = _lineVoice > 0 ? _lineVoice : _lineIn + _hold;
          _text(
            canvas,
            chunkAt(line, _lineT / end),
            Offset(w / 2, (r.bottom + h) / 2 + r.height * 0.02),
            math.max(15.0, unit * 0.034) * Settings.textScale,
            a,
            italic: true,
            spacing: 0.5,
            // Sağ altta "Atla" düğmesi (ve telefonun çentik payı), solda
            // satır geçme yazısı: satır ikisinin arasında kalır, uzunsa
            // iki satıra bölünür.
            maxWidth: math.max(w * 0.5, math.min(w * 0.8, w - 2 * 170)),
          );
        }
      } else if (isEnd || !_voiced(line)) {
        _text(
          canvas,
          line,
          Offset(w / 2, h / 2),
          unit * (isEnd ? 0.05 : 0.036) * Settings.textScale,
          a,
          italic: !isEnd,
          spacing: isEnd ? 10 : 0.5,
          maxWidth: w * 0.8,
        );
      }
      // Sağ altta "Atla" düğmesi var; satır geçme yolu sol altta, perdenin
      // satırının altında yazar.
      _text(canvas, S.of('skipHint'), Offset(110, h - 12), unit * 0.022, 0.25);
      // Ölçüm göstergesi perdede de: anlatım sesinin durumu görünsün.
      if (game.perfShown && game.perfText.isNotEmpty) {
        _text(
          canvas,
          game.perfText,
          Offset(w / 2, h * 0.035),
          unit * 0.018,
          0.9,
          maxWidth: w * 0.9,
        );
      }
      return;
    }

    if (_title != null) {
      final a = _envelope(_titleT, 1.2, 3.0, 1.8);
      _text(
        canvas,
        _title!,
        Offset(w / 2, h * 0.36),
        unit * 0.07,
        a,
        spacing: 12,
      );
      _text(
        canvas,
        _subtitle,
        Offset(w / 2, h * 0.46),
        unit * 0.032,
        a * 0.8,
        italic: true,
      );
      if (_place.isNotEmpty) {
        _text(
          canvas,
          S.upper(_place),
          Offset(w / 2, h * 0.53),
          unit * 0.02,
          a * 0.55,
          spacing: 4,
        );
      }
    }

    // Efsane kartı: adı büyük, altında kim olduğu, en altta Defter notu.
    final myth = _myth;
    if (myth != null) {
      final a = _envelope(_mythT, 1.0, _mythLen - 2.3, 1.3);
      final k = Settings.textScale;
      final nameSize = math.max(16.0, unit * 0.036) * k;
      final whoSize = math.max(13.0, unit * 0.022) * k;
      final noteSize = math.max(10.0, unit * 0.016) * k;
      // Sabit yeri: ipucu şeridinin altında, ekranın ortasında.
      final top = math.max(h * 0.3, hintTop(h) + 44);
      final nameY = top + nameSize * 0.9;
      final whoY = nameY + nameSize * 0.75 + whoSize * 1.1;
      final noteY = whoY + whoSize * 1.4 + noteSize;
      // Okunurluk: arkada yumuşak, koyu bir şerit (parlak ağacın önünde de).
      if (a > 0) {
        final band = Rect.fromLTRB(0, top - h * 0.03, w, noteY + h * 0.04);
        canvas.drawRect(
          band,
          Paint()
            ..shader = ui.Gradient.linear(
              band.topCenter,
              band.bottomCenter,
              [
                const Color(0x00000000),
                Color.fromRGBO(6, 3, 2, 0.38 * a),
                Color.fromRGBO(6, 3, 2, 0.38 * a),
                const Color(0x00000000),
              ],
              const [0, 0.3, 0.7, 1],
            ),
        );
      }
      _text(
        canvas,
        S.upper(myth.$1),
        Offset(w / 2, nameY),
        nameSize,
        a,
        spacing: 9,
        weight: FontWeight.w400,
      );
      _text(
        canvas,
        myth.$2,
        Offset(w / 2, whoY),
        whoSize,
        a * 0.9,
        italic: true,
        maxWidth: w * 0.7,
        weight: FontWeight.w400,
      );
      _text(
        canvas,
        S.upper(S.of('mythNoted')),
        Offset(w / 2, noteY),
        noteSize,
        a * 0.55,
        spacing: 4,
      );
    }

    // Yer adı: üstte, ince ve geniş aralıklı; başlık varken gösterilmez.
    if (_area != null && _title == null) {
      final a = _envelope(_areaT, 1.0, 2.6, 1.4);
      _text(
        canvas,
        '—  ${_area!}  —',
        Offset(w / 2, h * 0.07),
        math.max(12.0, unit * 0.022) * Settings.textScale,
        a * 0.8,
        italic: true,
        spacing: 2,
      );
    }

    // Seslendirilen fısıltının yazısı gösterilmez (altyazı kapalıyken).
    // Konuşma sürerken gelen uyarı onun yazısının yerine geçer.
    final uyari = _uyari;
    final shownW =
        uyari ?? (_whisper != null && !_voiced(_whisper!) ? _whisper : null);
    if (shownW != null) {
      final a = uyari != null
          ? _envelope(_uyariT, 0.3, _whisperDuration(uyari) - 1.1, 0.8)
          : _envelope(_whisperT, 0.6, _whisperLen - 1.4, 0.8);
      // Hep aynı yerde: en altta ortada (dokunmatikte iki başparmağın
      // arasında); uzun satır yukarı doğru büyür.
      final bottom = h - math.max(14.0, h * 0.045);
      final size = math.max(15.0, unit * 0.032) * Settings.textScale;
      // Okunurluk için alttan yükselen yumuşak, koyu bir şerit.
      if (a > 0) {
        final band = Rect.fromLTRB(0, h * 0.66, w, h);
        canvas.drawRect(
          band,
          Paint()
            ..shader = ui.Gradient.linear(band.topCenter, band.bottomCenter, [
              const Color(0x00050302),
              const Color(0xFF050302).withValues(alpha: 0.7 * a),
            ]),
        );
      }
      _text(
        canvas,
        shownW,
        Offset(w / 2, bottom),
        size,
        a,
        italic: true,
        maxWidth: w * 0.64,
        weight: FontWeight.w400,
        anchor: 1,
      );
    }

    // Yer bilgisi: Sâye bekleyince altta, fısıltının yerinde; adı altın,
    // altında kısa metin.
    if (_yer case (final String ad, final String metin)
        when _yerA > 0 && shownW == null) {
      final a = _yerA;
      final bottom = h - math.max(14.0, h * 0.045);
      final size = math.max(14.0, unit * 0.028) * Settings.textScale;
      final band = Rect.fromLTRB(0, h * 0.62, w, h);
      canvas.drawRect(
        band,
        Paint()
          ..shader = ui.Gradient.linear(band.topCenter, band.bottomCenter, [
            const Color(0x00050302),
            const Color(0xFF050302).withValues(alpha: 0.78 * a),
          ]),
      );
      final satir = _yukseklik(metin, size, w * 0.66);
      _text(
        canvas,
        metin,
        Offset(w / 2, bottom),
        size,
        a * 0.95,
        maxWidth: w * 0.66,
        weight: FontWeight.w400,
        anchor: 1,
      );
      _text(
        canvas,
        S.upper(ad),
        Offset(w / 2, bottom - satir - size * 0.7),
        size * 0.92,
        a,
        spacing: 3,
        maxWidth: w * 0.8,
        color: const Color(0xFFFFD79A),
        weight: FontWeight.w500,
        anchor: 1,
      );
    }

    if (game.perfShown && game.perfText.isNotEmpty) {
      _text(
        canvas,
        game.perfText,
        Offset(w / 2, h * 0.035),
        unit * 0.018,
        0.9,
        maxWidth: w * 0.9,
      );
    }

    if (game.menuMode.value) return;

    // Karabasan yaklaşınca ekranın onun geldiği yanı kararır, ışık kenarları
    // daralır (mesafeye bağlı gerilim).
    for (final k in game.world.children.whereType<Karabasan>()) {
      final m = k.menace;
      if (m <= 0.01 || !k.awake) continue;
      final left = k.position.x < (game.player?.center.x ?? 0);
      final band = Rect.fromLTWH(
        left ? 0 : w * (1 - 0.45 * m),
        0,
        w * 0.45 * m,
        h,
      );
      canvas.drawRect(
        band,
        Paint()
          ..shader = ui.Gradient.linear(
            left ? band.centerLeft : band.centerRight,
            left ? band.centerRight : band.centerLeft,
            [Color.fromRGBO(2, 1, 1, 0.75 * m), const Color(0x00020101)],
          ),
      );
      // Üst ve alt kenar da daralır.
      for (final top in [true, false]) {
        final r = Rect.fromLTWH(
          0,
          top ? 0 : h * (1 - 0.12 * m),
          w,
          h * 0.12 * m,
        );
        canvas.drawRect(
          r,
          Paint()
            ..shader = ui.Gradient.linear(
              top ? r.topCenter : r.bottomCenter,
              top ? r.bottomCenter : r.topCenter,
              [Color.fromRGBO(2, 1, 1, 0.5 * m), const Color(0x00020101)],
            ),
        );
      }
    }

    // Görev satırı: çok adımlı düzenekte o anki adım (sol üstte, kalıcı).
    final goal = objective;
    if (goal != null && !inCinematic) _objectiveLine(canvas, goal, unit);

    // Öğretmenin kartı (ilk bölüm).
    if (!inCinematic) {
      for (final o in game.world.children.whereType<LessonSigns>()) {
        o.kartiCiz(canvas, w, h);
      }
    }

    if (_hint != null && !inCinematic) {
      final a = _envelope(_hintT, 0.3, _hintDuration(_hint!) - 0.9, 0.6);
      _prompt(canvas, _hint!, w, h, unit, a);
    }

    // Kavanozdaki ateşböcekleri: sol üstte küçük ışıklar.
    final hudAlpha = 0.35 + 0.65 * (1 - (_fireflyT / 2.5).clamp(0.0, 1.0));
    for (var i = 0; i < GolgeGame.maxFireflies; i++) {
      final lit = i < game.fireflies;
      final c = Offset(34 + i * 18, 36);
      if (lit) {
        glowDot(canvas, c, 12, const Color(0xFFFFC46B), 0.4 * hudAlpha);
      }
      canvas.drawCircle(
        c,
        lit ? 3.2 : 2.4,
        Paint()
          ..color = (lit ? const Color(0xFFFFE8B8) : kText).withValues(
            alpha: lit ? hudAlpha : 0.18,
          ),
      );
    }

    // Gölge hakları: ateşböceklerinin yanında küçük gölge tasvirleri (yalnız
    // en az bir hak kazanıldıysa ya da az önce değiştiyse).
    if (game.shadowCharges > 0 || _shadowT < 2.5) {
      final sa = 0.35 + 0.65 * (1 - (_shadowT / 2.5).clamp(0.0, 1.0));
      for (var i = 0; i < GolgeGame.maxShadowCharges; i++) {
        final has = i < game.shadowCharges;
        final base = Offset(34 + GolgeGame.maxFireflies * 18 + 10 + i * 16, 42);
        _shadowIcon(canvas, base, has ? sa : 0.18, glow: has);
      }
    }

    // Bölümün işi: yapılanlar dolu, kalanlar boş baklava; biri yapılınca
    // parlar.
    if (game.amacIlerleme case (final int n, final int t)) {
      if (n != _amacN) {
        if (_amacN >= 0 && n > _amacN) _amacT = 0;
        _amacN = n;
      }
      final parla = 1 - (_amacT / 2.5).clamp(0.0, 1.0);
      final x0 = 34.0 + GolgeGame.maxFireflies * 18 + 52;
      for (var i = 0; i < t && t <= 9; i++) {
        final c = Offset(x0 + i * 19, 36);
        final dolu = i < n;
        final r = 5.4 + (i == n - 1 ? 4 * parla : 0);
        final p = Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r * 0.8, c.dy)
          ..lineTo(c.dx, c.dy + r)
          ..lineTo(c.dx - r * 0.8, c.dy)
          ..close();
        if (dolu) {
          glowDot(
            canvas,
            c,
            13 + 12 * parla,
            const Color(0xFFFFC46B),
            0.3 + 0.4 * parla,
          );
        }
        canvas.drawPath(
          p,
          Paint()
            ..style = dolu ? PaintingStyle.fill : PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = const Color(0xFFFFD79A)
                .withValues(alpha: dolu ? 0.9 : 0.42),
        );
      }
    }

    if (_counterT < 4.5 && game.memoryCount > 0) {
      final a = _envelope(_counterT, 0.4, 3.0, 1.1);
      _text(
        canvas,
        '${S.of('memoryCounter')}  ${game.memoryCount} / ${game.memoryTotal}',
        Offset(w - 100, 40),
        unit * 0.024,
        a,
        spacing: 2,
      );
    }
  }
}

/// Az önce ekrana gelen bir yazının türü.
enum RecentKind { title, place, story, hint, legend, solution }

class RecentLine {
  const RecentLine(this.kind, this.text);
  final RecentKind kind;
  final String text;
}
