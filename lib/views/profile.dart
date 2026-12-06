import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:retrivo/authentication/forgot_password.dart';
import 'package:retrivo/authentication/login.dart';
import 'package:retrivo/controller/profile_controller.dart';
import 'package:retrivo/user_model.dart';
import 'package:retrivo/views/my_posts.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.profileUser,
    this.onNavigateToMyPosts,
  });

  final UserModel? profileUser;
  final VoidCallback? onNavigateToMyPosts;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color _coral = Color(0xFFE0746E);
  static const Color _coralSoft = Color(0xFFFCECEB);
  static const Color _emerald = Color(0xFF2E9E75);
  static const Color _emeraldSoft = Color(0xFFE8F7F1);
  static const Color _darkText = Color(0xFF1A1D26);
  static const Color _mutedText = Color(0xFF6B7280);
  static const Color _surface = Color(0xFFFAFAFC);
  static const Color _borderColor = Color(0xFFEAECEF);

  void _openMyPosts() {
    if (widget.onNavigateToMyPosts != null) {
      widget.onNavigateToMyPosts!();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MyPostsPage()),
      );
    }
  }

  Future<void> _logout(BuildContext context) async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Log Out",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          content: Text(
            "Are you sure you want to log out of your Retrivo account?",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: _mutedText,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                "Cancel",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: _mutedText,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD93025),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Log Out",
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await FirebaseAuth.instance.signOut();

      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Login()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final String resolvedUid =
    (widget.profileUser?.id != null &&
        widget.profileUser!.id.toString().isNotEmpty)
        ? widget.profileUser!.id.toString()
        : (firebaseUser?.uid ?? '');

    if (resolvedUid.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Text(
            "Profile not available. Please log in again.",
            style: GoogleFonts.poppins(fontSize: 15, color: _mutedText),
          ),
        ),
      );
    }

    return ChangeNotifierProvider(
      create: (_) => ProfileController(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Consumer<ProfileController>(
            builder: (context, provider, child) {
              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("User")
                    .where("id", isEqualTo: resolvedUid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: _coral),
                    );
                  }

                  Map<String, dynamic> userData = <String, dynamic>{};
                  if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                    final rawData = snapshot.data!.docs.first.data();
                    if (rawData is Map<String, dynamic>) {
                      userData = rawData;
                    }
                  }

                  final String name = (userData['name'] ??
                      widget.profileUser?.name ??
                      firebaseUser?.displayName ??
                      'Retrivo User')
                      .toString();
                  final String email = (userData['email'] ??
                      widget.profileUser?.email ??
                      firebaseUser?.email ??
                      '')
                      .toString();
                  final String phone = (userData['phone'] ??
                      widget.profileUser?.phone ??
                      '')
                      .toString();
                  final String description = (userData['description'] ??
                      widget.profileUser?.description ??
                      '')
                      .toString();
                  final String imageUrl = (userData['imgUrl'] ??
                      widget.profileUser?.imgUrl ??
                      firebaseUser?.photoURL ??
                      '')
                      .toString();

                  ImageProvider? profileImage;
                  if (provider.image != null) {
                    profileImage = FileImage(File(provider.image!.path));
                  } else if (imageUrl.isNotEmpty) {
                    profileImage = NetworkImage(imageUrl);
                  }

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top Header Bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Profile",
                              style: GoogleFonts.poppins(
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            InkWell(
                              onTap: () => _logout(context),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _coralSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.logout_rounded,
                                      size: 17,
                                      color: _coral,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Logout",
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
                          ],
                        ),

                        const SizedBox(height: 18),

                        // Profile Hero Card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: _surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: _borderColor),
                          ),
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(3.5),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _coral,
                                        width: 2.5,
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 48,
                                      backgroundColor: _coralSoft,
                                      backgroundImage: profileImage,
                                      child: profileImage == null
                                          ? Text(
                                        name.isNotEmpty
                                            ? name[0].toUpperCase()
                                            : "R",
                                        style: GoogleFonts.poppins(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w700,
                                          color: _coral,
                                        ),
                                      )
                                          : null,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => provider.pickImage(context),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: _coral,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              Text(
                                name.isNotEmpty ? name : "Retrivo User",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: _darkText,
                                ),
                              ),

                              const SizedBox(height: 2),

                              Text(
                                email,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: _mutedText,
                                ),
                              ),

                              const SizedBox(height: 14),

                              StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection("Post")
                                    .where("user_id", isEqualTo: resolvedUid)
                                    .snapshots(),
                                builder: (context, postSnap) {
                                  final int totalReports =
                                      postSnap.data?.docs.length ?? 0;

                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: _borderColor),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.verified_user_rounded,
                                          size: 16,
                                          color: _coral,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          "Retrivo Member  •  $totalReports ${totalReports == 1 ? 'Report' : 'Reports'}",
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: _darkText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Quick Shortcut: My Posts
                        _sectionHeader("Quick Actions"),
                        const SizedBox(height: 10),
                        Material(
                          color: _coralSoft,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            onTap: _openMyPosts,
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: _coral.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    height: 44,
                                    width: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: const Icon(
                                      Icons.collections_bookmark_rounded,
                                      color: _coral,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "My Posts",
                                          style: GoogleFonts.poppins(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: _darkText,
                                          ),
                                        ),
                                        Text(
                                          "View, edit, or mark your items as resolved",
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: _mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 16,
                                    color: _coral,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Personal Details Card
                        _sectionHeader("Personal Information"),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _borderColor),
                          ),
                          child: Column(
                            children: [
                              _infoRow(
                                icon: Icons.person_outline_rounded,
                                label: "Full Name",
                                value: name.isNotEmpty ? name : "Add name",
                                onEdit: () =>
                                    provider.showUsernameDialog(context),
                              ),
                              const Divider(height: 1, color: _borderColor),
                              _infoRow(
                                icon: Icons.mail_outline_rounded,
                                label: "Email Address",
                                value: email,
                              ),
                              const Divider(height: 1, color: _borderColor),
                              _infoRow(
                                icon: Icons.phone_outlined,
                                label: "Phone Number",
                                value: phone.isEmpty
                                    ? "Tap edit to add phone number"
                                    : phone,
                                isPlaceholder: phone.isEmpty,
                                onEdit: () => provider.showPhoneDialog(context),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        // About / Bio Card
                        _sectionHeader("About Me"),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    height: 36,
                                    width: 36,
                                    decoration: BoxDecoration(
                                      color: _coralSoft,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.notes_rounded,
                                      color: _coral,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    "Bio & Contact Note",
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: _darkText,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    onPressed: () =>
                                        provider.showDescriptionDialog(context),
                                    tooltip: "Edit Bio",
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 19,
                                      color: _coral,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                description.isEmpty
                                    ? "Add a short bio or preferred way for others to reach you when returning an item."
                                    : description,
                                style: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  color: description.isEmpty
                                      ? _mutedText
                                      : _darkText,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Account Settings
                        _sectionHeader("Account Settings"),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: _surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _borderColor),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ForgotPassword(),
                                    ),
                                  );
                                },
                                leading: Container(
                                  height: 38,
                                  width: 38,
                                  decoration: BoxDecoration(
                                    color: _emeraldSoft,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: const Icon(
                                    Icons.lock_reset_rounded,
                                    color: _emerald,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  "Reset Password",
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _darkText,
                                  ),
                                ),
                                subtitle: Text(
                                  "Send a password recovery link to your email",
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: _mutedText,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: _mutedText,
                                ),
                              ),
                              const Divider(height: 1, color: _borderColor),
                              ListTile(
                                onTap: () => _logout(context),
                                leading: Container(
                                  height: 38,
                                  width: 38,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFDECEC),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: const Icon(
                                    Icons.logout_rounded,
                                    color: Color(0xFFD93025),
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  "Log Out",
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFD93025),
                                  ),
                                ),
                                subtitle: Text(
                                  "Sign out of Retrivo on this device",
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: _mutedText,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Color(0xFFD93025),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: _darkText,
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onEdit,
    bool isPlaceholder = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: _coralSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: _coral, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    color: _mutedText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight:
                    isPlaceholder ? FontWeight.w400 : FontWeight.w600,
                    color: isPlaceholder ? _mutedText : _darkText,
                  ),
                ),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              tooltip: "Edit $label",
              icon: const Icon(
                Icons.edit_outlined,
                size: 19,
                color: _coral,
              ),
            ),
        ],
      ),
    );
  }
}