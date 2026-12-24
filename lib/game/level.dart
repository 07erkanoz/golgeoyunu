import 'dart:math' as math;
import 'dart:ui' show Offset, Path, Rect;

import 'package:flame/components.dart';

import 'levels.dart';

const double kTile = 32;

/// Bir bölüm haritasının çözümlenmiş hâli: hücre sorguları ve özel noktalar.
///
/// Harita gösterimi (haritalar lib/game/maps.dart içindedir):
/// - Zemin: `#` kaya, `=` tahta, `|` tırmanılan zincir/sarmaşık, `^` diken,
///   `w` su, `~` ve `I` saklanılan gölge, `r` rüzgâr akımı, `D` damla.
/// - Oyuncu ve yol: `P` başlangıç, `E` çıkış, `K` kontrol noktası, `B` Hüdhüd
///   konakları, `1`-`9` ve `(` `)` `[` `]` `{` `}` (10-15) fısıltılar,
///   `M` hatıralar.
/// - Canlılar: `G` Kandilci, `g` Gözcü, `b` yarasalar, `k` karga, `z`/`Z`
///   Karabasan kovalamacasının başı/sonu, `e` karanlıkta beliren gözler.
/// - Düzenekler: `C` sandık, `L` kol, `H` kapı, `A`/`Y` terazi kefeleri,
///   `R`/`V` yatay/dikey kayan kaya, `O` çöken kaya, `F` ateşböcekleri,
///   `W` Hezarfen'in kanatları.
/// - Efsaneler: `U` Medusa başı, `_` sal (suyun üstünde, 3 kare), `!`
///   alevli baca, `N` fener balonu, `T` Simurg tüyü, `s` tüy sunağı,
///   `@` Perseus'un kalkanı (mağarada: Derinkuyu'nun sürgü taşı), `"` peri
///   halkası (göğe fırlatır).
/// - Dağ: `i` düşen buz sarkıtı, `c` rüzgârda çalan çan, `&` manastır
///   kalıntısı (sol alt köşe, süs).
/// - Buz: `-` (katı kaya gibi, üstü kaygan), `/` ince buz (çatlar, kırılır).
/// - Karlı bölümlerde `b` yarasa değil kurttur.
/// - Tufan: `o` (Sâye gelince en yakın hazne durmadan yükselmeye başlar).
/// - Konya: `a` semâzen (önden geçerken eteğinde saklanılır), `d` dönen
///   avize (göbeği; kollarında mum tablaları), `0` Kandilcilerin büyük
///   feneri (damları tarar), `z`/`Z` ışık selinin başı ve bittiği yükseklik.
/// - Gemi hayvanları: `a` oyma hayvan sandığı, `d` eşinin gölgesi (kaide);
///   ilerleyiş sırasıyla eşleşir (ilk `a` ilk `d` ile).
/// - İp: dikey `S` dizisi (üst hücre bağlantı noktası, uzunluğu dizi kadar).
/// - Yer adı: `p` (bölümün `areas` listesinden, ilerleyiş sırasıyla).
/// - Nemrut: `*` yıldız taşı (soldan sağa sırayla), `+` Aslan Horoskobu
///   kabartması, `%` gevşek kaya, `?` oturan taş tanrı, `;` düşmüş dev baş,
///   `:` kartal, `,` aslan heykeli, backtick taş dev Nemrud.
/// - Kayak bölümlerinde (`skiSurface`): `%` kaya, `=` kütük çit, `z`/`Z`
///   çığın başı/sonu.
/// - Sağanak: `<` sol üst ve `>` sağ alt köşe (kanatlar ıslanır, süzülünmez).
/// - Ötüken (orman): `c` ışık huzmesi, `a` Ak Geyik, `d` geyik kökü.
/// - Bölgeler: `x` sol üst ve `X` sağ alt köşeleriyle karanlık bölge (ışığı
///   yer, ateşböcekleri birer birer söner).
/// - Bulmacalar: `l` ışık tahtası, `n` gölge tahtası, `u` çürük tahta,
///   `q`/`Q` su haznesinin köşeleri, `f` yüzen tahta (başlangıç su seviyesi),
///   `v` boşaltan ve `y` dolduran vana, `j` güneş huzmesi (aşağı iner),
///   `m` ayna `/`, `h` ayna `\`, `t` ışık kilidi, `J` dev perde (sol alt).
class Level {
  Level(this.def) {
    _parse();
  }

