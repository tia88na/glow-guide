import '../../models/look.dart';
import 'labels.dart';

/// A change to the user's product list: takes the list as it is and gives
/// the new one. Screens hand these to whoever keeps the list, so a change
/// made late, such as undoing a removal, applies to the list of that moment.
typedef ProductListEdit = List<UserProduct> Function(List<UserProduct> products);

/// Puts [product] at the end of the list.
ProductListEdit addProduct(UserProduct product) =>
    (products) => [...products, product];

/// Takes the product with [id] out of the list.
ProductListEdit removeProduct(String id) => (products) => [
      for (final product in products)
        if (product.id != id) product,
    ];

/// Puts [product] in place of the product with the same id.
ProductListEdit replaceProduct(UserProduct product) => (products) => [
      for (final old in products) old.id == product.id ? product : old,
    ];

/// Puts a removed [product] back where it was, at [index] or the end of a
/// shorter list. Does nothing when it is already back.
ProductListEdit restoreProduct(UserProduct product, int index) =>
    (products) => products.any((old) => old.id == product.id)
        ? products
        : ([...products]..insert(index.clamp(0, products.length), product));

/// Whether every word of [query] is found in the product's name, shade,
/// category or form. Case, and the Turkish letters typed without their
/// marks, do not matter: "kapatici" finds "Kapatıcı".
bool productMatches(UserProduct product, String query) => _matches(
      [product.name, ?product.shade, product.category.label, product.form.label],
      query,
    );

/// [productMatches] for a category the user owns nothing in.
bool categoryMatches(ProductCategory category, String query) =>
    _matches([category.label], query);

bool _matches(List<String> fields, String query) {
  final words = searchKey(query).split(' ').where((word) => word.isNotEmpty);
  final haystack = searchKey(fields.join(' '));
  return words.every(haystack.contains);
}

/// [text] in lower case without the Turkish letter marks, and without the
/// difference between dotted and dotless i, for comparing in a search.
String searchKey(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final letter = String.fromCharCode(rune);
    buffer.write(switch (letter) {
      'İ' || 'I' || 'ı' => 'i',
      'Ş' || 'ş' => 's',
      'Ğ' || 'ğ' => 'g',
      'Ü' || 'ü' => 'u',
      'Ö' || 'ö' => 'o',
      'Ç' || 'ç' => 'c',
      'Â' || 'â' => 'a',
      'Î' || 'î' => 'i',
      'Û' || 'û' => 'u',
      // A combining dot above, as in an "i̇" typed as two characters.
      '̇' => '',
      _ when letter.trim().isEmpty => ' ',
      _ => letter.toLowerCase(),
    });
  }
  return buffer.toString();
}
