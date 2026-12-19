import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'persistence/persistence.dart';
import 'presentation/screens/badyet_shell.dart';
import 'presentation/state/badyet_app_state.dart';
import 'presentation/state/debug_demo_seeder.dart';
import 'presentation/theme/badyet_paper_theme.dart';
import 'presentation/theme/badyet_theme.dart';
import 'presentation/widgets/paper_canvas.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Hide Android bottom navigation bar while keeping the top status bar visible.
  unawaited(
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: const <SystemUiOverlay>[SystemUiOverlay.top],
    ),
  );
  // Paint frame 1 immediately; DB, timezone, and UI prefs initialize asynchronously.
  runApp(const BadyetApp());
}

/// Root Bádyet Flutter application.
///
/// Opens the local file-backed Drift/SQLite ledger via [MigrationRecoveryManager]
/// asynchronously after frame 1 behind a seamless paper splash screen, or accepts
/// an injected [BadyetAppState] for deterministic widget/integration tests.
class BadyetApp extends StatefulWidget {
  const BadyetApp({
    super.key,
    this.injectedState,
  });

  final BadyetAppState? injectedState;

  @override
  State<BadyetApp> createState() => _BadyetAppState();
}

class _BadyetAppState extends State<BadyetApp> {
  BadyetAppState? _ownedState;
  String? _startupError;
  bool _initializing = false;

  BadyetAppState? get _activeState => widget.injectedState ?? _ownedState;

  @override
  void initState() {
    super.initState();
    if (widget.injectedState == null) {
      unawaited(_initializeLocalDatabase());
    } else if (widget.injectedState!.bundle == null) {
      unawaited(widget.injectedState!.refresh());
    }
  }

  Future<void> _initializeLocalDatabase() async {
    if (_initializing) return;
    _initializing = true;
    if (_startupError != null && mounted) {
      setState(() => _startupError = null);
    }

    try {
      // Yield once so the matching paper splash frame renders before I/O & tzdata load.
      await Future<void>.delayed(Duration.zero);
      final docsDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(docsDir.path, 'badyet_ledger.sqlite');
      final manager = MigrationRecoveryManager();
      final handle = await manager.openWithRecovery(
        dbPath: dbPath,
        targetSchemaVersion: BadyetDatabase.currentSchemaVersion,
      );
      final appState = BadyetAppState(
        handle: handle,
        liveDbPath: dbPath,
      );
      await appState.loadUiPreferences();
      if (kDebugMode && DebugDemoSeeder.isEnabledFromEnvironment) {
        await DebugDemoSeeder.seedIfEmpty(appState);
      }
      await appState.refresh();
      if (!mounted) {
        await appState.disposeDatabase();
        appState.dispose();
        return;
      }
      setState(() => _ownedState = appState);
    } catch (e) {
      if (!mounted) return;
      setState(() => _startupError = 'Failed to open local ledger: $e');
    } finally {
      _initializing = false;
    }
  }

  @override
  void dispose() {
    final owned = _ownedState;
    if (owned != null) {
      unawaited(owned.disposeDatabase());
      owned.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeState = _activeState;
    if (activeState == null) {
      return MaterialApp(
        title: 'Bádyet',
        theme: BadyetTheme.fromTokens(BadyetPaperTokens.illustrationWhite),
        darkTheme: BadyetTheme.fromTokens(BadyetPaperTokens.illustrationDark),
        home: _BootstrapPaperSplash(
          errorMessage: _startupError,
          onRetry: _initializeLocalDatabase,
        ),
      );
    }

    return ValueListenableBuilder<BadyetPaperStyle>(
      valueListenable: activeState.paperStyleListenable,
      builder: (BuildContext context, BadyetPaperStyle style, Widget? _) {
        final tokens = BadyetPaperTokens.fromStyle(style);
        return MaterialApp(
          title: 'Bádyet',
          theme: BadyetTheme.fromTokens(tokens),
          themeAnimationDuration: const Duration(milliseconds: 240),
          themeAnimationCurve: Curves.easeInOut,
          home: BadyetShell(state: activeState),
        );
      },
    );
  }
}

class _BootstrapPaperSplash extends StatelessWidget {
  const _BootstrapPaperSplash({
    required this.errorMessage,
    required this.onRetry,
  });

  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final splashAsset = tokens.brightness == Brightness.dark
        ? 'assets/branding/splash_dark.png'
        : 'assets/branding/splash_light.png';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: tokens.systemUiOverlayStyle,
      child: PaperCanvas(
        tokens: tokens,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Center(
              child: errorMessage == null
                  ? Semantics(
                      label: 'Bádyet loading',
                      child: Image.asset(
                        splashAsset,
                        width: 96,
                        height: 96,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Image.asset(
                            splashAsset,
                            width: 64,
                            height: 64,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: tokens.primaryInk,
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: onRetry,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
