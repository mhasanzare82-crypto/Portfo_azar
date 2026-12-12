import 'package:flutter_test/flutter_test.dart';

import '../../../lib/features/lbankchartfutures/models/lbank_chart_drawing.dart';
import '../../../lib/features/lbankchartfutures/models/lbank_fibonacci_profile.dart';

void main() {
  group('LBank chart drawing codec', () {
    test('round-trips drawing anchors and style', () {
      const drawing = LBankChartDrawing(
        id: 'drawing-1',
        type: LBankDrawingType.trendLine,
        anchors: [
          LBankChartPoint(timeMs: 1730000000000, price: 123.45),
          LBankChartPoint(timeMs: 1730000060000, price: 124.50),
        ],
        style: LBankDrawingStyle(colorValue: 0xFF00FF00, strokeWidth: 2.5),
      );

      final decoded = LBankChartDrawingCodec.decode(
        LBankChartDrawingCodec.encode(const [drawing]),
      );

      expect(decoded, hasLength(1));
      expect(decoded.single.id, 'drawing-1');
      expect(decoded.single.anchors.last.price, 124.50);
      expect(decoded.single.style.strokeWidth, 2.5);
    });

    test('rejects unsupported drawing schema versions', () {
      expect(
        () => LBankChartDrawingCodec.decode('{"version":99,"drawings":[]}'),
        throwsFormatException,
      );
    });
  });

  group('LBank Fibonacci profiles codec', () {
    test('creates and round-trips exactly five profiles', () {
      final defaults = LBankFibonacciProfilesCodec.defaults();
      final decoded = LBankFibonacciProfilesCodec.decode(
        LBankFibonacciProfilesCodec.encode(defaults),
      );

      expect(decoded, hasLength(5));
      expect(decoded.map((profile) => profile.slot).toList(), [1, 2, 3, 4, 5]);
      expect(decoded.first.retracement.first.value, 0);
    });

    test('rejects duplicate profile slots', () {
      final defaults = LBankFibonacciProfilesCodec.defaults();
      final invalid = [defaults.first, defaults.first, ...defaults.skip(2)];
      expect(
        () => LBankFibonacciProfilesCodec.decode(
          LBankFibonacciProfilesCodec.encode(invalid),
        ),
        throwsFormatException,
      );
    });
  });
}
