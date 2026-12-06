import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:retrivo/controller/create_controller.dart';

class _CategoryChoice {
  final String label;
  final IconData icon;

  const _CategoryChoice(this.label, this.icon);
}

class CreatePage extends StatelessWidget {
  const CreatePage({super.key, this.initialType = "Lost"});

  final String initialType;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CreateController(),
      child: _CreatePostContent(initialType: initialType),
    );
  }
}

class _CreatePostContent extends StatefulWidget {
  const _CreatePostContent({required this.initialType});

  final String initialType;

  @override
  State<_CreatePostContent> createState() => _CreatePostContentState();
}

class _CreatePostContentState extends State<_CreatePostContent> {
  static const Color _coral = Color(0xFFE0746E);
  static const Color _coralSoft = Color(0xFFFCECEB);
  static const Color _emerald = Color(0xFF2E9E75);
  static const Color _emeraldSoft = Color(0xFFE8F7F1);
  static const Color _darkText = Color(0xFF1A1D26);
  static const Color _mutedText = Color(0xFF6B7280);
  static const Color _surface = Color(0xFFFAFAFC);
  static const Color _borderColor = Color(0xFFEAECEF);

  static const List<_CategoryChoice> _categories = [
    _CategoryChoice("Electronics", Icons.devices_rounded),
    _CategoryChoice("Documents", Icons.description_outlined),
    _CategoryChoice("Bags", Icons.backpack_outlined),
    _CategoryChoice("Keys", Icons.vpn_key_outlined),
    _CategoryChoice("Accessories", Icons.watch_outlined),
    _CategoryChoice("Others", Icons.category_outlined),
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  late String _selectedType;
  String _selectedCategory = "Electronics";
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType == "Found" ? "Found" : "Lost";
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _coral,
              onPrimary: Colors.white,
              onSurface: _darkText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  String _formatDate(DateTime date) {
    const List<String> months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}";
  }

  Future<void> _submitReport(CreateController provider) async {
    if (!_formKey.currentState!.validate()) return;

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      _showSnackBar("Please log in first to submit a report.", isError: true);
      return;
    }

    if (provider.image == null) {
      _showSnackBar("Please upload a photograph of the item.", isError: true);
      return;
    }

    FocusScope.of(context).unfocus();

    final String itemName = _itemNameController.text.trim();
    final String description = _descriptionController.text.trim();
    final String location = _locationController.text.trim();
    final String dateText = _formatDate(_selectedDate);
    final String statusTag = _selectedType.toUpperCase();

    // Format caption cleanly so existing Firestore schema stores full metadata
    provider.caption =
    "[$statusTag | $_selectedCategory] $itemName — $description (Date: $dateText)";
    provider.location = location;