  final LevelDef def;
  late final int width;
  late final int height;
  late final List<List<String>> _cells;

  Vector2 playerStart = Vector2.zero();
  Vector2 exitCell = Vector2.zero();

  /// Uyarısı ilk karşılaşmada söylenen tehlikelerin yerleri (işaret →
  /// hücreler; bkz. anlatim_plani.dart, dangerWhispers).
  final dangerCells = <String, List<Vector2>>{};
  static const _dangerMarks = {'O', 'k', 'b', 'u', 'N', '/'};

  final guardCells = <Vector2>[];
  final birdCells = <Vector2>[];
  final memoryCells = <Vector2>[];
  final checkpointCells = <Vector2>[];
  final crateCells = <Vector2>[];
  final fireflyCells = <Vector2>[];
  final movingCells = <(Vector2, bool)>[];
  final crumbleCells = <Vector2>[];
  final liftA = <Vector2>[];
  final liftB = <Vector2>[];
  final batCells = <Vector2>[];
  final crowCells = <Vector2>[];
  final watcherCells = <Vector2>[];
  final wingsCells = <Vector2>[];

  /// Erlik'in katı: hapsedilmiş kut kafesleri (`a`).
  final kutCells = <Vector2>[];

  /// Ötüken: yaprak arasından düşen ışık huzmelerinin yere değdiği hücreler
  /// (`c`), Ak Geyik (`a`) ve geyik kökleri (`d`).
  final gladeBeamCells = <Vector2>[];
  final deerCells = <Vector2>[];
  final deerPlateCells = <Vector2>[];

  /// Göğün katları: yada taşları (`c`).
  final yadaCells = <Vector2>[];

  /// Ergenekon: demir damarları (`d` dikey dizisi: sütun, üst, alt).
  final ironVeins = <(int, int, int)>[];
  double? chaseStart;
  double? chaseEnd;

  /// Kovalamacanın bittiği hücrenin yüksekliği (Konya'da ışık seli bunun
  /// üstüne çıkılınca durur).
  double? chaseTop;
  final leverCells = <Vector2>[];
  final glimpseCells = <Vector2>[];

  /// Yatay tahta dizileri: (sütun, satır, uzunluk).
  final glowRuns = <(int, int, int)>[];
  final shadeRuns = <(int, int, int)>[];
  final rottenRuns = <(int, int, int)>[];
  final basins = <Rect>[];
  final _basinStarts = <Vector2>[];
  final floatCells = <Vector2>[];
  final drainValves = <Vector2>[];
  final fillValves = <Vector2>[];
  final beamCells = <Vector2>[];
  final mirrorCells = <(Vector2, bool)>[];
  final lockCells = <Vector2>[];
  final perdeCells = <Vector2>[];

  /// Kavanoz ışığını bekleyen göz taşları (`$`): yakınındaki dev perde
  /// "Sarnıcın iki yüzü" bulmacasıdır (ipi perdenin solunda kendiliğinden).
  final eyeStoneCells = <Vector2>[];

  final starCells = <Vector2>[];
  final reliefCells = <Vector2>[];
  final boulderCells = <Vector2>[];
  final statueCells = <(Vector2, int)>[];
  final giantCells = <Vector2>[];
  final medusaCells = <Vector2>[];
  final shieldCells = <Vector2>[];
  final ringCells = <Vector2>[];
  final raftCells = <Vector2>[];
  final ventCells = <Vector2>[];
  final balloonCells = <Vector2>[];
  final featherCells = <Vector2>[];
  final altarCells = <Vector2>[];
  final icicleCells = <Vector2>[];
  final thinIceCells = <Vector2>[];

