import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/app_theme.dart';
import 'core/platform/native_overlay_channel.dart';
import 'core/platform/platform_channel_interface.dart';
import 'data/datasources/local_storage_datasource.dart';
import 'data/datasources/export_datasource.dart';
import 'data/repositories/drawing_repository_impl.dart';
import 'data/repositories/export_repository_impl.dart';
import 'domain/entities/canvas_background.dart';
import 'domain/repositories/drawing_repository.dart';
import 'domain/repositories/export_repository.dart';
import 'presentation/views/overlay_drawing_view.dart';
import 'presentation/views/whiteboard_view.dart';
import 'presentation/views/gallery_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Make system UI transparent and immersive for Xiaomi Pad 8 Pro tablet screen
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Initialize Core Services & Repositories (SOLID: Dependency Injection)
  final sharedPrefs = await SharedPreferences.getInstance();
  final IPlatformChannelService platformService = NativePlatformChannelService();
  final localDataSource = LocalStorageDataSource(sharedPreferences: sharedPrefs);
  final exportDataSource = ExportDataSource(platformService: platformService);

  final IDrawingRepository drawingRepository = DrawingRepositoryImpl(localDataSource: localDataSource);
  final IExportRepository exportRepository = ExportRepositoryImpl(exportDataSource: exportDataSource);

  // Check initial route from Android shortcut or Xiaomi Focus Pen button launch
  final initialRoute = await platformService.getInitialRoute();

  runApp(FocusDrawApp(
    platformService: platformService,
    drawingRepository: drawingRepository,
    exportRepository: exportRepository,
    initialRoute: initialRoute ?? '/overlay',
  ));
}

class FocusDrawApp extends StatefulWidget {
  final IPlatformChannelService platformService;
  final IDrawingRepository drawingRepository;
  final IExportRepository exportRepository;
  final String initialRoute;

  const FocusDrawApp({
    super.key,
    required this.platformService,
    required this.drawingRepository,
    required this.exportRepository,
    required this.initialRoute,
  });

  @override
  State<FocusDrawApp> createState() => _FocusDrawAppState();
}

class _FocusDrawAppState extends State<FocusDrawApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    // Handle dynamic route requests from Quick Settings Tile or Stylus Shortcuts
    widget.platformService.setOnOverlayRequestedCallback((route) {
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(route, (r) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'FocusDraw Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: widget.initialRoute,
      routes: {
        '/overlay': (_) => OverlayDrawingView(
              platformService: widget.platformService,
              drawingRepository: widget.drawingRepository,
              exportRepository: widget.exportRepository,
            ),
        '/whiteboard': (_) => WhiteboardView(
              platformService: widget.platformService,
              drawingRepository: widget.drawingRepository,
              exportRepository: widget.exportRepository,
              initialBackground: const CanvasBackground(type: BackgroundType.whiteboard),
            ),
        '/blackboard': (_) => WhiteboardView(
              platformService: widget.platformService,
              drawingRepository: widget.drawingRepository,
              exportRepository: widget.exportRepository,
              initialBackground: const CanvasBackground(type: BackgroundType.blackboard),
            ),
        '/gallery': (_) => GalleryView(
              drawingRepository: widget.drawingRepository,
              exportRepository: widget.exportRepository,
            ),
      },
    );
  }
}
