// Small fixed lists that are NOT in Firestore.
// (Products, categories, banners and coupons come from Firestore.)
class DummyData {
  // shown on the search screen when the search box is empty
  static const List<String> trending = ['Fresh tomatoes', 'Farm eggs', 'Sandwich bread', 'Cooking oil'];
  static const List<String> trendingCategory = ['Vegetables', 'Dairy', 'Bakery', 'Pantry'];

  // shown when a search finds nothing
  static const List<String> suggestions = ['Fruit', 'Apples', 'Bananas', 'Oranges'];

  // the same 3 reviews are shown on every product (no review feature yet)
  static const List<Map<String, String>> reviews = [
    {'name': 'Sana R.', 'stars': '5', 'text': 'Really fresh and well packed. Will order again.'},
    {'name': 'Bilal A.', 'stars': '4', 'text': 'Good quality, delivered earlier than expected.'},
    {'name': 'Hira M.', 'stars': '5', 'text': 'Exactly what I wanted. Great value for the price.'},
  ];
}
