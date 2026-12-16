class ApiConstants {


  //static const String baseUrl = 'https://lottery-engineering-minor-bali.trycloudflare.com'; //for public connection
  static const String baseUrl = "http://localhost:3000";
  //static const String baseUrl = 'http://172.20.62.208:3000'; // take uni internet on both devices
  //static const String baseUrl = "http://10.71.74.14:3000"; //take internet from same device on both laptop and mobile
  ////static const String baseUrl = "http://10.0.2.2:3000";
  ///
  // Producer
  static const String producerRegister = "$baseUrl/producer/register";
  static const String producerLogin = "$baseUrl/producer/login";

  // Laboratory
static const String laboratoryRegister = "$baseUrl/laboratory/register";
static const String laboratoryLogin = "$baseUrl/laboratory/login";
static const String approvedLaboratories =
    "$baseUrl/laboratory/approved";
static const String laboratoryVerificationRequests =
    '$baseUrl/laboratory/verification-requests';
static const String laboratoryVerifiedProducts =
    '$baseUrl/laboratory/verified-products';

static const String uploadLabReport =
    "$baseUrl/laboratory/report";
static const String validateLabReport =
    "$baseUrl/laboratory/validate-report";
static const String getLabReport =
    "$baseUrl/laboratory/report";

static const String verifyProduct = '$baseUrl/laboratory/verify';

  // Admin
  static const String adminLogin = "$baseUrl/admin/login";
  static const String pendingRequests = "$baseUrl/admin/pending";
  static const String producers = "$baseUrl/admin/producers";
  static const String laboratories = "$baseUrl/admin/laboratories";
  static const String adminProducts = "$baseUrl/admin/products";
  static const String approveProducer = "$baseUrl/admin/approve/producer";
  static const String rejectProducer = "$baseUrl/admin/reject/producer";
  static const String approveLaboratory = "$baseUrl/admin/approve/laboratory";
  static const String rejectLaboratory = "$baseUrl/admin/reject/laboratory";
  // Product
  static const String addProduct = "$baseUrl/product/register";
  static const String getProducts = "$baseUrl/product/all";
  static const String product = "$baseUrl/product";
  static const String requestVerification =
      "$baseUrl/product/request-verification";
}
