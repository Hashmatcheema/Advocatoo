import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/profile_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/feedback_overlay.dart';
import 'profile_photo_io.dart'
    if (dart.library.html) 'profile_photo_stub.dart'
    as photo;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _barNumberController = TextEditingController();
  final _specialisationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _cnicController = TextEditingController();
  bool _loading = true;
  bool _dirty = false;
  String? _photoPath;
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barNumberController.dispose();
    _specialisationController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cnicController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final profile = await ProfileService.instance.getProfile();
    if (mounted) {
      setState(() {
        _nameController.text = profile.name;
        _barNumberController.text = profile.barNumber;
        _specialisationController.text = profile.specialisation;
        _phoneController.text = profile.phone;
        _emailController.text = profile.email;
        _cnicController.text = profile.cnic;
        _photoPath = profile.photoPath;
        _loading = false;
      });
    }
  }

  Future<void> _pickPhoto() async {
    if (kIsWeb) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final XFile? file = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;
    final path = await photo.profileSavePickedFile(file.path);
    if (mounted && path != null) {
      setState(() => _photoPath = path);
      _dirty = true;
    }
  }

  Future<void> _save() async {
    final profile = ProfileData(
      name: _nameController.text.trim(),
      barNumber: _barNumberController.text.trim(),
      specialisation: _specialisationController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      cnic: _cnicController.text.trim(),
      photoPath: _photoPath,
    );
    await ProfileService.instance.saveProfile(profile);
    if (mounted) {
      setState(() => _dirty = false);
      showSuccessFeedback(context, 'Profile saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('You have unsaved changes.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Keep'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Discard'),
              ),
            ],
          ),
        );
        if (ok == true && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          actions: [TextButton(onPressed: _save, child: const Text('Save'))],
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: colorScheme.primaryContainer,
                  backgroundImage: photo.profileImageProvider(_photoPath),
                  child: !photo.profileHasPhoto(_photoPath)
                      ? Icon(
                          Icons.person,
                          size: 48,
                          color: colorScheme.onPrimaryContainer,
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Tap to change photo',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildField(
              controller: _nameController,
              label: 'Full name',
              icon: Icons.person_outline,
              onChanged: () => setState(() => _dirty = true),
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _barNumberController,
              label: 'Bar Council enrollment number',
              icon: Icons.badge_outlined,
              onChanged: () => setState(() => _dirty = true),
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _specialisationController,
              label: 'Specialisation',
              hint: 'e.g. Criminal, Civil',
              icon: Icons.work_outline,
              onChanged: () => setState(() => _dirty = true),
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _phoneController,
              label: 'Phone',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              onChanged: () => setState(() => _dirty = true),
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _emailController,
              label: 'Email',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              onChanged: () => setState(() => _dirty = true),
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _cnicController,
              label: 'CNIC (for Court Sync)',
              hint: '12345-1234567-1',
              icon: Icons.badge_outlined,
              keyboardType: TextInputType.number,
              inputFormatters: [
                CnicInputFormatter(),
                LengthLimitingTextInputFormatter(15),
              ],
              helperText:
                  'Used to fetch your hearings from LHC and DSJ Punjab automatically.',
              onChanged: () => setState(() => _dirty = true),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    String? hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? helperText,
    required VoidCallback onChanged,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: 20),
          helperText: helperText,
          helperMaxLines: 2,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onChanged: (_) => onChanged(),
      ),
    );
  }
}
