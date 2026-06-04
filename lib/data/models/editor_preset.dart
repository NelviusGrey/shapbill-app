import '../../core/constants/app_enums.dart';

class EditorPreset {
  const EditorPreset({
    required this.id,
    required this.name,
    required this.accentColorHex,
    required this.backgroundColorHex,
    this.fontFamily = 'Manrope',
    this.spacingScale = 1,
    this.borderRadius = 28,
    this.headerStyle = 'Split Banner',
    this.footerStyle = 'Balanced Footer',
    this.logoPlacement = 'Top Left',
    this.signaturePlacement = 'Bottom Right',
    this.backgroundStyle = 'Aurora Fade',
    this.paperSize = 'A4',
    this.showNotes = true,
    this.showTerms = true,
    this.showBankDetails = true,
    this.showSignature = true,
    this.showDueDate = true,
    this.showWatermark = true,
    this.useUploadedLogoWatermark = true,
    this.watermarkOpacity = 0.12,
    this.watermarkScale = 0.26,
    this.watermarkLayout = WatermarkLayout.single,
    this.watermarkPlacement = WatermarkPlacement.bottomRight,
  });

  final String id;
  final String name;
  final String accentColorHex;
  final String backgroundColorHex;
  final String fontFamily;
  final double spacingScale;
  final double borderRadius;
  final String headerStyle;
  final String footerStyle;
  final String logoPlacement;
  final String signaturePlacement;
  final String backgroundStyle;
  final String paperSize;
  final bool showNotes;
  final bool showTerms;
  final bool showBankDetails;
  final bool showSignature;
  final bool showDueDate;
  final bool showWatermark;
  final bool useUploadedLogoWatermark;
  final double watermarkOpacity;
  final double watermarkScale;
  final WatermarkLayout watermarkLayout;
  final WatermarkPlacement watermarkPlacement;

  EditorPreset copyWith({
    String? id,
    String? name,
    String? accentColorHex,
    String? backgroundColorHex,
    String? fontFamily,
    double? spacingScale,
    double? borderRadius,
    String? headerStyle,
    String? footerStyle,
    String? logoPlacement,
    String? signaturePlacement,
    String? backgroundStyle,
    String? paperSize,
    bool? showNotes,
    bool? showTerms,
    bool? showBankDetails,
    bool? showSignature,
    bool? showDueDate,
    bool? showWatermark,
    bool? useUploadedLogoWatermark,
    double? watermarkOpacity,
    double? watermarkScale,
    WatermarkLayout? watermarkLayout,
    WatermarkPlacement? watermarkPlacement,
  }) {
    return EditorPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      backgroundColorHex: backgroundColorHex ?? this.backgroundColorHex,
      fontFamily: fontFamily ?? this.fontFamily,
      spacingScale: spacingScale ?? this.spacingScale,
      borderRadius: borderRadius ?? this.borderRadius,
      headerStyle: headerStyle ?? this.headerStyle,
      footerStyle: footerStyle ?? this.footerStyle,
      logoPlacement: logoPlacement ?? this.logoPlacement,
      signaturePlacement: signaturePlacement ?? this.signaturePlacement,
      backgroundStyle: backgroundStyle ?? this.backgroundStyle,
      paperSize: paperSize ?? this.paperSize,
      showNotes: showNotes ?? this.showNotes,
      showTerms: showTerms ?? this.showTerms,
      showBankDetails: showBankDetails ?? this.showBankDetails,
      showSignature: showSignature ?? this.showSignature,
      showDueDate: showDueDate ?? this.showDueDate,
      showWatermark: showWatermark ?? this.showWatermark,
      useUploadedLogoWatermark: useUploadedLogoWatermark ?? this.useUploadedLogoWatermark,
      watermarkOpacity: watermarkOpacity ?? this.watermarkOpacity,
      watermarkScale: watermarkScale ?? this.watermarkScale,
      watermarkLayout: watermarkLayout ?? this.watermarkLayout,
      watermarkPlacement: watermarkPlacement ?? this.watermarkPlacement,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'accentColorHex': accentColorHex,
        'backgroundColorHex': backgroundColorHex,
        'fontFamily': fontFamily,
        'spacingScale': spacingScale,
        'borderRadius': borderRadius,
        'headerStyle': headerStyle,
        'footerStyle': footerStyle,
        'logoPlacement': logoPlacement,
        'signaturePlacement': signaturePlacement,
        'backgroundStyle': backgroundStyle,
        'paperSize': paperSize,
        'showNotes': showNotes,
        'showTerms': showTerms,
        'showBankDetails': showBankDetails,
        'showSignature': showSignature,
        'showDueDate': showDueDate,
        'showWatermark': showWatermark,
        'useUploadedLogoWatermark': useUploadedLogoWatermark,
        'watermarkOpacity': watermarkOpacity,
        'watermarkScale': watermarkScale,
        'watermarkLayout': watermarkLayout.name,
        'watermarkPlacement': watermarkPlacement.name,
      };

  factory EditorPreset.fromJson(Map<dynamic, dynamic> json) => EditorPreset(
        id: json['id'] as String? ?? 'emerald-preset',
        name: json['name'] as String? ?? 'Emerald Studio',
        accentColorHex: json['accentColorHex'] as String? ?? '#0F9B6F',
        backgroundColorHex: json['backgroundColorHex'] as String? ?? '#F9FBFA',
        fontFamily: json['fontFamily'] as String? ?? 'Manrope',
        spacingScale: (json['spacingScale'] as num? ?? 1).toDouble(),
        borderRadius: (json['borderRadius'] as num? ?? 28).toDouble(),
        headerStyle: json['headerStyle'] as String? ?? 'Split Banner',
        footerStyle: json['footerStyle'] as String? ?? 'Balanced Footer',
        logoPlacement: json['logoPlacement'] as String? ?? 'Top Left',
        signaturePlacement: json['signaturePlacement'] as String? ?? 'Bottom Right',
        backgroundStyle: json['backgroundStyle'] as String? ?? 'Aurora Fade',
        paperSize: json['paperSize'] as String? ?? 'A4',
        showNotes: json['showNotes'] as bool? ?? true,
        showTerms: json['showTerms'] as bool? ?? true,
        showBankDetails: json['showBankDetails'] as bool? ?? true,
        showSignature: json['showSignature'] as bool? ?? true,
        showDueDate: json['showDueDate'] as bool? ?? true,
        showWatermark: json['showWatermark'] as bool? ?? true,
        useUploadedLogoWatermark: json['useUploadedLogoWatermark'] as bool? ?? true,
        watermarkOpacity: (json['watermarkOpacity'] as num? ?? 0.12).toDouble(),
        watermarkScale: (json['watermarkScale'] as num? ?? 0.26).toDouble(),
        watermarkLayout: WatermarkLayout.values.firstWhere(
          (value) => value.name == json['watermarkLayout'],
          orElse: () => WatermarkLayout.single,
        ),
        watermarkPlacement: WatermarkPlacement.values.firstWhere(
          (value) => value.name == json['watermarkPlacement'],
          orElse: () => WatermarkPlacement.bottomRight,
        ),
      );
}
