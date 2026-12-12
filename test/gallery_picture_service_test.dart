import 'package:flutter_test/flutter_test.dart';
import 'package:portfo_azar/features/gallery_picture/services/gallery_picture_service.dart';

void main() {
  group('GalleryPictureService collection naming', () {
    final service = GalleryPictureService();

    test('uses P.J prefix for the physical directory name', () {
      expect(service.physicalName('BTCUSDT'), 'P.J(BTCUSDT)');
    });

    test('shows collection name without the physical prefix', () {
      expect(service.displayName('P.J(BTCUSDT)'), 'BTCUSDT');
    });

    test('keeps unrelated folder names unchanged', () {
      expect(service.displayName('Camera'), 'Camera');
    });
  });
}
