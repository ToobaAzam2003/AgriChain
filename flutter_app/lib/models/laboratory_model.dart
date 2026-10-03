class Laboratory {
  final String laboratoryID;
  final String fullName;
  final String labAccreditationNumber;
  final String labLocation;
  final String contactNumber;

  Laboratory({
    required this.laboratoryID,
    required this.fullName,
    required this.labAccreditationNumber,
    required this.labLocation,
    required this.contactNumber,
  });

  factory Laboratory.fromJson(Map<String, dynamic> json) {
    return Laboratory(
      laboratoryID:
          json['laboratoryID']?.toString() ?? '',
      fullName:
          json['fullName']?.toString() ?? '',
      labAccreditationNumber:
          json['labAccreditationNumber']?.toString() ?? '',
      labLocation:
          json['labLocation']?.toString() ?? '',
      contactNumber:
          json['contactNumber']?.toString() ?? '',
    );
  }
}