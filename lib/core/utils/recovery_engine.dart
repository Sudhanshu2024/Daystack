class RecoveryEngine {
  // Logic to track recovery windows and deduct recovery credits (2 per month free, unlimited pro).
  
  static bool isInRecoveryWindow(DateTime today, DateTime lastCompletedDate) {
    final diff = today.difference(lastCompletedDate).inDays;
    return diff == 1; // 1 day missed = recovery window
  }

  static bool hasRecoveryCredits(int creditsUsedThisMonth, bool isPro) {
    if (isPro) return true;
    return creditsUsedThisMonth < 2;
  }
}
