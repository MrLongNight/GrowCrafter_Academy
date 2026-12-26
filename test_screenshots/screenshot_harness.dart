import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Execution mode for Stage A screenshot runs.
///
/// - `capture`: writes PNGs into `build/screenshots/<viewport>/<id>.png`.
/// - `golden_verify`: compares rendered PNGs against `test_screenshots/goldens/`
///   using [TolerantGoldenFileComparator].
/// - `golden_update`: updates reference goldens in `test_screenshots/goldens/`.
enum ScreenshotMode {
  capture,
  goldenVerify,
  goldenUpdate;

  /// Parses `--dart-define=SCREENSHOT_MODE=...`.
  static ScreenshotMode fromEnvironment() {
    const raw = String.fromEnvironment(
      'SCREENSHOT_MODE',
      defaultValue: 'capture',
    );
    return switch (raw.trim().toLowerCase()) {
      'golden_verify' => ScreenshotMode.goldenVerify,
      'golden_update' => ScreenshotMode.goldenUpdate,
      _ => ScreenshotMode.capture,
    };
  }
}

/// Logical viewport, DPR and SafeArea profile simulating target Android
/// screens.
final class ViewportProfile {
  /// Creates a viewport profile.
  const ViewportProfile({
    required this.id,
    required this.logicalSize,
    required this.devicePixelRatio,
    required this.physicalPadding,
  });

  /// Canonical 16:9 landscape reference canvas (960x540 @ 1x, exact 16:9 ratio
  /// matching D-023 while keeping committed reference goldens compact in Git).
  static const reference16x9 = ViewportProfile(
    id: 'reference_16_9',
    logicalSize: Size(960, 540),
    devicePixelRatio: 1,
    physicalPadding: FakeViewPadding.zero,
  );

  /// Modern 20:9 Android phone in landscape (e.g. Pixel / Galaxy, ~2402x1081)
  /// including camera cutout (left) and gesture bar (bottom) SafeArea insets.
  static const phone20x9 = ViewportProfile(
    id: 'phone_20_9',
    logicalSize: Size(915, 412),
    devicePixelRatio: 2.625,
    physicalPadding: FakeViewPadding(left: 84, right: 42, bottom: 42),
  );

  /// All built-in viewport profiles.
  static const List<ViewportProfile> all = [reference16x9, phone20x9];

  /// Resolves `--dart-define=VIEWPORT=reference_16_9|phone_20_9|all`.
  static List<ViewportProfile> resolveFromEnvironment() {
    const raw = String.fromEnvironment(
      'VIEWPORT',
      defaultValue: 'reference_16_9',
    );
    final normalized = raw.trim().toLowerCase();
    if (normalized == 'all') {
      return all;
    }
    if (normalized == phone20x9.id) {
      return const [phone20x9];
    }
    return const [reference16x9];
  }

  /// Stable folder/identifier name.
  final String id;

  /// Logical size in dp.
  final Size logicalSize;

  /// Device pixel ratio applied to [logicalSize].
  final double devicePixelRatio;

  /// Physical-pixel SafeArea padding (camera cutout, gesture bar).
  final FakeViewPadding physicalPadding;

  /// Resulting physical pixel dimensions.
  Size get physicalSize => Size(
    logicalSize.width * devicePixelRatio,
    logicalSize.height * devicePixelRatio,
  );
}

/// Golden comparator with configurable pixel-diff tolerance for CI stability.
final class TolerantGoldenFileComparator extends LocalFileComparator {
  /// Creates a comparator anchored at [testFile] with [tolerance] (0.0–1.0).
  TolerantGoldenFileComparator(super.testFile, {required this.tolerance});

  /// Maximum allowed fraction of differing pixels (for example `0.005` = 0.5%).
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
    final diffBase = Uri.directory(
      '${Directory.current.path}/build/screenshots/diffs/',
    );
    await Directory.fromUri(diffBase).create(recursive: true);
    final error = await generateFailureOutput(result, golden, diffBase);
    result.dispose();
    throw FlutterError(error);
  }
}

/// Metadata entry written to `build/screenshots/manifest.json`.
final class CapturedScreenshotRecord {
  /// Creates a manifest record for one captured screenshot.
  const CapturedScreenshotRecord({
    required this.screenId,
    required this.viewportId,
    required this.relativePath,
    required this.widthPx,
    required this.heightPx,
    required this.mode,
  });

