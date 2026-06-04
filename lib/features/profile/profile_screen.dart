import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/section_header.dart';
import '../app/app_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _picker = ImagePicker();
  late final TextEditingController _userNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _businessNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _bankController;
  late final TextEditingController _currencyController;
  late final TextEditingController _taxController;
  late final TextEditingController _invoicePrefixController;
  late final TextEditingController _receiptPrefixController;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileControllerProvider);
    _userNameController = TextEditingController(text: profile.userName);
    _emailController = TextEditingController(text: profile.email);
    _businessNameController = TextEditingController(text: profile.businessName);
    _phoneController = TextEditingController(text: profile.phoneNumber);
    _addressController = TextEditingController(text: profile.address);
    _bankController = TextEditingController(text: profile.bankDetails);
    _currencyController = TextEditingController(text: profile.defaultCurrency);
    _taxController = TextEditingController(text: '${profile.defaultTaxRate}');
    _invoicePrefixController =
        TextEditingController(text: profile.invoicePrefix);
    _receiptPrefixController =
        TextEditingController(text: profile.receiptPrefix);
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _businessNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _bankController.dispose();
    _currencyController.dispose();
    _taxController.dispose();
    _invoicePrefixController.dispose();
    _receiptPrefixController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(
          title: 'Profile',
          subtitle:
              'Manage your business identity, banking details, branding files, and document defaults.',
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Launch access',
                      style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'All ShapBill tools are available in this launch build. Add payment links to invoices when you want customers to pay you.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(label: 'User name', controller: _userNameController),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'Email',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'Business name', controller: _businessNameController),
              const SizedBox(height: 12),
              AppTextField(label: 'Phone number', controller: _phoneController),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'Address',
                  controller: _addressController,
                  maxLines: 2),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'Bank account details',
                  controller: _bankController,
                  maxLines: 2),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: AppTextField(
                          label: 'Default currency',
                          controller: _currencyController)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: AppTextField(
                          label: 'Default tax / VAT',
                          controller: _taxController)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: AppTextField(
                          label: 'Invoice prefix',
                          controller: _invoicePrefixController)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: AppTextField(
                          label: 'Receipt prefix',
                          controller: _receiptPrefixController)),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _UploadCard(
                    title: 'Business logo',
                    filePath: profile.businessLogoPath,
                    onUpload: () => _pickAndStoreAsset(
                        assetType: 'logo', removeBackground: false),
                    onUploadClean: () => _pickAndStoreAsset(
                        assetType: 'logo', removeBackground: true),
                  ),
                  _UploadCard(
                    title: 'Signature',
                    filePath: profile.signaturePath,
                    onUpload: () => _pickAndStoreAsset(
                        assetType: 'signature', removeBackground: false),
                    onUploadClean: () => _pickAndStoreAsset(
                        assetType: 'signature', removeBackground: true),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Save profile',
                onPressed: _saveProfile,
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Logout',
                style: PrimaryButtonStyle.ghost,
                onPressed: () =>
                    ref.read(settingsControllerProvider.notifier).logout(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _saveProfile() async {
    final current = ref.read(profileControllerProvider);
    final updated = current.copyWith(
      userName: _userNameController.text.trim(),
      email: _emailController.text.trim(),
      businessName: _businessNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      bankDetails: _bankController.text.trim(),
      defaultCurrency: _currencyController.text.trim().toUpperCase(),
      defaultTaxRate:
          double.tryParse(_taxController.text.trim()) ?? current.defaultTaxRate,
      invoicePrefix: _invoicePrefixController.text.trim(),
      receiptPrefix: _receiptPrefixController.text.trim(),
    );
    await ref.read(profileControllerProvider.notifier).update(updated);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile saved.')));
    }
  }

  Future<void> _pickAndStoreAsset({
    required String assetType,
    required bool removeBackground,
  }) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) {
      return;
    }

    final cleanedPath = removeBackground
        ? await ref.read(backgroundRemovalServiceProvider).processUpload(
              picked.path,
              assetType: assetType,
            )
        : await ref.read(fileAssetServiceProvider).persistFile(
              picked.path,
              folderName: '${assetType}_uploads',
            );
    final current = ref.read(profileControllerProvider);
    final updated = assetType == 'logo'
        ? current.copyWith(businessLogoPath: cleanedPath)
        : current.copyWith(signaturePath: cleanedPath);
    await ref.read(profileControllerProvider.notifier).update(updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            removeBackground
                ? '${assetType[0].toUpperCase()}${assetType.substring(1)} cleaned and saved. Best results come from light, plain backgrounds.'
                : '${assetType[0].toUpperCase()}${assetType.substring(1)} saved locally.',
          ),
        ),
      );
    }
  }
}

class _UploadCard extends StatelessWidget {
  const _UploadCard({
    required this.title,
    required this.filePath,
    required this.onUpload,
    required this.onUploadClean,
  });

  final String title;
  final String filePath;
  final VoidCallback onUpload;
  final VoidCallback onUploadClean;

  @override
  Widget build(BuildContext context) {
    final exists = filePath.isNotEmpty && File(filePath).existsSync();
    return Container(
      width: 180,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.54),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          if (exists)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(filePath),
                height: 90,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              height: 90,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppColors.softGray,
              ),
              child:
                  const Center(child: Icon(Icons.add_photo_alternate_rounded)),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(label: const Text('Upload'), onPressed: onUpload),
              ActionChip(
                  label: const Text('Upload + Clean'),
                  onPressed: onUploadClean),
            ],
          ),
        ],
      ),
    );
  }
}