    provider.setLoading(true);
    try {
      await provider.uploadImage(provider.image!);
      await provider.addPost(userId);

      if (!mounted) return;

      _itemNameController.clear();
      _descriptionController.clear();
      _locationController.clear();

      _showSnackBar("$_selectedType item reported successfully!");
    } catch (e) {
      if (!mounted) return;
      _showSnackBar("Failed to submit report: $e", isError: true);
    } finally {
      provider.setLoading(false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? const Color(0xFFD93025) : _darkText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          message,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLost = _selectedType == "Lost";
    final Color activeAccent = isLost ? _coral : _emerald;

    return Consumer<CreateController>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            surfaceTintColor: Colors.white,
            title: Text(
              "Report an Item",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isLost ? _coralSoft : _emeraldSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _selectedType.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: activeAccent,
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Share details to help reunite lost belongings with their owner.",
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        color: _mutedText,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // 1. LOST OR FOUND SEGMENTED SELECTOR
                    _label("Report Type"),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _borderColor),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _TypeOptionButton(
                              label: "Lost Item",
                              icon: Icons.search_off_rounded,
                              selected: isLost,
                              activeColor: _coral,
                              onTap: () =>
                                  setState(() => _selectedType = "Lost"),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _TypeOptionButton(
                              label: "Found Item",
                              icon: Icons.volunteer_activism_rounded,
                              selected: !isLost,
                              activeColor: _emerald,
                              onTap: () =>
                                  setState(() => _selectedType = "Found"),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 2. ITEM PHOTOGRAPH UPLOADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _label("Item Photograph"),
                        Text(
                          "Required",
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: _coral,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: provider.isLoading
                          ? null
                          : () => provider.pickImage(context),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: provider.image == null ? _surface : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: provider.image == null
                                ? _coral.withValues(alpha: 0.45)
                                : _borderColor,
                            width: 1.5,
                          ),
                        ),
                        child: provider.image == null
                            ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 62,
                              width: 62,
                              decoration: BoxDecoration(
                                color: _coralSoft,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.add_a_photo_outlined,
                                color: _coral,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "Tap to upload item photo",
                              style: GoogleFonts.poppins(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: _darkText,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "Camera, Gallery, or Image URL",
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: _mutedText,
                              ),
                            ),
                          ],
                        )
                            : ClipRRect(
                          borderRadius: BorderRadius.circular(18.5),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(provider.image!.path),
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                right: 12,
                                bottom: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black
                                        .withValues(alpha: 0.68),
                                    borderRadius:
                                    BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.edit_rounded,
                                        color: Colors.white,
                                        size: 15,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        "Change Photo",
                                        style: GoogleFonts.poppins(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 3. ITEM NAME
                    _label("Item Name"),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _itemNameController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        color: _darkText,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter the item name";
                        }
                        return null;
                      },
                      decoration: _inputDecoration(
                        hint: "e.g., Black Leather Wallet, iPhone 15",
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // 4. CATEGORY SELECTOR
                    _label("Category"),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((cat) {
                        final bool selected = _selectedCategory == cat.label;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedCategory = cat.label);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? _coral : _surface,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: selected ? _coral : _borderColor,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  cat.icon,
                                  size: 16,
                                  color: selected ? Colors.white : _mutedText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat.label,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: selected ? Colors.white : _darkText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 18),

                    // 5. DESCRIPTION
                    _label("Description"),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        color: _darkText,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please provide a brief description";
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText:
                        "Color, brand, unique marks, or contents...",
                        hintStyle: GoogleFonts.inter(
                          fontSize: 13.5,
                          color: const Color(0xFF9CA3AF),
                        ),
                        filled: true,
                        fillColor: _surface,
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: _borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: _borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: _coral,
                            width: 1.6,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFFD93025),
                            width: 1.2,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFFD93025),
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // 6. LOCATION & DATE
                    _label(isLost ? "Last Seen Location" : "Found Location"),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _locationController,
                      textCapitalization: TextCapitalization.words,
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        color: _darkText,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter the location";
                        }
                        return null;
                      },
                      decoration: _inputDecoration(
                        hint: "e.g., Central Library, Block B Cafeteria",
                        icon: Icons.location_on_outlined,
                      ),
                    ),

                    const SizedBox(height: 18),

                    _label(isLost ? "Date Lost" : "Date Found"),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _borderColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              color: _coral,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _formatDate(_selectedDate),
                              style: GoogleFonts.inter(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: _darkText,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              "Change",
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _coral,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // 7. SUBMIT BUTTON
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () => _submitReport(provider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: activeAccent,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                          activeAccent.withValues(alpha: 0.5),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: provider.isLoading
                            ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                            : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.publish_rounded, size: 21),
                            const SizedBox(width: 8),
                            Text(
                              "Submit $_selectedType Report",
                              style: GoogleFonts.poppins(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: _darkText,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        fontSize: 13.5,
        color: const Color(0xFF9CA3AF),
      ),
      prefixIcon: Icon(icon, color: _coral, size: 20),
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _coral, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD93025), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD93025), width: 1.6),
      ),
    );
  }
}

class _TypeOptionButton extends StatelessWidget {
  const _TypeOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF1A1D26),
              ),
            ),
          ],
        ),
      ),
    );
  }
}