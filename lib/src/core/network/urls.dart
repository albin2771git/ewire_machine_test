class ApiUrls {
// base url
  static const String baseUrl = 'https://fakestoreapi.com';

  // products
  static const String products = '$baseUrl/products';

  // product details
  static String productDetails(int id) => '$products/$id';
}