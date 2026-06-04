import 'package:flutter/material.dart';

import '../../core/constants/app_enums.dart';
import '../../data/models/bill_document.dart';
import '../../shared/components/document_editor_screen.dart';

class InvoiceEditorScreen extends StatelessWidget {
  const InvoiceEditorScreen({
    super.key,
    this.initialDocument,
  });

  final BillDocument? initialDocument;

  @override
  Widget build(BuildContext context) {
    return DocumentEditorScreen(
      type: DocumentType.invoice,
      initialDocument: initialDocument,
    );
  }
}
