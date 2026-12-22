// Excerpt from fixin for Android's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

/// The emergency number for the phone's region.
///
/// Keyed on the phone's region, not the app's language, because the number
/// depends on where someone lives, not what they read. A German-language
/// phone set to the US gets 911, and a phone set to Mexico gets 911 whatever
/// its language — see [DeviceRegion].
///
/// Where fire and police have different numbers, the table gives fire and
/// rescue, because every warning that uses it is about fire, gas, shock,
/// structural failure or trouble on the water.
///
/// Any region not listed gets 112. That covers the EU/EEA and the UK, where
/// 112 is a legal emergency number, and it is the safe guess elsewhere: mobile
/// phones treat 112 and 911 as emergency calls on every network, so a wrong or
/// missing region still connects. The table decides which number the app
/// *shows*, and that should be the one people there already know.
abstract final class EmergencyNumber {
  /// The phone's region as an ISO 3166 code such as `US`, or null.
  static String? get region => DeviceRegion.current;

  /// The number for the phone's current region.
  static String get current => numberForRegion(region);

  /// The number for an ISO 3166 region code such as `"US"` or `"DE"`.
  static String numberForRegion(String? region) {
    if (region == null) return fallback;
    return _byRegion[region.toUpperCase()] ?? fallback;
  }

  static const fallback = '112';

  static final Map<String, String> _byRegion = () {
    final table = <String, String>{};
    void assign(String number, List<String> regions) {
      for (final region in regions) {
        table[region] = number;
      }
    }

    // The US, Canada, Mexico, the US territories, and the Caribbean members
    // of the North American Numbering Plan that answer 911. Jamaica,
    // Barbados, Trinidad and Tobago and Dominica are in the plan but split
    // their numbers (Jamaica's 119 is the police), so they get the default.
    assign('911', [
      'US', 'CA', 'MX',
      'PR', 'VI', 'GU', 'AS', 'MP',
      'AG', 'AI', 'BM', 'BS', 'DO', 'GD', 'KN', 'KY', 'LC', 'MS', 'TC', 'VC', 'VG',
    ]);
    // Central and South America, where 911 is the national line.
    assign('911', ['AR', 'CR', 'EC', 'HN', 'PA', 'PY', 'SV', 'UY']);
    assign('911', ['PH']);

    // Fire and ambulance. Police is 110 in Taiwan, Japan and China and 112 in
    // Korea, which is why Korea can't take the default.
    assign('119', ['TW', 'JP', 'KR', 'CN']);
    assign('999', ['HK', 'MO', 'MY']);
    assign('995', ['SG']); // fire and ambulance; police is 999
    assign('114', ['VN']); // fire; 112 is search and rescue
    assign('000', ['AU']);
    assign('111', ['NZ']);
    assign('193', ['BR']); // fire; 190 is the police
    assign('132', ['CL']); // fire; 133 is the police

    return table;
  }();
