class ApiConstants {
  // Flutter Web (Chrome)
  static const String baseUrl = "http://localhost:3000/api";

  // Authentication
  static const String login = "$baseUrl/auth/login";
  static const String register = "$baseUrl/auth/register";

  // Products
  static const String addProduct = "$baseUrl/products/register";
  static const String getProducts = "$baseUrl/products";
  static const String updateProduct = "$baseUrl/products";
  static const String deleteProduct = "$baseUrl/products";

  // Admin
  static const String pendingUsers = "$baseUrl/auth/pending";
  static const String approveUser = "$baseUrl/auth/approve";
  static const String rejectUser = "$baseUrl/auth/reject";

  // Blockchain
  static const String blockchainStore = "$baseUrl/blockchain/store";
}