  /// Kayak bölümü: kayalar (sütun) ve kütük çitler (sütun, satır, uzunluk).
  final skiRocks = <int>[];
  final skiRails = <(int, int, int)>[];
  final bellCells = <Vector2>[];
  final ruinCells = <Vector2>[];
  final _ice = <int>{};
  final floodCells = <Vector2>[];
  final animalCells = <Vector2>[];
  final pedestalCells = <Vector2>[];

  /// Konya: semâzenler, semâhanenin dönen avizeleri, Kandilcilerin büyük
  /// fenerleri.
  final semazenCells = <Vector2>[];
  final chandelierCells = <Vector2>[];
  final lampCells = <Vector2>[];

  /// Hücre buz mu (kaygan zemin)?
  bool isIce(int c, int r) => _ice.contains(r * 100000 + c);

  /// Sallanılan ipler: (sütun, üst satır, uzunluk).
  final ropes = <(int, int, int)>[];

  /// Yer adı işaretleri, ilerleyiş sırasıyla.
  final placeCells = <Vector2>[];

  /// Sağanak bölgeleri: içinde kanatlar ıslanır.
  final rainZones = <Rect>[];
  final _rainStarts = <Vector2>[];

  bool inRain(Vector2 p) => rainZones.any((z) => z.contains(Offset(p.x, p.y)));

  /// Karanlık bölgeler (dünya koordinatında dikdörtgenler).
  final darkZones = <Rect>[];
  final _darkStarts = <Vector2>[];

  /// Dikey `H` dizileri: her biri bir kapı (sütun, üst satır, alt satır).
  final gates = <(int, int, int)>[];
  final triggers = <(int, Vector2)>[];

  double get pixelWidth => width * kTile;
  double get pixelHeight => height * kTile;

  /// Oyuncunun önünde çizilen sütunlar ve direkler (`I`): tavandan tabana
  /// kapladıkları alan. Işık bunların önüne düşmez.
  late final List<Rect> frontColumns = () {
    final out = <Rect>[];
    for (var c = 0; c < width; c++) {
      for (var r = 0; r < height; r++) {
        if (cell(c, r) != 'I' || (r > 0 && cell(c, r - 1) == 'I')) continue;
        var top = r;
        while (top > 0 && !solid(c, top - 1)) {
          top--;
        }
        var bottom = r;
        while (bottom < height && !solid(c, bottom) && cell(c, bottom) != 'w') {
          bottom++;
        }
        final cx = c * kTile + kTile / 2;
        // Nemrut'ta sütun değil, yerden yükselen bir dikili taştır.
        final topY = def.theme == LevelTheme.nemrut
            ? math.max(top * kTile, bottom * kTile - 3.6 * kTile)
            : top * kTile;
        out.add(Rect.fromLTRB(cx - 12, topY, cx + 12, bottom * kTile));
      }
    }
    return out;
  }();

  /// Haritanın satırları: kayak bölümünde işaretlerden kurulur.
  /// Dünyadaki nokta kapalı bir mekânın içinde mi.
  bool icMekanda(double x, double y) =>
      icKaro((x / kTile).floor(), (y / kTile).floor());

  /// Karo kapalı bir mekânın içinde mi (kar yağmaz, buz sarkmaz).
  bool icKaro(int c, int r) =>
      def.icMekan.any((m) => c >= m.$2 && c <= m.$4 && r >= m.$3 && r <= m.$5);

  late final List<String> _rows = _buildRows(def);

