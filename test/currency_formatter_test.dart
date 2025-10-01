import 'package:flutter_test/flutter_test.dart';
import '../lib/utils/currency_formatter.dart';

void main() {
  group('PKR Currency Formatter Tests', () {
    setUp(() {
      PKRFormatter.initialize(
        showSymbol: true,
        useThousandSeparator: true,
        decimalPlaces: 0,
      );
    });

    test('Format basic PKR amount', () {
      expect(125000.0.toPKR(), 'Rs. 1,25,000');
    });

    test('Format compact PKR amount', () {
      expect(125000.0.toPKRCompact(), 'Rs. 1.25 Lac');
    });

    test('Format large PKR amount', () {
      expect(1250000.0.toPKRCompact(), 'Rs. 12.5 Lac');
    });

    test('Format crore amount', () {
      expect(10000000.0.toPKRCompact(), 'Rs. 1 Crore');
    });

    test('Format with decimals', () {
      PKRFormatter.initialize(
        showSymbol: true,
        useThousandSeparator: true,
        decimalPlaces: 2,
      );
      expect(125000.50.toPKR(), 'Rs. 1,25,000.50');
    });

    test('Format without symbol', () {
      PKRFormatter.initialize(
        showSymbol: false,
        useThousandSeparator: true,
        decimalPlaces: 0,
      );
      expect(125000.0.toPKR(), '1,25,000');
    });

    test('Format without thousand separator', () {
      PKRFormatter.initialize(
        showSymbol: true,
        useThousandSeparator: false,
        decimalPlaces: 0,
      );
      expect(125000.0.toPKR(), 'Rs. 125000');
    });

    test('Test performance with multiple formats', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        (i * 125.5).toPKR();
      }
      
      stopwatch.stop();
      expect(stopwatch.elapsedMilliseconds, lessThan(100), 
          reason: 'PKR formatting should be fast (< 100ms for 1000 operations)');
    });
  });
}