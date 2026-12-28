class PosPaymentState {
  String paymentMethod = 'tunai';
  int paidAmount = 0;
  bool isExactCash = false;

  int effectivePaidAmount(int totalAmount) {
    if (paymentMethod == 'qris' || isExactCash) {
      return totalAmount;
    }
    return paidAmount;
  }

  void setPaymentMethod(String method) {
    if (method != 'tunai' && method != 'qris') return;
    paymentMethod = method;
    if (method == 'qris') {
      paidAmount = 0;
      isExactCash = false;
    }
  }

  void setPaidAmount(int amount) {
    if (paymentMethod == 'qris') return;
    isExactCash = false;
    paidAmount = amount < 0 ? 0 : amount;
  }

  void addQuickCash(int amount, int totalAmount) {
    if (paymentMethod == 'qris' || amount <= 0) return;
    final currentPaidAmount = effectivePaidAmount(totalAmount);
    isExactCash = false;
    paidAmount = currentPaidAmount + amount;
  }

  void resetPaidAmount() {
    if (paymentMethod == 'qris') return;
    isExactCash = false;
    paidAmount = 0;
  }

  void clearCartPayment() {
    paidAmount = 0;
    isExactCash = false;
  }

  void setExactCash() {
    if (paymentMethod == 'tunai') isExactCash = true;
  }

  void resetAfterSave() {
    paymentMethod = 'tunai';
    paidAmount = 0;
    isExactCash = false;
  }
}
