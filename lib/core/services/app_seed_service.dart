import 'package:uuid/uuid.dart';

import '../../core/constants/app_enums.dart';
import '../../data/models/bill_document.dart';
import '../../data/models/bill_line_item.dart';
import '../../data/models/custom_field.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/documents_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/settings_repository.dart';

class AppSeedService {
  const AppSeedService({
    required this.documentsRepository,
    required this.profileRepository,
    required this.settingsRepository,
  });

  static const _enableDemoData =
      bool.fromEnvironment('SHAPBILL_ENABLE_DEMO_DATA');

  final DocumentsRepository documentsRepository;
  final ProfileRepository profileRepository;
  final SettingsRepository settingsRepository;

  Future<void> seedIfNeeded() async {
    if (!_enableDemoData) {
      return;
    }

    final settings = settingsRepository.load();
    final profile = profileRepository.load();
    if (profile.email.isEmpty) {
      await profileRepository.save(
        const UserProfile(
          userName: 'Nelson',
          email: 'nelson@shapbill.app',
          businessName: 'ShapBill Studio',
          phoneNumber: '+234 801 234 5678',
          address: 'Lekki, Lagos',
          bankDetails: 'ShapBill Ventures | 0001234567 | Zenith Bank',
        ),
      );
    }

    if (settings.savedPresets.isEmpty) {
      await settingsRepository.save(settingsRepository.load());
    }

    if (documentsRepository.loadAll().isNotEmpty) {
      return;
    }

    const uuid = Uuid();
    final now = DateTime.now();
    await documentsRepository.upsert(
      BillDocument(
        id: uuid.v4(),
        type: DocumentType.invoice,
        documentNumber: 'INV-24001',
        clientName: 'Emeka Okafor',
        clientEmail: 'emeka@novadrop.co',
        clientPhone: '+234 803 111 2233',
        clientAddress: 'Yaba, Lagos',
        issueDate: now.subtract(const Duration(days: 3)),
        dueDate: now.add(const Duration(days: 7)),
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 1)),
        notes: 'Thank you for trusting ShapBill Studio.',
        termsAndConditions:
            '50% upfront for future work. Kindly confirm payment with a screenshot.',
        paymentMethod: 'Bank Transfer',
        bankDetails: 'ShapBill Ventures | 0001234567 | Zenith Bank',
        items: const [
          BillLineItem(
            id: '1',
            name: 'Brand identity design',
            description: 'Logo suite, social kit, and usage guide',
            quantity: 1,
            unitPrice: 150000,
          ),
        ],
        customFields: const [
          CustomField(label: 'Project Lead', value: 'Nelson'),
        ],
        paymentStatus: PaymentStatus.unpaid,
        additionalTax: 11250,
        isDraft: false,
      ),
    );

    await documentsRepository.upsert(
      BillDocument(
        id: uuid.v4(),
        type: DocumentType.receipt,
        documentNumber: 'RCP-24001',
        clientName: 'Bola Foods',
        clientPhone: '+234 809 998 7744',
        issueDate: now.subtract(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
        paymentMethod: 'POS',
        items: const [
          BillLineItem(
            id: '2',
            name: 'POS settlement',
            description: 'Weekend payout',
            quantity: 1,
            unitPrice: 84500,
          ),
        ],
        paymentStatus: PaymentStatus.paid,
        amountPaid: 84500,
        isDraft: false,
      ),
    );
  }
}