  static List<String> _buildRows(LevelDef def) {
    final marks = def.skiMarks;
    final ys = def.skiSurface;
    if (marks == null || ys == null) {
      final ek = def.gizlilik.hucreler.toList();
      if (ek.isEmpty) return def.map;
      final en = def.map.map((r) => r.length).reduce(math.max);
      final g = [for (final r in def.map) r.padRight(en, '.').split('')];
      for (final (c, r, ch) in ek) {
        if (g[r][c] == '.') g[r][c] = ch;
      }
      return [for (final row in g) row.join()];
    }
    final w = ys.length;
    final hgt = ys.reduce(math.max).floor() + 12;
    final g = List.generate(hgt, (_) => List.filled(w, '.'));
    for (final (c, r, ch) in marks) {
      if (r >= 0 && r < hgt && c >= 0 && c < w) g[r][c] = ch;
    }
    return [for (final row in g) row.join()];
  }

  void _parse() {
    height = _rows.length;
    width = _rows.map((r) => r.length).reduce(math.max);
    _cells = [];
    for (var r = 0; r < height; r++) {
      final row = _rows[r].padRight(width, '.').split('');
      for (var c = 0; c < width; c++) {
        final ch = row[c];
        final cell = Vector2(c * kTile, r * kTile);
        if (_dangerMarks.contains(ch)) (dangerCells[ch] ??= []).add(cell);
        switch (ch) {
          case 'P':
            playerStart = cell;
          case 'E':
            exitCell = cell;
          case 'G':
            guardCells.add(cell);
          case 'B':
            birdCells.add(cell);
          case 'M':
            memoryCells.add(cell);
          case 'K':
            checkpointCells.add(cell);
          case 'C':
            crateCells.add(cell);
          case 'F':
            fireflyCells.add(cell);
          case 'R':
            movingCells.add((cell, false));
          case 'V':
            movingCells.add((cell, true));
          case 'O':
            crumbleCells.add(cell);
          case 'A':
            liftA.add(cell);
          case 'Y':
            liftB.add(cell);
          case 'b':
            batCells.add(cell);
          case 'k':
            crowCells.add(cell);
          case 'g':
            watcherCells.add(cell);
          case 'W':
            wingsCells.add(cell);
          case 'z':
            chaseStart = cell.x;
          case 'Z':
            chaseEnd = cell.x;
            chaseTop = cell.y;
          case 'L':
            leverCells.add(cell);
          case 'e':
            glimpseCells.add(cell);
          case 'l' || 'n' || 'u':
            // Bir dizinin ilk hücresinde tüm diziyi kaydet.
            final line = _rows[r].padRight(width, '.');
            if (c > 0 && line[c - 1] == ch) {
              if (ch == 'u') continue;
            } else {
              var len = 1;
              while (c + len < width && line[c + len] == ch) {
                len++;
              }
              (ch == 'l'
                      ? glowRuns
                      : ch == 'n'
                      ? shadeRuns
                      : rottenRuns)
                  .add((c, r, len));
              // Çürük tahta Kandilci'nin yürüyebileceği hücredir: kalır.
              if (ch == 'u') continue;
            }
          case 'q':
            _basinStarts.add(cell);
          case 'Q':
            if (_basinStarts.isNotEmpty) {
              final a = _basinStarts.removeAt(0);
              basins.add(
                Rect.fromLTRB(a.x, a.y, cell.x + kTile, cell.y + kTile),
              );
            }
          case 'f':
            floatCells.add(cell);
          case 'v':
            drainValves.add(cell);
          case 'y':
            fillValves.add(cell);
          case 'j':
            beamCells.add(cell);
          case 'm':
            mirrorCells.add((cell, true));
          case 'h':
            mirrorCells.add((cell, false));
          case 't':
            lockCells.add(cell);
          case 'J':
            perdeCells.add(cell);
          case r'$':
            eyeStoneCells.add(cell);
          case 'p':
            placeCells.add(cell);
          case '*':
            starCells.add(cell);
          case '+':
            reliefCells.add(cell);
          case '%' when def.skiSurface != null:
            skiRocks.add(c);
          case '%':
            boulderCells.add(cell);
          case '=' when def.skiSurface != null:
            final line = _rows[r].padRight(width, '.');
            if (c == 0 || line[c - 1] != '=') {
              var len = 1;
              while (c + len < width && line[c + len] == '=') {
                len++;
              }
              skiRails.add((c, r, len));
            }
          case '?':
            statueCells.add((cell, 0));
          case ';':
            statueCells.add((cell, 2));
          case ':':
            statueCells.add((cell, 3));
          case ',':
            statueCells.add((cell, 4));
          case '`':
            giantCells.add(cell);
          case 'U':
            medusaCells.add(cell);
          case '@':
            shieldCells.add(cell);
          case '"':
            ringCells.add(cell);
          case '_':
            raftCells.add(cell);
          case '!':
            ventCells.add(cell);
          case 'N':
            balloonCells.add(cell);
          case 'T':
            featherCells.add(cell);
          case 's':
            altarCells.add(cell);
          case 'i':
            icicleCells.add(cell);
          case '/':
            thinIceCells.add(cell);
          case 'c' when def.theme == LevelTheme.heavens:
            yadaCells.add(cell);
          case 'c' when def.theme == LevelTheme.forest:
            gladeBeamCells.add(cell);
          case 'c':
            bellCells.add(cell);
          case '&':
            ruinCells.add(cell);
          case '-':
            _ice.add(r * 100000 + c);
            row[c] = '#';
            continue;
          case 'o':
            floodCells.add(cell);
          case 'a' when def.theme == LevelTheme.konya:
            semazenCells.add(cell);
          case 'a' when def.theme == LevelTheme.underworld:
            kutCells.add(cell);
          case 'a' when def.theme == LevelTheme.forest:
            deerCells.add(cell);
          case 'd' when def.theme == LevelTheme.forest:
            deerPlateCells.add(cell);
          case 'd' when def.theme == LevelTheme.ergenekon:
            // Demir damarı: üst üste hücreler tek damar.
            if (r == 0 || _rows[r - 1].padRight(width, '.')[c] != 'd') {
              var end = r;
              while (end + 1 < height &&
                  _rows[end + 1].padRight(width, '.')[c] == 'd') {
                end++;
              }
              ironVeins.add((c, r, end));
            }
          case 'd' when def.theme == LevelTheme.konya:
            chandelierCells.add(cell);
          case '0':
            lampCells.add(cell);
          case 'a':
            animalCells.add(cell);
          case 'd':
            pedestalCells.add(cell);
          case 'S':
            if (r == 0 || _rows[r - 1].padRight(width, '.')[c] != 'S') {
              var end = r;
              while (end + 1 < height &&
                  _rows[end + 1].padRight(width, '.')[c] == 'S') {
                end++;
              }
              ropes.add((c, r, end - r + 1));
            }
          case '<':
            _rainStarts.add(cell);
          case '>':
            if (_rainStarts.isNotEmpty) {
              final a = _rainStarts.removeAt(0);
              rainZones.add(
                Rect.fromLTRB(a.x, a.y, cell.x + kTile, cell.y + kTile),
              );
            }
          case 'x':
            _darkStarts.add(cell);
          case 'X':
            if (_darkStarts.isNotEmpty) {
              final a = _darkStarts.removeAt(0);
              darkZones.add(
                Rect.fromLTRB(a.x, a.y, cell.x + kTile, cell.y + kTile),
              );
            }
          case 'H':
            if (r == 0 || _rows[r - 1].padRight(width, '.')[c] != 'H') {
              var end = r;
              while (end + 1 < height &&
                  _rows[end + 1].padRight(width, '.')[c] == 'H') {
                end++;
              }
              gates.add((c, r, end));
            }
          case '(' || ')' || '[' || ']' || '{' || '}':
            triggers.add((9 + '()[]{}'.indexOf(ch), cell));
          default:
            final n = int.tryParse(ch);
            if (n == null) continue;
            triggers.add((n - 1, cell));
        }
        row[c] = '.';
      }
      _cells.add(row);
    }
    placeCells.sort((a, b) => progressOf(a).compareTo(progressOf(b)));
    animalCells.sort((a, b) => progressOf(a).compareTo(progressOf(b)));
    starCells.sort((a, b) => progressOf(a).compareTo(progressOf(b)));
    pedestalCells.sort((a, b) => progressOf(a).compareTo(progressOf(b)));
  }

