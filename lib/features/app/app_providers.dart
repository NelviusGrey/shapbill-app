import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_enums.dart';
import '../../core/services/background_removal_service.dart';
import '../../core/services/document_export_service.dart';
import '../../core/services/email_service.dart';
import '../../core/services/file_asset_service.dart';
import '../../core/services/openai_service.dart';
import '../../core/storage/local_storage_service.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/bill_document.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/document_template.dart';
import '../../data/models/editor_preset.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/documents_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/settings_repository.dart';

const _uuid = Uuid();

final documentsRepositoryProvider = Provider<DocumentsRepository>((ref) {
  return DocumentsRepository(LocalStorageService.documentsBox);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(LocalStorageService.profileBox);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(LocalStorageService.settingsBox);
});

final aiChatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(LocalStorageService.aiChatBox);
});

final supportChatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(LocalStorageService.supportChatBox);
});

final fileAssetServiceProvider = Provider<FileAssetService>((ref) {
  return const FileAssetService();
});

final backgroundRemovalServiceProvider =
    Provider<BackgroundRemovalService>((ref) {
  return BackgroundRemovalService(ref.read(fileAssetServiceProvider));
});

final openAIServiceProvider = Provider<OpenAIService>((ref) {
  return const OpenAIService();
});

final emailServiceProvider = Provider<EmailService>((ref) {
  return const EmailService();
});

final documentExportServiceProvider = Provider<DocumentExportService>((ref) {
  return const DocumentExportService();
});

final shellDestinationProvider =
    StateProvider<ShellDestination>((ref) => ShellDestination.home);

final sidebarExpandedProvider = StateProvider<bool>((ref) => true);

final profileControllerProvider =
    NotifierProvider<ProfileController, UserProfile>(ProfileController.new);

class ProfileController extends Notifier<UserProfile> {
  late final ProfileRepository _repository;

  @override
  UserProfile build() {
    _repository = ref.read(profileRepositoryProvider);
    return _repository.load();
  }

