enum DocumentType { invoice, receipt }

enum PaymentStatus { unpaid, paid, partial }

enum WatermarkPlacement { center, bottomCenter, bottomRight }

enum WatermarkLayout { single, tiled, repeated, wallpaper }

enum ShellDestination {
  home,
  createInvoice,
  createReceipt,
  templates,
  customization,
  elements,
  aiAssistant,
  analytics,
  history,
  profile,
  settings,
  support,
}

enum ChatRole { user, assistant, system }

extension EnumValueX on Enum {
  String get wireName => name;
}

extension DocumentTypeX on DocumentType {
  String get label => this == DocumentType.invoice ? 'Invoice' : 'Receipt';
  String get pluralLabel =>
      this == DocumentType.invoice ? 'Invoices' : 'Receipts';
}

extension WatermarkPlacementX on WatermarkPlacement {
  String get label {
    return switch (this) {
      WatermarkPlacement.center => 'Center',
      WatermarkPlacement.bottomCenter => 'Bottom center',
      WatermarkPlacement.bottomRight => 'Bottom right',
    };
  }
}

extension WatermarkLayoutX on WatermarkLayout {
  String get label {
    return switch (this) {
      WatermarkLayout.single => 'Single mark',
      WatermarkLayout.tiled => 'Tiled full page',
      WatermarkLayout.repeated => 'Repeated full page',
      WatermarkLayout.wallpaper => 'Large center',
    };
  }
}