  /// Harita dışı: yanlar katı duvar, üst ve alt boşluk.
  String cell(int c, int r) {
    if (c < 0 || c >= width) return '#';
    if (r < 0 || r >= height) return '.';
    return _cells[r][c];
  }

  bool solid(int c, int r) => cell(c, r) == '#';

  /// Bütün hava kapakları açıldı mı (Derinkuyu; bkz. NefesKapagi).
  bool breathOpen = false;

  /// Bu noktada yukarı esen akım var mı: tıkalı kuyuda rüzgâr esmez.
  bool windAt(double x, double y) => cellAt(x, y) == 'r' && !breathBlocked(x);

  bool breathBlocked(double x) {
    final k = def.breathShaft;
    return k != null &&
        !breathOpen &&
        x >= k.$1 * kTile &&
        x < (k.$2 + 1) * kTile;
  }

  /// Bir hücreyi boşaltır (çöken tahta).
  void clearCell(int c, int r) {
    if (c < 0 || c >= width || r < 0 || r >= height) return;
    _cells[r][c] = '.';
  }

  /// Bu nokta bir gölge yarığında mı (gölge geçer, Sâye geçemez).
  bool shadowCrackAt(double x, double y) {
    final c = (x / kTile).floor(), r = (y / kTile).floor();
    return def.shadowCracks.any((k) => k.$1 == c && r >= k.$2 && r <= k.$3);
  }

