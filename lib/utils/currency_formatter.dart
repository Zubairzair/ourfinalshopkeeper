// PKR Currency Formatter - HisaabPlus v3.0 PKR Edition
// Specialized Pakistani Rupee formatting utilities

class PKRFormatter {
  static bool _isInitialized = false;
  static bool _showSymbol = true;
  static bool _useThousandSeparator = true;
  static int _decimalPlaces = 2;
  
  static bool get isInitialized => _isInitialized;

  // Initialize formatter settings
  static void initialize({
    bool showSymbol = true,
    bool useThousandSeparator = true,
    int decimalPlaces = 2,
  }) {
    _showSymbol = showSymbol;
    _useThousandSeparator = useThousandSeparator;
    _decimalPlaces = decimalPlaces;
    _isInitialized = true;
  }

  // Format amount to PKR string
  static String formatPKR(double amount, {
    bool? showSymbol,
    bool? useThousandSeparator,
    int? decimalPlaces,
  }) {
    final symbol = showSymbol ?? _showSymbol;
    final separator = useThousandSeparator ?? _useThousandSeparator;
    final decimals = decimalPlaces ?? _decimalPlaces;

    String formatted = amount.toStringAsFixed(decimals);
    
    if (separator) {
      // Pakistani number formatting (1,00,000)
      List<String> parts = formatted.split('.');
      String wholePart = parts[0];
      String decimalPart = parts.length > 1 ? parts[1] : '';
      
      // Reverse the string for easier insertion
      String reversed = wholePart.split('').reversed.join();
      String result = '';
      
      for (int i = 0; i < reversed.length; i++) {
        if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) {
          result += ',';
        }
        result += reversed[i];
      }
      
      wholePart = result.split('').reversed.join();
      formatted = decimalPart.isNotEmpty ? '$wholePart.$decimalPart' : wholePart;
    }
    
    return symbol ? 'Rs. $formatted' : formatted;
  }

  // Format amount with currency symbol
  static String formatWithSymbol(double amount) {
    return formatPKR(amount, showSymbol: true);
  }

  // Format amount without currency symbol
  static String formatWithoutSymbol(double amount) {
    return formatPKR(amount, showSymbol: false);
  }

  // Format for invoice display (always with symbol)
  static String formatForInvoice(double amount) {
    return formatPKR(amount, showSymbol: true, useThousandSeparator: true);
  }

  // Format for dashboard/cards (compact format)
  static String formatCompact(double amount) {
    if (amount >= 10000000) {
      // 10 million or more - show in crores
      double crores = amount / 10000000;
      return '${formatPKR(crores, decimalPlaces: 1)} Cr';
    } else if (amount >= 100000) {
      // 100k or more - show in lacs
      double lacs = amount / 100000;
      return '${formatPKR(lacs, decimalPlaces: 1)} Lac';
    } else if (amount >= 1000) {
      // 1k or more - show in thousands
      double thousands = amount / 1000;
      return '${formatPKR(thousands, decimalPlaces: 0)} K';
    }
    return formatPKR(amount);
  }

  // Parse PKR string back to double
  static double parsePKR(String pkrString) {
    // Remove currency symbols and commas
    String cleanString = pkrString
        .replaceAll('Rs.', '')
        .replaceAll('₨', '')
        .replaceAll(',', '')
        .trim();
    
    return double.tryParse(cleanString) ?? 0.0;
  }

  // Validate PKR string format
  static bool isValidPKRString(String pkrString) {
    String cleanString = pkrString
        .replaceAll('Rs.', '')
        .replaceAll('₨', '')
        .replaceAll(',', '')
        .trim();
    
    return double.tryParse(cleanString) != null;
  }

  // Get currency symbol
  static String getCurrencySymbol() {
    return 'Rs.';
  }

  // Get currency code
  static String getCurrencyCode() {
    return 'PKR';
  }

  // Get currency name
  static String getCurrencyName() {
    return 'Pakistani Rupee';
  }

  // Format for different contexts
  static String formatForContext(double amount, PKRContext context) {
    switch (context) {
      case PKRContext.invoice:
        return formatForInvoice(amount);
      case PKRContext.dashboard:
        return formatCompact(amount);
      case PKRContext.report:
        return formatWithSymbol(amount);
      case PKRContext.input:
        return formatWithoutSymbol(amount);
      default:
        return formatPKR(amount);
    }
  }

  // Format percentage (for reports)
  static String formatPercentage(double percentage, {int decimalPlaces = 1}) {
    return '${percentage.toStringAsFixed(decimalPlaces)}%';
  }

  // Format profit/loss with color indication
  static Map<String, dynamic> formatProfitLoss(double amount) {
    bool isProfit = amount >= 0;
    return {
      'text': '${isProfit ? '+' : ''}${formatPKR(amount)}',
      'isProfit': isProfit,
      'color': isProfit ? 'green' : 'red',
    };
  }
}

// Context enum for different formatting needs
enum PKRContext {
  invoice,
  dashboard,
  report,
  input,
  general,
}

// Extension for double to PKR formatting
extension DoublePKRExtension on double {
  String toPKR({
    bool showSymbol = true,
    bool useThousandSeparator = true,
    int decimalPlaces = 2,
  }) {
    return PKRFormatter.formatPKR(
      this,
      showSymbol: showSymbol,
      useThousandSeparator: useThousandSeparator,
      decimalPlaces: decimalPlaces,
    );
  }

  String toPKRCompact() {
    return PKRFormatter.formatCompact(this);
  }

  String toPKRInvoice() {
    return PKRFormatter.formatForInvoice(this);
  }
}

// Extension for int to PKR formatting
extension IntPKRExtension on int {
  String toPKR({
    bool showSymbol = true,
    bool useThousandSeparator = true,
    int decimalPlaces = 2,
  }) {
    return toDouble().toPKR(
      showSymbol: showSymbol,
      useThousandSeparator: useThousandSeparator,
      decimalPlaces: decimalPlaces,
    );
  }

  String toPKRCompact() {
    return toDouble().toPKRCompact();
  }

  String toPKRInvoice() {
    return toDouble().toPKRInvoice();
  }
}