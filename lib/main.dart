import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'persistence/persistence.dart';
import 'presentation/screens/badyet_shell.dart';
import 'presentation/state/badyet_app_state.dart';
import 'presentation/theme/badyet_paper_theme.dart';
import 'presentation/theme/badyet_theme.dart';
import 'presentation/widgets/paper_canvas.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Hide Android bottom navigation bar while keeping the top status bar visible.
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: const <SystemUiOverlay>[SystemUiOverlay.top],
  );
  runApp(const BadyetApp());
}

/// Root Bádyet Flutter application.
///
/// Opens the local file-backed Drift/SQLite ledger via [MigrationRecoveryManager]
/// on startup, or accepts an injected [BadyetAppState] for isolated widget tests.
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

  BadyetAppState? get _activeState => widget.injectedState ?? _ownedState;

  @override
  void initState() {
    super.initState();
    if (widget.injectedState == null) {
      _initializeLocalDatabase();
    } else if (widget.injectedState!.bundle == null) {
      widget.injectedState!.refresh();
    }
  }

  Future<void> _initializeLocalDatabase() async {
    try {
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
    }
  }

  @override
  void dispose() {
    final owned = _ownedState;
    if (owned != null) {
      owned.disposeDatabase();
      owned.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeState = _activeState;
    if (activeState == null) {
      const defaultTokens = BadyetPaperTokens.illustrationWhite;
      return MaterialApp(
        title: 'Bádyet',
        theme: BadyetTheme.fromTokens(defaultTokens),
        home: AnnotatedRegion<SystemUiOverlayStyle>(
          value: defaultTokens.systemUiOverlayStyle,
          child: PaperCanvas(
            tokens: defaultTokens,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: _startupError != null
                  ? SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(_startupError!)),
                      ),
                    )
                  : const Center(child: CircularProgressIndicator()),
            ),
          ),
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
          home: BadyetShell(state: activeState),
        );
      },
    );
  }
}