  /// Bu nokta bir gölge köprüsünün zemin satırında mı (gölge boşlukta
  /// yürür).
  bool shadowBridgeAt(double x, double y) {
    final c = (x / kTile).floor(), r = (y / kTile).floor();
    return def.shadowBridges.any((k) => r == k.$3 && c >= k.$1 && c <= k.$2);
  }

  /// Nokta bir karanlık bölgenin içinde mi?
  bool inDarkZone(Vector2 p) =>
      darkZones.any((z) => z.contains(Offset(p.x, p.y)));

  /// Ak Ana'nın Denizi: suyun yüzeyi (dünya y; denizsiz bölümde null).
  double? get seaTop =>
      def.seaSurface == null ? null : def.seaSurface! * kTile.toDouble();

  /// Hava cepleri (dünya dikdörtgenleri).
  late final List<Rect> airRects = [
    for (final (c0, r0, c1, r1) in def.airPockets)
      Rect.fromLTRB(
        c0 * kTile.toDouble(),
        r0 * kTile.toDouble(),
        (c1 + 1) * kTile.toDouble(),
        (r1 + 1) * kTile.toDouble(),
      ),
  ];

  /// Noktanın hemen üstündeki su yüzü (en çok [reach] yukarıda; üstü
  /// havaysa, kaya değilse): açık denizin ya da bir hava cebinin dibi.
  double? surfaceAbove(double x, double y, {double reach = 1.2 * kTile}) {
    final top = seaTop;
    if (top == null) return null;
    double? best;
    void consider(double line) {
      if (y < line || y - line > reach) return;
      if (solid((x / kTile).floor(), ((line - 4) / kTile).floor())) return;
      if (best == null || line > best!) best = line;
    }

    consider(top);
    for (final a in airRects) {
      if (x >= a.left && x <= a.right) consider(a.bottom);
    }
    return best;
  }

  /// Nokta suyun içinde mi (yüzeyin altında ve hava cebinde değil).
  bool inWater(double x, double y) {
    final top = seaTop;
    if (top == null || y < top) return false;
    for (final a in airRects) {
      if (a.contains(Offset(x, y))) return false;
    }
    return true;
  }

