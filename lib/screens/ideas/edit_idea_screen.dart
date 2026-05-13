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
import '../../models/idea_model.dart';
import '../../services/notification_service.dart';
import '../../aws/aws_fields.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class EditIdeaScreen extends StatefulWidget {
  final Idea idea;
  const EditIdeaScreen({super.key, required this.idea});

  @override
  State<EditIdeaScreen> createState() => _EditIdeaScreenState();
}

class _EditIdeaScreenState extends State<EditIdeaScreen> {
  late TextEditingController _titleController;
  late TextEditingController _conceptController;
  final IdeaService _ideaService = IdeaService();
  final ImagePicker _imagePicker = ImagePicker();
  final stt.SpeechToText _speech = stt.SpeechToText();

  String? _selectedPlatform;
  String? _selectedFormat;
  List<String> _tags = [];
  String? _selectedDuration;
  String? _selectedLanguage;
  List<ChecklistItem> _checklist = [];
  File? _pickedThumbnail;
  String? _existingThumbnailUrl;
  bool _isSaving = false;
  bool _isListening = false;
  DateTime? _scheduledDateTime;
  IdeaStatus _status = IdeaStatus.unplanned;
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
    _titleController = TextEditingController(text: widget.idea.title);
    _conceptController = TextEditingController(text: widget.idea.text);
    _selectedPlatform = widget.idea.platform ?? 'LinkedIn';
    _selectedFormat = widget.idea.contentType ?? 'Post';
    _tags = List.from(widget.idea.tags);
    _selectedDuration = widget.idea.duration ?? '5 mins';
    if (!_durations.contains(_selectedDuration)) {
      _durations.add(_selectedDuration!);
    }
    _selectedLanguage = widget.idea.language ?? 'English';
    if (!_languages.contains(_selectedLanguage)) {
      _languages.add(_selectedLanguage!);
    }
    _checklist = List.from(widget.idea.checklist);
    _existingThumbnailUrl = widget.idea.thumbnailUrl;
    _status = widget.idea.status;
    _scheduledDateTime = widget.idea.plannedDetails?.scheduleDate;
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
    if (_pickedThumbnail == null) return _existingThumbnailUrl;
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
    return _existingThumbnailUrl;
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

      final updatedIdea = widget.idea.copyWith(
        title: _titleController.text.trim(),
        text: _conceptController.text.trim(),
        platform: _selectedPlatform,
        contentType: _selectedFormat,
        status: _status,
        tags: _tags,
        duration: _selectedDuration,
        language: _selectedLanguage,
        checklist: _checklist,
        thumbnailUrl: thumbnailUrl,
        updatedAt: DateTime.now(),
        plannedDetails: _scheduledDateTime != null
            ? PlannedDetails(
                scheduleDate: _scheduledDateTime!,
                scheduleTime: DateFormat('HH:mm').format(_scheduledDateTime!),
              )
            : null,
      );
      await _ideaService.saveIdea(updatedIdea);

      // Update notification if planned
      if (updatedIdea.status == IdeaStatus.planned) {
        await NotificationService.scheduleIdeaReminder(updatedIdea);
      } else {
        await NotificationService.cancelReminder(updatedIdea.id);
      }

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
      backgroundColor: AppColors.transparent,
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
                color: AppColors.divider,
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
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit idea',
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
                          _selectedDuration!,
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
                          _selectedLanguage!,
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
                  _buildScheduleSection(),
                  const SizedBox(height: 48),
                  _buildSaveButton(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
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
                            : AppColors.black.withOpacity(0.2),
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
        children: _platforms
            .map(
              (p) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _buildChoiceChip(p, _selectedPlatform == p, (selected) {
                  setState(() => _selectedPlatform = p);
                }),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildFormatChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: _formats
            .map(
              (f) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _buildChoiceChip(f, _selectedFormat == f, (selected) {
                  setState(() => _selectedFormat = f);
                }),
              ),
            )
            .toList(),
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
        color: isSelected
            ? AppColors.black.withOpacity(0.87)
            : AppColors.textSecondary,
        fontWeight: FontWeight.bold,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide(
        color: isSelected ? AppColors.transparent : AppColors.border,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          constraints:
              (_pickedThumbnail == null && _existingThumbnailUrl == null)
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
              : _existingThumbnailUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    children: [
                      Image.network(
                        _existingThumbnailUrl!,
                        fit: BoxFit.fitWidth,
                        width: double.infinity,
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.black.withOpacity(0.54),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.camera_rotate,
                            color: AppColors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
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
                      'Change Thumbnail',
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
            if (!isRemovable) SizedBox(width: 8),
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
            if (isRemovable) SizedBox(width: 8),
            if (isRemovable)
              Icon(Icons.close, size: 14, color: AppColors.textTertiary),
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
        backgroundColor: AppColors.cardBackground,
        title: Text(
          'Add Tag',
          style: AppTextStyles.h6.copyWith(color: AppColors.primary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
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
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() => _tags.add(controller.text.trim()));
              }
              Navigator.pop(context);
            },
            child: Text('Add', style: TextStyle(color: AppColors.primary)),
          ),
        ],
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
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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

  void _showAddItemDialog(
    String title,
    Function(String) onAdd, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Text(
          title,
          style: AppTextStyles.h6.copyWith(color: AppColors.primary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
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
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                onAdd(controller.text.trim());
              }
              Navigator.pop(context);
            },
            child: Text('Add', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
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
              trailing: IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.error,
                  size: 20,
                ),
                onPressed: () {
                  setState(() => _checklist.removeAt(_checklist.indexOf(item)));
                },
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

  void _showAddChecklistItemDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Text(
          'Add Task',
          style: AppTextStyles.h6.copyWith(color: AppColors.primary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Task description',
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
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(
                  () => _checklist.add(
                    ChecklistItem(title: controller.text.trim()),
                  ),
                );
              }
              Navigator.pop(context);
            },
            child: Text('Add', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleReschedule() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);

    // Safety check: initialDate must be on or after firstDate
    DateTime initialDate = _scheduledDateTime ?? now;
    if (initialDate.isBefore(firstDate)) {
      initialDate = now;
    }

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: _scheduledDateTime != null
            ? TimeOfDay.fromDateTime(_scheduledDateTime!)
            : TimeOfDay.now(),
      );

      if (time != null && mounted) {
        setState(() {
          _scheduledDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
          _status = IdeaStatus.planned;
        });
      }
    }
  }

  Widget _buildScheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionHeader('SCHEDULE'),
            if (_status == IdeaStatus.planned)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _status = IdeaStatus.unplanned;
                    _scheduledDateTime = null;
                  });
                },
                child: Text(
                  'CANCEL',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: _handleReschedule,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _status == IdeaStatus.planned
                    ? AppColors.primary.withOpacity(0.5)
                    : AppColors.border.withOpacity(0.5),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.calendar,
                  color: _status == IdeaStatus.planned
                      ? AppColors.primary
                      : AppColors.textTertiary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _scheduledDateTime != null
                        ? DateFormat(
                            'EEEE, MMM dd, yyyy @ HH:mm',
                          ).format(_scheduledDateTime!)
                        : 'Not scheduled yet',
                    style: TextStyle(
                      color: _scheduledDateTime != null
                          ? AppColors.textPrimary
                          : AppColors.textTertiary,
                      fontWeight: _scheduledDateTime != null
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
                Icon(
                  Icons.edit_calendar_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ],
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
          backgroundColor: AppColors.transparent,
          shadowColor: AppColors.transparent,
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
                    'Update Idea',
                    style: TextStyle(
                      color: AppColors.isDark ? AppColors.black : AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
