class CurrencyService {
  static const double exchangeRate = 4022.0;
  static double rielToUsd(int riel) => riel / exchangeRate;
  static int usdToRiel(double usd) => (usd * exchangeRate).round();

  // Format amounts with proper currency symbol
  static String formatUsd(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  static String formatRiel(int amount) {
    return '៛ ${amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  // Dual display: e.g., "$5.00 (៛ 20,000)"
  static String fomatDual(int riel, double usd) {
    return '${formatUsd(usd)} (${formatRiel(riel)})';
  }
}
