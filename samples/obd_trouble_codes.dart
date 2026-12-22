// Excerpt from fixin for Android's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

/// Whether a Mode 03/07 response carries a leading DTC-count byte.
///
/// This is decided by the bus protocol, not by guessing:
///  * ISO 15765-4 (CAN) always sends `43 NN <pairs>`.
///  * SAE J1850 PWM/VPW and ISO 9141-2 / 14230 KWP send `43 <pairs>` with no
///    count, padded with 00 00.
///
/// Inferring from payload length alone is not safe: a non-CAN reply of
/// `43 01 33 00 00 00 00` (one real code, P0133, plus padding) has a first
/// byte of 0x01 and a length that satisfies any plausible count check, so a
/// length heuristic eats the DTC's high byte and reports P3300.
enum ObdiiCountBytePolicy {
  present, // CAN
  absent,  // J1850 / ISO 9141 / KWP
  infer,   // protocol unknown — fall back to a length check
}
// …
  /// ELM327 `ATDPN` returns the active protocol number, optionally prefixed
  /// with 'A' for "auto-detected" (e.g. "A6"). 6-9 and A-C are CAN variants;
  /// 1-5 are J1850 / ISO 9141 / KWP.
  static ObdiiCountBytePolicy countBytePolicyForAtdpn(String raw) {
    final t = raw.toUpperCase().trim();
    if (t.isEmpty) return ObdiiCountBytePolicy.infer;

    // Drop the leading auto-detect 'A' marker(s), but never consume the whole
    // token: a bare "A" still has to be classified on its own.
    var i = 0;
    if (t.length > 1) {
      while (i < t.length && t[i] == 'A') {
        i++;
      }
    }
    final digit = i < t.length ? t[i] : t[0];

    switch (digit) {
      case '6':
      case '7':
      case '8':
      case '9':
      case 'A':
      case 'B':
      case 'C':
        return ObdiiCountBytePolicy.present; // CAN
      case '1':
      case '2':
      case '3':
      case '4':
      case '5':
        return ObdiiCountBytePolicy.absent; // pre-CAN
      default:
        return ObdiiCountBytePolicy.infer;
    }
  }
