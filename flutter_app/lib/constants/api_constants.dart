class ApiConstants {
  static const String baseUrl = "http://localhost:3000";
  ////static const String baseUrl = "http://10.0.2.2:3000";
  ///
  // Producer
  static const String producerRegister = "$baseUrl/producer/register";
  static const String producerLogin = "$baseUrl/producer/login";

  // Laboratory
  static const String laboratoryRegister = "$baseUrl/laboratory/register";
  static const String laboratoryLogin = "$baseUrl/laboratory/login";

  // Admin
  static const String adminLogin = "$baseUrl/admin/login";
  static const String pendingRequests = "$baseUrl/admin/pending";
  static const String approveProducer = "$baseUrl/admin/approve/producer";
  static const String rejectProducer = "$baseUrl/admin/reject/producer";
  static const String approveLaboratory = "$baseUrl/admin/approve/laboratory";
  static const String rejectLaboratory = "$baseUrl/admin/reject/laboratory";

  // Product
  static const String addProduct = "$baseUrl/product/register";
  static const String getProducts = "$baseUrl/product/all";
  static const String product = "$baseUrl/product";
  static const String requestVerification ="$baseUrl/product/request-verification";
}