
class Product {
  final String id;
  final String productName;
  final String category;
  final String producerID;
  final String producerName;
  final String farmLocation;
  final String harvestDate;
  final String description;
  final String organicStatus;
  final String laboratoryID;
  final String laboratoryName;
  final String testResult;
  final String labRemarks;
  final String certificationDate;
  final String blockchainHash;

  final List<Map<String, dynamic>> failureReasons;

  Product({
    required this.id,
    required this.productName,
    required this.category,
    required this.producerID,
    required this.producerName,
    required this.farmLocation,
    required this.harvestDate,
    required this.description,
    required this.organicStatus,
    this.laboratoryID = '',
    this.laboratoryName = '',
    this.testResult = '',
    this.labRemarks = '',
    this.certificationDate = '',
    this.blockchainHash = '',
    this.failureReasons = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawFailureReasons = json['failureReasons'];

    return Product(
      id: json['_id']?.toString() ??
          json['id']?.toString() ??
          '',

      productName: json['productName']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      producerID: json['producerID']?.toString() ?? '',
      producerName: json['producerName']?.toString() ?? '',
      farmLocation: json['farmLocation']?.toString() ?? '',
      harvestDate: json['harvestDate']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      organicStatus: json['organicStatus']?.toString() ?? 'Pending',

      laboratoryID: json['laboratoryID']?.toString() ?? '',
      laboratoryName: json['laboratoryName']?.toString() ?? '',
      testResult: json['testResult']?.toString() ?? '',
      labRemarks: json['labRemarks']?.toString() ?? '',
      certificationDate:
          json['certificationDate']?.toString() ?? '',
      blockchainHash: json['blockchainHash']?.toString() ?? '',

      failureReasons: rawFailureReasons is List
          ? rawFailureReasons
              .whereType<Map>()
              .map(
                (item) => Map<String, dynamic>.from(item),
              )
              .toList()
          : [],
    );
  }
}
