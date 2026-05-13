// ignore_for_file: prefer_final_fields

import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../common_widgets/app_colors.dart';
import '../../common_widgets/app_text_styles.dart';
import '../../services/idea_service.dart';
import '../../services/storage_service.dart';
import '../../models/idea_model.dart';
import '../../aws/aws_fields.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class AddIdeaScreen extends StatefulWidget {
  const AddIdeaScreen({super.key});

  @override
  State<AddIdeaScreen> createState() => _AddIdeaScreenState();
}

class _AddIdeaScreenState extends State<AddIdeaScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _conceptController = TextEditingController();
  final IdeaService _ideaService = IdeaService();
  final ImagePicker _imagePicker = ImagePicker();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final StorageService _storageService = StorageService();

  String? _selectedPlatform;
  String? _selectedFormat;
  List<String> _tags = ['Strategy', 'Content', 'Growth'];
  String _selectedDuration = '5 mins';
  String _selectedLanguage = 'English';
  List<ChecklistItem> _checklist = [];
  File? _pickedThumbnail;
  bool _isSaving = false;
  bool _isListening = false;
  final TextEditingController _checklistController = TextEditingController();

  List<String> _platforms = ['LinkedIn', 'Instagram', 'Threads'];
  List<String> _formats = ['Post', 'Thread', 'Carousel', 'Short'];
  List<String> _durations = [
    '1 min',
    '3 mins',
    '5 mins',
    '10 mins',
    '15 mins',
    '30 mins',
    '60 mins',
  ];
  List<String> _languages = ['English', 'Spanish', 'French', 'Hindi'];

  @override
  void initState() {
    super.initState();
    _loadDefaults();
  }

  Future<void> _loadDefaults() async {
    final platform = await _storageService.getDefaultPlatform();
    final format = await _storageService.getDefaultContentType();
    final language = await _storageService.getDefaultLanguage();

    if (mounted) {
      setState(() {
        _selectedPlatform = platform ?? 'LinkedIn';
        _selectedFormat = format ?? 'Post';
        if (language != null) _selectedLanguage = language;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _conceptController.dispose();
    _checklistController.dispose();
    super.dispose();
  }

  Future<void> _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) {
          if (val == 'done' || val == 'notListening') {
            setState(() => _isListening = false);
          }
        },
        onError: (val) => setState(() => _isListening = false),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) => setState(() {
            if (val.recognizedWords.isNotEmpty) {
              _conceptController.text = val.recognizedWords;
            }
          }),
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 5),
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.dictation,
        );
      } else {
        setState(() => _isListening = false);
        _showPermissionDenied();
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _showPermissionDenied() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Speech recognition not available or permission denied.'),
        backgroundColor: AppColors.error,
      ),
    );
  }

  Future<String?> _uploadThumbnail() async {
    if (_pickedThumbnail == null) return null;
    try {
      final String fileName =
          "thumb_${FirebaseAuth.instance.currentUser?.uid}_${DateTime.now().millisecondsSinceEpoch}.png";
      final String? uploadedName = await uploadImageToAWS(
        file: _pickedThumbnail!,
        fileName: fileName,
      );
      if (uploadedName != null) {
        return getUrlForUserUploadedImage(uploadedName);
      }
    } catch (e) {
      debugPrint('Error uploading thumbnail: $e');
    }
    return null;
  }

  void _saveIdea() async {
    if (_titleController.text.trim().isEmpty &&
        _conceptController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title or concept')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      String? thumbnailUrl = await _uploadThumbnail();

      final now = DateTime.now();
      final idea = Idea(
        id: _ideaService.generateNewId(),
        title: _titleController.text.trim(),
        text: _conceptController.text.trim(),
        platform: _selectedPlatform,
        contentType: _selectedFormat,
        tags: _tags,
        duration: _selectedDuration,
        language: _selectedLanguage,
        checklist: _checklist,
        thumbnailUrl: thumbnailUrl,
        createdAt: now,
        updatedAt: now,
        status: IdeaStatus.unplanned,
      );
      await _ideaService.saveIdea(idea);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _showImageSourceDialog() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Select Thumbnail Source',
              style: AppTextStyles.h6.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const SizedBox(width: 24),
                Expanded(
                  child: _buildImageSourceOption(
                    icon: CupertinoIcons.camera_fill,
                    title: 'Camera',
                    onTap: () => Navigator.pop(context, ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildImageSourceOption(
                    icon: CupertinoIcons.photo_fill,
                    title: 'Gallery',
                    onTap: () => Navigator.pop(context, ImageSource.gallery),
                  ),
                ),
                const SizedBox(width: 24),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );

    if (source != null) {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() => _pickedThumbnail = File(image.path));
      }
    }
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Add idea',
          style: AppTextStyles.h5.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: _buildMainInputContainer(),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: _buildSectionHeader('SELECT PLATFORM'),
            ),
            const SizedBox(height: 12),
            _buildPlatformChips(),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: _buildSectionHeader('CONTENT FORMAT'),
            ),
            const SizedBox(height: 12),
            _buildFormatChips(),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('THUMBNAIL REFERENCE'),
                  const SizedBox(height: 12),
                  _buildThumbnailPlaceholder(),
                  const SizedBox(height: 32),
                  _buildSectionHeader('TAGS'),
                  const SizedBox(height: 12),
                  _buildTagChips(),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownField(
                          'DURATION',
                          _selectedDuration,
                          _durations,
                          (val) => setState(() => _selectedDuration = val!),
                          onAdd: () => _showAddItemDialog(
                            'Add Duration (mins)',
                            (val) => setState(() {
                              final newItem = '$val mins';
                              if (!_durations.contains(newItem)) {
                                _durations.add(newItem);
                              }
                              _selectedDuration = newItem;
                            }),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDropdownField(
                          'LANGUAGE',
                          _selectedLanguage,
                          _languages,
                          (val) => setState(() => _selectedLanguage = val!),
                          onAdd: () => _showAddItemDialog(
                            'Add Language',
                            (val) => setState(() {
                              if (!_languages.contains(val)) {
                                _languages.add(val);
                              }
                              _selectedLanguage = val;
                            }),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSectionHeader('CHECKLIST'),
                      Text(
                        '${_checklist.where((e) => e.isDone).length} TASKS',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textTertiary,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildChecklistSection(),
                  const SizedBox(height: 32),
                  // Removed Save Idea button from here to move it to bottomNavigationBar
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
          child: _buildSaveButton(),
        ),
      ),
    );
  }

  Widget _buildMainInputContainer() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border.withOpacity(AppColors.isDark ? 0.3 : 1.0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(AppColors.isDark ? 0.2 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: _titleController,
            style: AppTextStyles.h4.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              hintText: 'Idea Title...',
              hintStyle: AppTextStyles.h4.copyWith(
                color: AppColors.textTertiary.withOpacity(0.5),
              ),
              border: InputBorder.none,
            ),
          ),
          Divider(color: AppColors.border, height: 32),
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              TextField(
                controller: _conceptController,
                maxLines: 6,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: "What's the main concept or script outline?",
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                  border: InputBorder.none,
                ),
              ),
              GestureDetector(
                onTap: _listen,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8, right: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isListening
                        ? AppColors.error.withOpacity(0.2)
                        : AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _isListening
                            ? AppColors.error.withOpacity(0.4)
                            : Colors.black.withOpacity(0.2),
                        blurRadius: _isListening ? 12 : 8,
                        spreadRadius: _isListening ? 2 : 0,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isListening
                        ? CupertinoIcons.stop_fill
                        : CupertinoIcons.mic_fill,
                    color: _isListening ? AppColors.error : AppColors.success,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.caption.copyWith(
        color: AppColors.textTertiary,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildPlatformChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          ..._platforms.map(
            (p) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _buildChoiceChip(p, _selectedPlatform == p, (selected) {
                setState(() => _selectedPlatform = p);
              }),
            ),
          ),
          _buildAddChip(() {
            _showAddItemDialog('Add Platform', (val) {
              setState(() {
                _platforms.add(val);
                _selectedPlatform = val;
              });
            });
          }),
        ],
      ),
    );
  }

  Widget _buildFormatChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          ..._formats.map(
            (f) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _buildChoiceChip(f, _selectedFormat == f, (selected) {
                setState(() => _selectedFormat = f);
              }),
            ),
          ),
          _buildAddChip(() {
            _showAddItemDialog('Add Format', (val) {
              setState(() {
                _formats.add(val);
                _selectedFormat = val;
              });
            });
          }),
        ],
      ),
    );
  }

  Widget _buildChoiceChip(
    String label,
    bool isSelected,
    Function(bool) onSelected,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.cardBackground,
      labelStyle: TextStyle(
        color: isSelected ? Colors.black87 : AppColors.textSecondary,
        fontWeight: FontWeight.bold,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide(
        color: isSelected ? Colors.transparent : AppColors.border,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildAddChip(VoidCallback onTap) {
    return ActionChip(
      onPressed: onTap,
      label: Icon(Icons.add, size: 20, color: AppColors.primary),
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildThumbnailPlaceholder() {
    return InkWell(
      onTap: _showImageSourceDialog,
      borderRadius: BorderRadius.circular(8),
      child: DottedBorder(
        color: AppColors.border,
        strokeWidth: 2,
        dashPattern: const [6, 6],
        borderType: BorderType.RRect,
        radius: const Radius.circular(8),
        padding: EdgeInsets.zero,
        child: Container(
          width: double.infinity,
          constraints: _pickedThumbnail == null
              ? const BoxConstraints(minHeight: 180)
              : null,
          decoration: BoxDecoration(
            color: AppColors.cardBackground.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _pickedThumbnail != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    children: [
                      Image.file(
                        _pickedThumbnail!,
                        fit: BoxFit.fitWidth,
                        width: double.infinity,
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.camera_rotate,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min, // Added to allow wrapping
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        CupertinoIcons.photo_fill_on_rectangle_fill,
                        color: AppColors.textTertiary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Add Thumbnail',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildTagChips() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        ..._tags.map(
          (tag) => _buildTagChip('#$tag', true, () {
            setState(() => _tags.remove(tag));
          }),
        ),
        _buildTagChip('New Tag', false, () {
          _showAddTagDialog();
        }),
      ],
    );
  }

  Widget _buildTagChip(String label, bool isRemovable, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isRemovable)
              Icon(Icons.add, size: 16, color: AppColors.textTertiary),
            if (!isRemovable) const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isRemovable
                    ? AppColors.textSecondary
                    : AppColors.textTertiary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isRemovable) const SizedBox(width: 8),
            if (isRemovable)
              Icon(Icons.close, size: 14, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged, {
    VoidCallback? onAdd,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(label),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: AppColors.cardBackground,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.textTertiary,
              ),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              items: [
                ...items.map((e) => DropdownMenuItem(value: e, child: Text(e))),
                if (onAdd != null)
                  DropdownMenuItem(
                    value: '__add_custom__',
                    child: Row(
                      children: [
                        Icon(Icons.add, size: 16, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          'Add Custom...',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
              ],
              onChanged: (val) {
                if (val == '__add_custom__') {
                  onAdd?.call();
                } else {
                  onChanged(val);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChecklistSection() {
    return Column(
      children: [
        ..._checklist.map(
          (item) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: AppColors.cardBackground.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListTile(
              leading: Checkbox(
                value: item.isDone,
                onChanged: (val) {
                  setState(() {
                    final index = _checklist.indexOf(item);
                    _checklist[index] = ChecklistItem(
                      title: item.title,
                      isDone: val!,
                    );
                  });
                },
                activeColor: AppColors.primary,
              ),
              title: Text(
                item.title,
                style: TextStyle(
                  color: item.isDone
                      ? AppColors.textTertiary.withOpacity(0.6)
                      : AppColors.textPrimary,
                  decoration: item.isDone ? TextDecoration.lineThrough : null,
                  decorationColor: AppColors.textTertiary,
                  decorationThickness: 2.0,
                ),
              ),
            ),
          ),
        ),
        DottedBorder(
          color: AppColors.border,
          strokeWidth: 1,
          dashPattern: const [4, 4],
          borderType: BorderType.RRect,
          radius: const Radius.circular(8),
          child: InkWell(
            onTap: _showAddChecklistItemDialog,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add,
                      size: 16,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Add checklist item...',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.cat1Gradient,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveIdea,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        child: _isSaving
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: AppColors.isDark ? AppColors.black : AppColors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Save Idea',
                    style: TextStyle(
                      color: AppColors.isDark ? AppColors.black : AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    CupertinoIcons.bolt_fill,
                    color: AppColors.isDark ? AppColors.black : AppColors.white,
                  ),
                ],
              ),
      ),
    );
  }

  void _showAddTagDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 10),
        backgroundColor: AppColors.cardBackground,
        title: Text('Add Tag', style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Tag name',
            hintStyle: TextStyle(color: AppColors.textTertiary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: AppColors.cat1Gradient),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  setState(() => _tags.add(controller.text));
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.black,
                shadowColor: Colors.transparent,
                elevation: 0,
              ),
              child: const Text(
                'Add',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddChecklistItemDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 10),
        backgroundColor: AppColors.cardBackground,
        title: Text('Add Task', style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'What needs to be done?',
            hintStyle: TextStyle(color: AppColors.textTertiary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: AppColors.cat1Gradient),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  setState(
                    () => _checklist.add(ChecklistItem(title: controller.text)),
                  );
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.black,
                shadowColor: Colors.transparent,
                elevation: 0,
              ),
              child: const Text(
                'Add',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog(
    String title,
    Function(String) onAdd, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 10),
        backgroundColor: AppColors.cardBackground,
        title: Text(title, style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Enter value',
            hintStyle: TextStyle(color: AppColors.textTertiary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: AppColors.cat1Gradient),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  onAdd(controller.text);
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: AppColors.isDark ? AppColors.black : AppColors.white,
                shadowColor: Colors.transparent,
                elevation: 0,
              ),
              child: Text(
                'Add',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.isDark ? AppColors.black : AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