  /// Bölümde ne kadar ilerlendiği: yatay bölümlerde x, dikey (tırmanma)
  /// bölümlerinde yükseklik.
  bool get vertical => height > width;
  double progressOf(Vector2 p) => vertical ? pixelHeight - p.y : p.x;

  String cellAt(double x, double y) =>
      cell((x / kTile).floor(), (y / kTile).floor());

  bool rectHits(
    double left,
    double top,
    double right,
    double bottom,
    bool Function(String) test,
  ) {
    final c0 = (left / kTile).floor();
    final c1 = ((right - 0.01) / kTile).floor();
    final r0 = (top / kTile).floor();
    final r1 = ((bottom - 0.01) / kTile).floor();
    for (var r = r0; r <= r1; r++) {
      for (var c = c0; c <= c1; c++) {
        if (test(cell(c, r))) return true;
      }
    }
    return false;
  }

  bool rectSolid(double left, double top, double right, double bottom) =>
      rectHits(left, top, right, bottom, (ch) => ch == '#');

  /// Işığın kayada kesildiği görünür bölge: [c] çevresinde [radius] içinde.
  /// Hiçbir ışın kayaya değmiyorsa null (düz daire yeter). Işınlar düzenli
  /// aralıkla ve her kaya köşesinin iki yanından geçer: ışık kaydıkça gölge
  /// kenarı basamak basamak atlamaz.
  Path? visibility(Offset c, double radius) {
    // Kayanın yüzü de aydınlansın diye ışık biraz içeri girer.
    const bite = 3.0;
    const n = 48;
    final c0 = ((c.dx - radius) / kTile).floor();
    final c1 = ((c.dx + radius) / kTile).ceil();
    final r0 = ((c.dy - radius) / kTile).floor();
    final r1 = ((c.dy + radius) / kTile).ceil();
    var any = false;
    final angles = <double>[
      for (var i = 0; i < n; i++) (2 * i / n - 1) * math.pi,
    ];
    for (var r = r0; r <= r1; r++) {
      for (var k = c0; k <= c1; k++) {
        final a = solid(k - 1, r - 1), b = solid(k, r - 1);
        final d = solid(k - 1, r), e = solid(k, r);
        any = any || a || b || d || e;
        // Düz yüz ya da boşluk: köşe değil.
        if ((a == b && d == e) || (a == d && b == e)) continue;
        final x = k * kTile - c.dx, y = r * kTile - c.dy;
        if (x * x + y * y > radius * radius) continue;
        final t = math.atan2(y, x);
        angles
          ..add(t - 1e-4)
          ..add(t + 1e-4);
      }
    }
    if (!any) return null;
    angles.sort();
    var blocked = false;
    final pts = <Offset>[];
    for (final a in angles) {
      final dx = math.cos(a), dy = math.sin(a);
      final d = rayToRock(c, dx, dy, radius);
      if (d < radius) blocked = true;
      final r = math.min(radius, d + bite);
      pts.add(Offset(c.dx + dx * r, c.dy + dy * r));
    }
    return blocked ? (Path()..addPolygon(pts, true)) : null;
  }

  /// [c]'den ([dx], [dy]) birim yönünde ilk kaya yüzüne uzaklık; [reach]
  /// içinde kaya yoksa [reach]. Hücre hücre ilerler: sonuç tamdır, ışık
  /// kaydıkça basamak basamak atlamaz.
  double rayToRock(Offset c, double dx, double dy, double reach) {
    var col = (c.dx / kTile).floor(), row = (c.dy / kTile).floor();
    if (solid(col, row)) return 0;
    final sc = dx > 0 ? 1 : -1, sr = dy > 0 ? 1 : -1;
    final stepX = dx.abs() < 1e-9 ? double.infinity : kTile / dx.abs();
    final stepY = dy.abs() < 1e-9 ? double.infinity : kTile / dy.abs();
    var nextX = stepX.isInfinite
        ? stepX
        : ((dx > 0 ? (col + 1) * kTile - c.dx : c.dx - col * kTile)) / dx.abs();
    var nextY = stepY.isInfinite
        ? stepY
        : ((dy > 0 ? (row + 1) * kTile - c.dy : c.dy - row * kTile)) / dy.abs();
    while (true) {
      final d = math.min(nextX, nextY);
      if (d >= reach) return reach;
      if (nextX < nextY) {
        col += sc;
        nextX += stepX;
      } else {
        row += sr;
        nextY += stepY;
      }
      if (solid(col, row)) return d;
    }
  }

