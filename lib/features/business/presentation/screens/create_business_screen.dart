// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../services/business_service.dart';
import '../../../../models/models.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';

class CreateBusinessScreen extends ConsumerStatefulWidget {
  const CreateBusinessScreen({super.key});

  @override
  ConsumerState<CreateBusinessScreen> createState() =>
      _CreateBusinessScreenState();
}

class _CreateBusinessScreenState extends ConsumerState<CreateBusinessScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _telegramCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();

  String? _selectedCategory;
  String? _selectedCity;
  File? _logoFile;
  File? _coverFile;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    _phoneCtrl.dispose();
    _telegramCtrl.dispose();
    _websiteCtrl.dispose();
    _addressCtrl.dispose();
    _hoursCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 400,
    );
    if (image != null) setState(() => _logoFile = File(image.path));
  }

  Future<void> _pickCover() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 800,
    );
    if (image != null) setState(() => _coverFile = File(image.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }
    if (_selectedCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a city')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final businessService = ref.read(businessServiceProvider);

      String? logoUrl;
      String? coverUrl;

      if (_logoFile != null) {
        logoUrl = await businessService.uploadImage(
          _logoFile!,
          AppConstants.businessLogosPath,
        );
      }

      if (_coverFile != null) {
        coverUrl = await businessService.uploadImage(
          _coverFile!,
          AppConstants.businessCoversPath,
        );
      }

      final business = BusinessModel(
        id: '',
        ownerId: userId,
        name: _nameCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        category: _selectedCategory!,
        city: _selectedCity!,
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        telegramLink: _telegramCtrl.text.trim().isEmpty
            ? null
            : _telegramCtrl.text.trim(),
        website:
            _websiteCtrl.text.trim().isEmpty ? null : _websiteCtrl.text.trim(),
        logoUrl: logoUrl,
        coverUrl: coverUrl,
        address:
            _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
        workingHours:
            _hoursCtrl.text.trim().isEmpty ? null : _hoursCtrl.text.trim(),
        createdAt: DateTime.now(),
      );

      await businessService.createBusiness(business);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '🎉 Business submitted for review! Admin will approve it soon.',
            ),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: AppTheme.primaryRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Business'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Cover image
            GestureDetector(
              onTap: _pickCover,
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  image: _coverFile != null
                      ? DecorationImage(
                          image: FileImage(_coverFile!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _coverFile == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined,
                              size: 36, color: AppTheme.primaryGreen),
                          SizedBox(height: 8),
                          Text(
                            'Add Cover Image',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
            ).animate().fadeIn(),

            const SizedBox(height: 16),

            // Logo
            Row(
              children: [
                GestureDetector(
                  onTap: _pickLogo,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      image: _logoFile != null
                          ? DecorationImage(
                              image: FileImage(_logoFile!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _logoFile == null
                        ? const Icon(Icons.store,
                            color: AppTheme.primaryGreen, size: 32)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Business Logo',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tap the square to upload your logo',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 50.ms),

            const SizedBox(height: 24),

            AuthTextField(
              controller: _nameCtrl,
              label: 'Business Name *',
              hint: 'e.g. Habesha Restaurant',
              icon: Icons.business_outlined,
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ).animate().fadeIn(delay: 100.ms),

            const SizedBox(height: 16),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Description *',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionCtrl,
                  maxLines: 4,
                  maxLength: AppConstants.maxDescriptionLength,
                  decoration: const InputDecoration(
                    hintText: 'Tell customers about your business...',
                  ),
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                ),
              ],
            ).animate().fadeIn(delay: 130.ms),

            const SizedBox(height: 16),

            // Category dropdown
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Category *',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration:
                      const InputDecoration(hintText: 'Select category'),
                  items: AppConstants.categories
                      .map((cat) => DropdownMenuItem(
                            value: cat['id'],
                            child: Text('${cat['icon']} ${cat['name']}'),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v),
                  validator: (v) => v == null ? 'Select a category' : null,
                ),
              ],
            ).animate().fadeIn(delay: 160.ms),

            const SizedBox(height: 16),

            // City dropdown
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'City *',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedCity,
                  decoration: const InputDecoration(hintText: 'Select city'),
                  items: AppConstants.cities
                      .map((city) => DropdownMenuItem(
                            value: city,
                            child: Text(city),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCity = v),
                  validator: (v) => v == null ? 'Select a city' : null,
                ),
              ],
            ).animate().fadeIn(delay: 190.ms),

            const SizedBox(height: 16),

            AuthTextField(
              controller: _phoneCtrl,
              label: 'Phone Number',
              hint: '+251 9xx xxx xxx',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ).animate().fadeIn(delay: 220.ms),

            const SizedBox(height: 16),

            AuthTextField(
              controller: _telegramCtrl,
              label: 'Telegram Link',
              hint: 'https://t.me/yourusername',
              icon: Icons.telegram,
            ).animate().fadeIn(delay: 250.ms),

            const SizedBox(height: 16),

            AuthTextField(
              controller: _websiteCtrl,
              label: 'Website',
              hint: 'https://yourwebsite.com',
              icon: Icons.language_outlined,
              keyboardType: TextInputType.url,
            ).animate().fadeIn(delay: 280.ms),

            const SizedBox(height: 16),

            AuthTextField(
              controller: _addressCtrl,
              label: 'Address',
              hint: 'Street, neighborhood...',
              icon: Icons.location_on_outlined,
            ).animate().fadeIn(delay: 310.ms),

            const SizedBox(height: 16),

            AuthTextField(
              controller: _hoursCtrl,
              label: 'Working Hours',
              hint: 'Mon-Sat: 8am - 6pm',
              icon: Icons.access_time_outlined,
            ).animate().fadeIn(delay: 340.ms),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryYellow.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppTheme.primaryYellow.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline,
                      color: AppTheme.accentGold, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your business will be reviewed by an admin before going live.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 370.ms),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text('Submit Business'),
            ).animate().fadeIn(delay: 400.ms),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