  /// Stable screen identifier.
  final String screenId;

  /// Viewport profile identifier.
  final String viewportId;

  /// Path relative to the repository root.
  final String relativePath;

  /// Output width in physical pixels.
  final int widthPx;

  /// Output height in physical pixels.
  final int heightPx;

  /// Capture or golden mode used.
  final String mode;

  /// Serializes this record as JSON.
  Map<String, Object?> toJson() => {
    'screenId': screenId,
    'viewport': viewportId,
    'path': relativePath,
    'widthPx': widthPx,
    'heightPx': heightPx,
    'mode': mode,
  };
}

/// Loads real Roboto and MaterialIcons fonts from the local Flutter SDK cache
/// so headless screenshots render legible text and Material icons instead of
/// Flutter's Ahem test font.
Future<void> loadFlutterSdkFonts() async {
  final materialFontsDir = _findMaterialFontsDir();
  if (materialFontsDir == null) {
    return;
  }

  final robotoLoader = FontLoader('Roboto');
  const robotoFiles = [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
    'Roboto-Light.ttf',
    'Roboto-Italic.ttf',
    'Roboto-BoldItalic.ttf',
  ];
  var loadedRoboto = false;
  for (final name in robotoFiles) {
    final file = File('${materialFontsDir.path}/$name');
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      robotoLoader.addFont(
        Future<ByteData>.syncValue(ByteData.sublistView(bytes)),
      );
      loadedRoboto = true;
    }
  }
  if (loadedRoboto) {
    await robotoLoader.load();
  }

  final iconsFile = File('${materialFontsDir.path}/MaterialIcons-Regular.otf');
  if (iconsFile.existsSync()) {
    final bytes = await iconsFile.readAsBytes();
    final iconsLoader = FontLoader('MaterialIcons')
      ..addFont(Future<ByteData>.syncValue(ByteData.sublistView(bytes)));
    await iconsLoader.load();
  }
}

Directory? _findMaterialFontsDir() {
  final candidates = <String>[];
  final flutterRootEnv = Platform.environment['FLUTTER_ROOT'];
  if (flutterRootEnv != null && flutterRootEnv.isNotEmpty) {
    candidates.add('$flutterRootEnv/bin/cache/artifacts/material_fonts');
  }

  // Derive Flutter SDK root from the dart/flutter_tester executable path.
  var current = File(Platform.resolvedExecutable).parent;
  for (var depth = 0; depth < 8; depth++) {
    candidates
      ..add('${current.path}/bin/cache/artifacts/material_fonts')
      ..add('${current.path}/cache/artifacts/material_fonts')
      ..add('${current.path}/artifacts/material_fonts');
    final parent = current.parent;
    if (parent.path == current.path) {
      break;
    }
    current = parent;
  }

  for (final path in candidates) {
    final dir = Directory(path);
    if (dir.existsSync()) {
      return dir;
    }
  }
  return null;
}

/// Parses `--dart-define=SCREENS=id1,id2`. Returns `null` when all screens
/// should be captured.
Set<String>? resolveRequestedScreens() {
  const raw = String.fromEnvironment('SCREENS');
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.toLowerCase() == 'all') {
    return null;
  }
  return trimmed
      .split(',')
      .map((item) => item.trim().toLowerCase())
      .where((item) => item.isNotEmpty)
      .toSet();
}

/// Parses `--dart-define=GOLDEN_TOLERANCE=0.005`.
double resolveGoldenTolerance() {
  const raw = String.fromEnvironment('GOLDEN_TOLERANCE', defaultValue: '0.005');
  return double.tryParse(raw.trim()) ?? 0.005;
}