  /// Fener huzmesinin kayada kesilmiş şekilleri: [at]'ten [facing] yönüne
  /// [range] uzağa, uçta yanlara [spreads] kadar açılır (en genişi başta).
  /// Işınlar düzenli aralıkla ve ayrıca her kaya köşesinin iki yanından
  /// geçer: gölgenin kenarı köşeye tam oturur, kırık kırık görünmez.
  List<Path> lanternBeams(
    Offset at,
    int facing,
    double range,
    List<double> spreads,
  ) {
    if (spreads.isEmpty) return const [];
    // Kayanın yüzü de aydınlansın diye ışık biraz içeri girer.
    const bite = 4.0;
    Offset end(double a) {
      final ca = math.cos(a), sa = math.sin(a);
      final reach = range / ca;
      final d = rayToRock(at, ca * facing, sa, reach);
      final r = math.min(reach, d + bite);
      return Offset(at.dx + ca * facing * r, at.dy + sa * r);
    }

    final widest = math.atan2(spreads.first, range);
    const n = 14;
    final angles = <double>[
      for (var i = 1; i < n; i++) widest * (2 * i / n - 1),
    ];
    final far = at.dx + facing * range;
    final c0 = (math.min(at.dx, far) / kTile).floor();
    final c1 = (math.max(at.dx, far) / kTile).ceil();
    final r0 = ((at.dy - spreads.first) / kTile).floor();
    final r1 = ((at.dy + spreads.first) / kTile).ceil();
    for (var r = r0; r <= r1; r++) {
      for (var c = c0; c <= c1; c++) {
        final a = solid(c - 1, r - 1), b = solid(c, r - 1);
        final d = solid(c - 1, r), e = solid(c, r);
        // Düz yüz ya da boşluk: köşe değil.
        if ((a == b && d == e) || (a == d && b == e)) continue;
        final x = (c * kTile - at.dx) * facing;
        if (x <= 0) continue;
        final t = math.atan2(r * kTile - at.dy, x);
        if (t.abs() >= widest) continue;
        angles
          ..add(t - 1e-4)
          ..add(t + 1e-4);
      }
    }
    angles.sort();
    final ends = [for (final a in angles) end(a)];
    return [
      for (final s in spreads)
        () {
          final w = math.atan2(s, range);
          return Path()..addPolygon([
            at.translate(0, -3),
            end(-w),
            for (var i = 0; i < angles.length; i++)
              if (angles[i].abs() < w) ends[i],
            end(w),
            at.translate(0, 3),
          ], true);
        }(),
    ];
  }

  bool lineOfSight(Vector2 a, Vector2 b) {
    // Her karede çok sık sorulur: geçici nesne üretmeden hesaplanır.
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    final steps = math.max(1, (math.sqrt(dx * dx + dy * dy) / 8).ceil());
    for (var i = 1; i < steps; i++) {
      final k = i / steps;
      if (cellAt(a.x + dx * k, a.y + dy * k) == '#') return false;
    }
    return true;
  }

  /// Hücreye yerleşen bir karakterin sol-üst konumu (ayakları zeminde).
  static Vector2 standOn(Vector2 cell, double w, double h) =>
      Vector2(cell.x + (kTile - w) / 2, cell.y + kTile - h);
}
