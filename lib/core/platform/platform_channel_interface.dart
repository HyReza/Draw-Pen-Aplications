import 'dart:typed_data';

/// Abstract interface contract for native Android platform operations (SOLID: DIP/ISP)
abstract class IPlatformChannelService {
  Future<String?> getInitialRoute();
  Future<bool> checkOverlayPermission();
  Future<bool> requestOverlayPermission();
  Future<void> setPassThroughTouch(bool enabled);
  Future<String?> saveImageToGallery(Uint8List bytes, {String? fileName});
  Future<bool> copyImageToClipboard(Uint8List bytes);
  Future<void> minimizeApp();
  
  // Stylus Event Listeners
  void setOnStylusButtonCallback(Function(String button, bool isDown) callback);
  void setOnOverlayRequestedCallback(Function(String route) callback);
}