/// Configures the test view, renders [screen], decodes all images, and either
/// writes a PNG to `build/screenshots/` or verifies/updates a golden file.
Future<CapturedScreenshotRecord> captureOrVerifyScreen(
  WidgetTester tester, {
  required String screenId,
  required ViewportProfile viewport,
  required ScreenshotMode mode,
  required Widget screen,
  ProviderContainer? container,
  Future<void> Function(WidgetTester tester)? settle,
  Duration initialPump = const Duration(milliseconds: 250),
}) async {
  tester.view.physicalSize = viewport.physicalSize;
  tester.view.devicePixelRatio = viewport.devicePixelRatio;
  tester.view.padding = viewport.physicalPadding;
  tester.view.viewPadding = viewport.physicalPadding;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetPadding();
    tester.view.resetViewPadding();
  });

  final boundaryKey = GlobalKey(debugLabel: 'screenshot-$screenId');
  Widget app = MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('de'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AcademyTheme.light(),
    darkTheme: AcademyTheme.dark(),
    themeMode: ThemeMode.light,
    home: RepaintBoundary(key: boundaryKey, child: screen),
  );
  if (container != null) {
    app = UncontrolledProviderScope(container: container, child: app);
  }

  await tester.pumpWidget(app);

  // Give async asset loaders (JSON layouts, manifests, GLB, catalogs) real
  // wall time to complete, then pump frames deterministically (D-070: no
  // pumpAndSettle on continuously animated game scenes).
  for (var pass = 0; pass < 3; pass++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  if (settle != null) {
    await settle(tester);
  }

  // Decode all Image widgets present in the rendered tree.
  await _precacheVisibleImages(tester);
  await tester.pump(initialPump);
  await _precacheVisibleImages(tester);
  await tester.pump(const Duration(milliseconds: 50));

  final widthPx = viewport.physicalSize.width.round();
  final heightPx = viewport.physicalSize.height.round();

  if (mode == ScreenshotMode.goldenVerify ||
      mode == ScreenshotMode.goldenUpdate) {
    final previousAutoUpdate = autoUpdateGoldenFiles;
    final previousComparator = goldenFileComparator;
    try {
      autoUpdateGoldenFiles = mode == ScreenshotMode.goldenUpdate;
      goldenFileComparator = TolerantGoldenFileComparator(
        Uri.file(
          '${Directory.current.path}/test_screenshots/capture_screens_test.dart',
        ),
        tolerance: resolveGoldenTolerance(),
      );
      final goldenPath = 'goldens/${viewport.id}/$screenId.png';
      await expectLater(find.byKey(boundaryKey), matchesGoldenFile(goldenPath));
      return CapturedScreenshotRecord(
        screenId: screenId,
        viewportId: viewport.id,
        relativePath: 'test_screenshots/$goldenPath',
        widthPx: widthPx,
        heightPx: heightPx,
        mode: mode.name,
      );
    } finally {
      autoUpdateGoldenFiles = previousAutoUpdate;
      goldenFileComparator = previousComparator;
    }
  }

  final outRelative = 'build/screenshots/${viewport.id}/$screenId.png';
  final outFile = File(outRelative);
  await tester.runAsync(() async {
    final renderObject =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await renderObject.toImage(
      pixelRatio: viewport.devicePixelRatio,
    );
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Failed to encode PNG for $screenId');
      }
      await outFile.parent.create(recursive: true);
      await outFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    } finally {
      image.dispose();
    }
  });

  return CapturedScreenshotRecord(
    screenId: screenId,
    viewportId: viewport.id,
    relativePath: outRelative,
    widthPx: widthPx,
    heightPx: heightPx,
    mode: mode.name,
  );
}

Future<void> _precacheVisibleImages(WidgetTester tester) async {
  final imageElements = find.byType(Image).evaluate().toList(growable: false);
  if (imageElements.isEmpty) {
    return;
  }
  await tester.runAsync(() async {
    for (final element in imageElements) {
      if (!element.mounted) {
        continue;
      }
      final widget = element.widget as Image;
      try {
        await precacheImage(widget.image, element);
      } on Object {
        // Fallback widgets render deterministically if an optional asset is
        // absent.
      }
    }
  });
}

/// Writes `build/screenshots/manifest.json` summarizing all captured
/// screenshots.
Future<void> writeScreenshotManifest(
  List<CapturedScreenshotRecord> records, {
  required ScreenshotMode mode,
}) async {
  if (records.isEmpty) {
    return;
  }
  final manifestFile = File('build/screenshots/manifest.json');
  await manifestFile.parent.create(recursive: true);
  final payload = <String, Object?>{
    'schemaVersion': 1,
    'mode': mode.name,
    'count': records.length,
    'screenshots': records.map((record) => record.toJson()).toList(),
  };
  await manifestFile.writeAsString(
    const JsonEncoder.withIndent('  ').convert(payload),
    flush: true,
  );
}