  Future<void> update(UserProfile profile) async {
    state = profile;
    await _repository.save(state);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

final appThemeModeProvider = Provider<ThemeMode>((ref) {
  final modeName = ref.watch(settingsControllerProvider).themeModeName;
  return switch (modeName) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

class SettingsController extends Notifier<AppSettings> {
  late final SettingsRepository _repository;

  @override
  AppSettings build() {
    _repository = ref.read(settingsRepositoryProvider);
    return _repository.load();
  }

  Future<void> _save(AppSettings settings) async {
    state = settings;
    await _repository.save(state);
  }

  Future<void> completeOnboarding() async {
    await _save(state.copyWith(hasSeenOnboarding: true));
  }

  Future<void> login() async {
    await _save(
      state.copyWith(
        hasSeenOnboarding: true,
        isAuthenticated: true,
      ),
    );
  }

  Future<void> logout() async {
    await _save(state.copyWith(isAuthenticated: false));
  }

  Future<void> selectTemplate(String templateId) async {
    await _save(state.copyWith(selectedTemplateId: templateId));
  }

  Future<void> applyPreset(EditorPreset preset) async {
    final saved = [...state.savedPresets];
    final index = saved.indexWhere((item) => item.id == preset.id);
    if (index >= 0) {
      saved[index] = preset;
    } else {
      saved.add(preset);
    }
    await _save(
      state.copyWith(
        activePreset: preset,
        savedPresets: saved,
      ),
    );
  }

  Future<void> setActivePreset(EditorPreset preset) async {
    await _save(state.copyWith(activePreset: preset));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _save(state.copyWith(themeModeName: mode.name));
  }
}

final documentsControllerProvider =
    NotifierProvider<DocumentsController, List<BillDocument>>(
        DocumentsController.new);

class DocumentsController extends Notifier<List<BillDocument>> {
  late final DocumentsRepository _repository;

  @override
  List<BillDocument> build() {
    _repository = ref.read(documentsRepositoryProvider);
    return _repository.loadAll();
  }

  Future<void> upsert(BillDocument document) async {
    await _repository.upsert(document);
    state = _repository.loadAll();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    state = _repository.loadAll();
  }

  Future<void> duplicate(BillDocument document) async {
    final duplicated = document.copyWith(
      id: _uuid.v4(),
      documentNumber: '${document.documentNumber}-COPY',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isDraft: true,
    );
    await upsert(duplicated);
  }
}

final aiChatControllerProvider =
    NotifierProvider<AiChatController, List<ChatMessage>>(AiChatController.new);

class AiChatController extends Notifier<List<ChatMessage>> {
  late final ChatRepository _repository;

  @override
  List<ChatMessage> build() {
    _repository = ref.read(aiChatRepositoryProvider);
    return _repository.load();
  }

  Future<void> saveMessages(List<ChatMessage> messages) async {
    state = messages;
    await _repository.saveAll(state);
  }

  Future<void> addMessage(ChatRole role, String content) async {
    final next = [
      ...state,
      ChatMessage(
        id: _uuid.v4(),
        role: role,
        content: content,
        createdAt: DateTime.now(),
      ),
    ];
    await saveMessages(next);
  }
}

final supportChatControllerProvider =
    NotifierProvider<SupportChatController, List<ChatMessage>>(
        SupportChatController.new);

class SupportChatController extends Notifier<List<ChatMessage>> {
  late final ChatRepository _repository;

  @override
  List<ChatMessage> build() {
    _repository = ref.read(supportChatRepositoryProvider);
    return _repository.load();
  }

  Future<void> saveMessages(List<ChatMessage> messages) async {
    state = messages;
    await _repository.saveAll(state);
  }

  Future<void> addMessage(ChatRole role, String content) async {
    final next = [
      ...state,
      ChatMessage(
        id: _uuid.v4(),
        role: role,
        content: content,
        createdAt: DateTime.now(),
      ),
    ];
    await saveMessages(next);
  }
}

final availableTemplatesProvider = Provider<List<DocumentTemplate>>((ref) {
  return const [
    DocumentTemplate(
      id: 'minimal-pro',
      name: 'Minimal Pro',
      caption: 'Quiet luxury for consultants and teams.',
      accentHex: '#0F9B6F',
      secondaryHex: '#E5F6F0',
    ),
    DocumentTemplate(
      id: 'emerald-business',
      name: 'Emerald Business',
      caption: 'Bold fintech gradients with rich emerald headers.',
      accentHex: '#04614D',
      secondaryHex: '#D7F6EC',
    ),
    DocumentTemplate(
      id: 'luxury-gold',
      name: 'Luxury Gold',
      caption: 'Gold trim for executive-facing work.',
      accentHex: '#B9893F',
      secondaryHex: '#FBF3E2',
    ),
    DocumentTemplate(
      id: 'modern-startup',
      name: 'Modern Startup',
      caption: 'Sharp layouts with fast-moving product energy.',
      accentHex: '#115E59',
      secondaryHex: '#D3FBF4',
    ),
    DocumentTemplate(
      id: 'classic-corporate',
      name: 'Classic Corporate',
      caption: 'Reliable corporate structure with subtle detail.',
      accentHex: '#20414D',
      secondaryHex: '#E4EEF2',
    ),
    DocumentTemplate(
      id: 'creative-freelancer',
      name: 'Creative Freelancer',
      caption: 'A softer creative layout with personality.',
      accentHex: '#7B7A22',
      secondaryHex: '#F7F8D0',
    ),
    DocumentTemplate(
      id: 'retail-receipt',
      name: 'Retail Receipt',
      caption: 'Compact, clean, and ready for quick receipts.',
      accentHex: '#0C7C59',
      secondaryHex: '#D6FAEE',
    ),
    DocumentTemplate(
      id: 'pos-slip-style',
      name: 'POS Slip Style',
      caption: 'Lean ticket layout tailored for POS agents.',
      accentHex: '#3B5D50',
      secondaryHex: '#E6F2ED',
    ),
  ];
});

final dashboardTotalsProvider = Provider<DashboardTotals>((ref) {
  final documents = ref.watch(documentsControllerProvider);
  final now = DateTime.now();
  final monthDocs = documents.where(
    (doc) => doc.issueDate.month == now.month && doc.issueDate.year == now.year,
  );

  final totalValue =
      monthDocs.fold<double>(0, (sum, doc) => sum + doc.grandTotal);
  final invoiceCount =
      documents.where((doc) => doc.type == DocumentType.invoice).length;
  final receiptCount =
      documents.where((doc) => doc.type == DocumentType.receipt).length;
  final unpaidValue = documents
      .where((doc) =>
          doc.type == DocumentType.invoice &&
          doc.paymentStatus != PaymentStatus.paid)
      .fold<double>(0, (sum, doc) => sum + doc.grandTotal);

  return DashboardTotals(
    totalValue: totalValue,
    invoiceCount: invoiceCount,
    receiptCount: receiptCount,
    unpaidValue: unpaidValue,
  );
});

class DashboardTotals {
  const DashboardTotals({
    required this.totalValue,
    required this.invoiceCount,
    required this.receiptCount,
    required this.unpaidValue,
  });

  final double totalValue;
  final int invoiceCount;
  final int receiptCount;
  final double unpaidValue;
}
