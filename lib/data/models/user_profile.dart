class UserProfile {
  const UserProfile({
    this.userName = '',
    this.email = '',
    this.businessName = '',
    this.businessLogoPath = '',
    this.signaturePath = '',
    this.phoneNumber = '',
    this.address = '',
    this.bankDetails = '',
    this.defaultCurrency = 'NGN',
    this.defaultTaxRate = 7.5,
    this.invoicePrefix = 'INV',
    this.receiptPrefix = 'RCP',
  });

  final String userName;
  final String email;
  final String businessName;
  final String businessLogoPath;
  final String signaturePath;
  final String phoneNumber;
  final String address;
  final String bankDetails;
  final String defaultCurrency;
  final double defaultTaxRate;
  final String invoicePrefix;
  final String receiptPrefix;

  UserProfile copyWith({
    String? userName,
    String? email,
    String? businessName,
    String? businessLogoPath,
    String? signaturePath,
    String? phoneNumber,
    String? address,
    String? bankDetails,
    String? defaultCurrency,
    double? defaultTaxRate,
    String? invoicePrefix,
    String? receiptPrefix,
  }) {
    return UserProfile(
      userName: userName ?? this.userName,
      email: email ?? this.email,
      businessName: businessName ?? this.businessName,
      businessLogoPath: businessLogoPath ?? this.businessLogoPath,
      signaturePath: signaturePath ?? this.signaturePath,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      bankDetails: bankDetails ?? this.bankDetails,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      receiptPrefix: receiptPrefix ?? this.receiptPrefix,
    );
  }

  Map<String, dynamic> toJson() => {
        'userName': userName,
        'email': email,
        'businessName': businessName,
        'businessLogoPath': businessLogoPath,
        'signaturePath': signaturePath,
        'phoneNumber': phoneNumber,
        'address': address,
        'bankDetails': bankDetails,
        'defaultCurrency': defaultCurrency,
        'defaultTaxRate': defaultTaxRate,
        'invoicePrefix': invoicePrefix,
        'receiptPrefix': receiptPrefix,
      };

  factory UserProfile.fromJson(Map<dynamic, dynamic> json) => UserProfile(
        userName: json['userName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        businessName: json['businessName'] as String? ?? '',
        businessLogoPath: json['businessLogoPath'] as String? ?? '',
        signaturePath: json['signaturePath'] as String? ?? '',
        phoneNumber: json['phoneNumber'] as String? ?? '',
        address: json['address'] as String? ?? '',
        bankDetails: json['bankDetails'] as String? ?? '',
        defaultCurrency: json['defaultCurrency'] as String? ?? 'NGN',
        defaultTaxRate: (json['defaultTaxRate'] as num? ?? 7.5).toDouble(),
        invoicePrefix: json['invoicePrefix'] as String? ?? 'INV',
        receiptPrefix: json['receiptPrefix'] as String? ?? 'RCP',
      );
}
