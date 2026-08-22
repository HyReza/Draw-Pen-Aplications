import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'platform_channel_interface.dart';

class NativePlatformChannelService implements IPlatformChannelService {
  static const MethodChannel _overlayChannel = MethodChannel('com.focusdraw.app/overlay');
  static const MethodChannel _stylusChannel = MethodChannel('com.focusdraw.app/stylus');

  Function(String button, bool isDown)? _stylusCallback;
  Function(String route)? _overlayRequestedCallback;

  NativePlatformChannelService() {
    _setupMethodCallHandlers();
  }

  void _setupMethodCallHandlers() {
    _overlayChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onOpenOverlayRequested':
          _overlayRequestedCallback?.call('/overlay');
          break;
        case 'onOpenWhiteboardRequested':
          _overlayRequestedCallback?.call('/whiteboard');
          break;
        case 'onOpenBlackboardRequested':
          _overlayRequestedCallback?.call('/blackboard');
          break;
      }
    });

    _stylusChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onStylusButtonPressed':
          final button = call.arguments?['button'] as String? ?? 'secondary';
          _stylusCallback?.call(button, true);
          break;
        case 'onStylusButtonReleased':
          final button = call.arguments?['button'] as String? ?? 'secondary';
          _stylusCallback?.call(button, false);
          break;
      }
    });
  }

  @override
  void setOnStylusButtonCallback(Function(String button, bool isDown) callback) {
    _stylusCallback = callback;
  }

  @override
  void setOnOverlayRequestedCallback(Function(String route) callback) {
    _overlayRequestedCallback = callback;
  }

  @override
  Future<String?> getInitialRoute() async {
    try {
      final route = await _overlayChannel.invokeMethod<String>('getInitialRoute');
      return route;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> checkOverlayPermission() async {
    try {
      final result = await _overlayChannel.invokeMethod<bool>('checkOverlayPermission');
      return result ?? false;
    } catch (_) {
      return true; // Default fallback on non-android
    }
  }

  @override
  Future<bool> requestOverlayPermission() async {
    try {
      final result = await _overlayChannel.invokeMethod<bool>('requestOverlayPermission');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setPassThroughTouch(bool enabled) async {
    try {
      await _overlayChannel.invokeMethod('setPassThroughTouch', {'enabled': enabled});
    } catch (_) {}
  }

  @override
  Future<String?> saveImageToGallery(Uint8List bytes, {String? fileName}) async {
    try {
      final path = await _overlayChannel.invokeMethod<String>('saveImageToGallery', {
        'bytes': bytes,
        'fileName': fileName ?? 'FocusDraw_${DateTime.now().millisecondsSinceEpoch}.png',
      });
      return path;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> copyImageToClipboard(Uint8List bytes) async {
    try {
      final result = await _overlayChannel.invokeMethod<bool>('copyImageToClipboard', {
        'bytes': bytes,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> minimizeApp() async {
    try {
      await _overlayChannel.invokeMethod('minimizeApp');
    } catch (_) {}
  }
}
