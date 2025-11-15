class SignatureCreateModel {
  final String documentType;
  final int documentId;
  final String signerName;
  final String signerEmail;
  final String signatureData;
  final String verificationCode;
  final String signatureMethod;
  final DateTime? createdAt;

  SignatureCreateModel({
    required this.documentType,
    required this.documentId,
    required this.signerName,
    required this.signerEmail,
    required this.signatureData,
    required this.verificationCode,
    required this.signatureMethod,
    this.createdAt,
  });

  factory SignatureCreateModel.fromJson(Map<String, dynamic> json) {
    return SignatureCreateModel(
      documentType: json['documentType'] as String,
      documentId: json['documentId'] as int,
      signerName: json['signerName'] as String,
      signerEmail: json['signerEmail'] as String,
      signatureData: json['signatureData'] as String,
      verificationCode: json['verificationCode'] as String,
      signatureMethod: json['signatureMethod'] as String,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'documentType': documentType,
      'documentId': documentId,
      'signerName': signerName,
      'signerEmail': signerEmail,
      'signatureData': signatureData,
      'verificationCode': verificationCode,
      'signatureMethod': signatureMethod,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

class Signature {
  final int id;
  final String documentType;
  final int documentId;
  final String signerName;
  final String signerEmail;
  final String signatureData;
  final String verificationCode;
  final String signatureMethod;
  final DateTime createdAt;
  final DateTime? verifiedAt;

  Signature({
    required this.id,
    required this.documentType,
    required this.documentId,
    required this.signerName,
    required this.signerEmail,
    required this.signatureData,
    required this.verificationCode,
    required this.signatureMethod,
    required this.createdAt,
    this.verifiedAt,
  });

  factory Signature.fromJson(Map<String, dynamic> json) {
    return Signature(
      id: json['id'] as int,
      documentType: json['documentType'] as String,
      documentId: json['documentId'] as int,
      signerName: json['signerName'] as String,
      signerEmail: json['signerEmail'] as String,
      signatureData: json['signatureData'] as String,
      verificationCode: json['verificationCode'] as String,
      signatureMethod: json['signatureMethod'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.parse(json['verifiedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'documentType': documentType,
      'documentId': documentId,
      'signerName': signerName,
      'signerEmail': signerEmail,
      'signatureData': signatureData,
      'verificationCode': verificationCode,
      'signatureMethod': signatureMethod,
      'createdAt': createdAt.toIso8601String(),
      'verifiedAt': verifiedAt?.toIso8601String(),
    };
  }
}
