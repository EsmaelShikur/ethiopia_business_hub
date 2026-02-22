// ignore_for_file: unused_import, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../services/business_service.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';

class EditBusinessScreen extends ConsumerStatefulWidget {
  final String businessId;
  const EditBusinessScreen({super.key, required this.businessId});

  @override
  ConsumerState<EditBusinessScreen> createState() => _EditBusinessScreenState();
}

class _EditBusinessScreenState extends ConsumerState<EditBusinessScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _telegramCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  String? _selectedCategory;
  String? _selectedCity;
  bool _isLoading = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadBusiness();
  }

  Future<void> _loadBusiness() async {
    final stream =
        ref.read(businessServiceProvider).getBusinessById(widget.businessId);
    final business = await stream.first;
    if (business != null && mounted) {
      setState(() {
        _nameCtrl.text = business.name;
        _descCtrl.text = business.description;
        _phoneCtrl.text = business.phone ?? '';
        _telegramCtrl.text = business.telegramLink ?? '';
        _addressCtrl.text = business.address ?? '';
        _hoursCtrl.text = business.workingHours ?? '';
        _selectedCategory = business.category;
        _selectedCity = business.city;
        _isInitialized = true;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      await ref
          .read(businessServiceProvider)
          .updateBusiness(widget.businessId, {
        'name': _nameCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'telegramLink': _telegramCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'workingHours': _hoursCtrl.text.trim(),
        'category': _selectedCategory,
        'city': _selectedCity,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Business updated!'),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _phoneCtrl.dispose();
    _telegramCtrl.dispose();
    _addressCtrl.dispose();
    _hoursCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Business'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            child: const Text('Save',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: !_isInitialized
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AuthTextField(
                  controller: _nameCtrl,
                  label: 'Business Name',
                  hint: '',
                  icon: Icons.business_outlined,
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Description',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextFormField(
                        controller: _descCtrl,
                        maxLines: 4,
                        decoration: const InputDecoration(hintText: '')),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Category',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      items: AppConstants.categories
                          .map((cat) => DropdownMenuItem(
                              value: cat['id'],
                              child: Text('${cat['icon']} ${cat['name']}')))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('City',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedCity,
                      items: AppConstants.cities
                          .map((city) =>
                              DropdownMenuItem(value: city, child: Text(city)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCity = v),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AuthTextField(
                    controller: _phoneCtrl,
                    label: 'Phone',
                    hint: '',
                    icon: Icons.phone_outlined),
                const SizedBox(height: 16),
                AuthTextField(
                    controller: _telegramCtrl,
                    label: 'Telegram Link',
                    hint: '',
                    icon: Icons.telegram),
                const SizedBox(height: 16),
                AuthTextField(
                    controller: _addressCtrl,
                    label: 'Address',
                    hint: '',
                    icon: Icons.location_on_outlined),
                const SizedBox(height: 16),
                AuthTextField(
                    controller: _hoursCtrl,
                    label: 'Working Hours',
                    hint: '',
                    icon: Icons.access_time_outlined),
                const SizedBox(height: 32),
                ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    child: const Text('Save Changes')),
                const SizedBox(height: 32),
              ],
            ),
    );
  }
}
