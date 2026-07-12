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
  final String blockchainHash;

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
    required this.blockchainHash,
  });
}