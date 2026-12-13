/// Currency formatting. IDR is home; other currencies convert from IDR at
/// an indicative rate, labelled as such. Global-ready, honest about rates.
library;

class Currency {
  final String code;
  final String symbol;
  final double rateFromIdr; // 1 IDR = rate units
  final int decimals;
  const Currency(this.code, this.symbol, this.rateFromIdr, this.decimals);
}

const Map<String, Currency> currencies = {
  'IDR': Currency('IDR', 'Rp', 1, 0),
  'MYR': Currency('MYR', 'RM', 0.00029, 2),
  'SGD': Currency('SGD', 'S\$', 0.000082, 2),
  'USD': Currency('USD', '\$', 0.000062, 2),
};

String _group(String digits, String sep) {
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(sep);
    buf.write(digits[i]);
  }
  return buf.toString();
}

/// Format an IDR amount in the chosen currency. Indonesian grouping for IDR
/// (Rp412.000), comma grouping elsewhere.
String money(double idr, String currencyCode) {
  final cur = currencies[currencyCode] ?? currencies['IDR']!;
  final value = idr * cur.rateFromIdr;
  if (cur.code == 'IDR') {
    return 'Rp${_group(value.round().abs().toString(), '.')}';
  }
  final fixed = value.abs().toStringAsFixed(cur.decimals);
  final parts = fixed.split('.');
  return '${cur.symbol}${_group(parts[0], ',')}.${parts[1]}';
}

/// Short form for tight spaces: Rp412rb, Rp1,5jt.
String moneyShort(double idr, String currencyCode) {
  if (currencyCode != 'IDR') return money(idr, currencyCode);
  final v = idr.abs();
  if (v >= 1000000) {
    final jt = (v / 1000000).toStringAsFixed(v % 1000000 == 0 ? 0 : 1);
    return 'Rp${jt.replaceAll('.', ',')}jt';
  }
  if (v >= 1000) return 'Rp${(v / 1000).round()}rb';
  return money(idr, currencyCode);
}

String qtyLabel(double qty, String unit) {
  if (unit == 'g' && qty >= 1000) {
    return '${(qty / 1000).toStringAsFixed(qty % 1000 == 0 ? 0 : 1)} kg';
  }
  if (unit == 'ml' && qty >= 1000) {
    return '${(qty / 1000).toStringAsFixed(1)} L';
  }
  final q = qty == qty.roundToDouble()
      ? qty.round().toString()
      : qty.toStringAsFixed(1).replaceAll('.', ',');
  return '$q $unit';
}

/// Kitchen-friendly quantity: grams/ml plus spoon or piece equivalents
/// Indonesian home cooks actually use. [id] is the catalog ingredient id.
String humanQty(String id, double qty, String unit, String lang) {
  final base = qtyLabel(qty, unit);
  String spoon(double v, String u) {
    final r = (v * 2).round() / 2;
    final s = r == r.roundToDouble()
        ? r.round().toString()
        : r.toStringAsFixed(1).replaceAll('.', ',');
    return '±$s $u';
  }

  if (unit == 'ml' && qty >= 7 && qty <= 60) {
    return '$base (${spoon(qty / 15, 'sdm')})';
  }
  if ((id == 'garam' || id == 'gula' || id == 'terasi') && unit == 'g') {
    return '$base (${spoon(qty / 5, 'sdt')})';
  }
  if ((id == 'bawangMerah' || id == 'bawangPutih') && unit == 'g') {
    final pcs = (qty / 7).round().clamp(1, 99);
    return '$base (±$pcs ${lang == 'en' ? 'cloves' : 'siung'})';
  }
  if (id == 'cabai' && unit == 'g') {
    final pcs = (qty / 8).round().clamp(1, 99);
    return '$base (±$pcs ${lang == 'en' ? 'chilies' : 'buah'})';
  }
  if (id == 'beras' && unit == 'g') {
    return '$base (${spoon(qty / 100, lang == 'en' ? 'cup' : 'gelas kecil')})';
  }
  return base;
}
