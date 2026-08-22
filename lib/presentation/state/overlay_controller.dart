import 'package:flutter/material.dart';
import '../../core/platform/platform_channel_interface.dart';

class OverlayState {
  final bool isPassThroughActive; // When true, touch passes to background apps!
  final bool isToolbarCollapsed;  // Minimized to small floating icon on edge
  final Offset toolbarPosition;
  final bool isOverlayServiceRunning;
  final double toolbarAlpha;

  const OverlayState({
    this.isPassThroughActive = false,
    this.isToolbarCollapsed = false,
    this.toolbarPosition = const Offset(20, 100),
    this.isOverlayServiceRunning = false,
    this.toolbarAlpha = 0.95,
  });

  OverlayState copyWith({
    bool? isPassThroughActive,
    bool? isToolbarCollapsed,
    Offset? toolbarPosition,
    bool? isOverlayServiceRunning,
    double? toolbarAlpha,
  }) {
    return OverlayState(
      isPassThroughActive: isPassThroughActive ?? this.isPassThroughActive,
      isToolbarCollapsed: isToolbarCollapsed ?? this.isToolbarCollapsed,
      toolbarPosition: toolbarPosition ?? this.toolbarPosition,
      isOverlayServiceRunning: isOverlayServiceRunning ?? this.isOverlayServiceRunning,
      toolbarAlpha: toolbarAlpha ?? this.toolbarAlpha,
    );
  }
}

class OverlayController extends ChangeNotifier {
  final IPlatformChannelService platformService;
  OverlayState _state = const OverlayState();
  OverlayState get state => _state;

  OverlayController({required this.platformService});

  void updateToolbarPosition(Offset newPosition) {
    _state = _state.copyWith(toolbarPosition: newPosition);
    notifyListeners();
  }

  void toggleToolbarCollapsed() {
    _state = _state.copyWith(isToolbarCollapsed: !_state.isToolbarCollapsed);
    notifyListeners();
  }

  /// Toggles pass-through mode so the user can interact with the app underneath
  /// (e.g. scroll Chrome, click YouTube buttons) without closing drawings!
  Future<void> togglePassThroughMode() async {
    final nextState = !_state.isPassThroughActive;
    _state = _state.copyWith(isPassThroughActive: nextState);
    notifyListeners();
    await platformService.setPassThroughTouch(nextState);
  }

  Future<void> setPassThroughMode(bool active) async {
    if (_state.isPassThroughActive == active) return;
    _state = _state.copyWith(isPassThroughActive: active);
    notifyListeners();
    await platformService.setPassThroughTouch(active);
  }

  Future<void> minimizeToHome() async {
    await platformService.minimizeApp();
  }
}
