import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:retrivo/components/post.dart';
import 'package:timeago/timeago.dart' as timeago;

class MyPostsPage extends StatefulWidget {
  const MyPostsPage({super.key});

  @override
  State<MyPostsPage> createState() => _MyPostsPageState();
}

class _MyPostsPageState extends State<MyPostsPage> {
  static const Color _coral = Color(0xFFE0746E);
  static const Color _coralSoft = Color(0xFFFCECEB);
  static const Color _emerald = Color(0xFF2E9E75);
  static const Color _emeraldSoft = Color(0xFFE8F7F1);
  static const Color _darkText = Color(0xFF1A1D26);
  static const Color _mutedText = Color(0xFF6B7280);
  static const Color _surface = Color(0xFFFAFAFC);
  static const Color _borderColor = Color(0xFFEAECEF);

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedTab = "All"; // All, Lost, Found

  late List<_MyPostItem> _samplePosts;

  @override
  void initState() {
    super.initState();
    _samplePosts = _createInitialSamplePosts();
  }

  List<_MyPostItem> _createInitialSamplePosts() {
    final now = DateTime.now();
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? "demo_user_me";

    return [
      _MyPostItem(
        docId: "sample_1",
        isSample: true,
        post: Post(
          id: "sample_1",
          userId: uid,
          likeCnt: 4,
          commentCnt: 2,
          shareCnt: 1,
          caption:
          "[LOST | Electronics] Sony WH-1000XM5 Headphones — Matte black noise-cancelling headphones inside a dark grey carrying case.",
          location: "Central Library, 2nd Floor Reading Hall",
          imgUrl:
          "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=900&q=80",
          createdAt: Timestamp.fromDate(now.subtract(const Duration(hours: 2))),
        ),
        meta: _MyPostMeta(
          isResolved: false,
          status: "Lost",
          category: "Electronics",
          title: "Sony WH-1000XM5 Headphones",
          description:
          "Matte black noise-cancelling headphones inside a dark grey carrying case.",
        ),
      ),
      _MyPostItem(
        docId: "sample_3",
        isSample: true,
        post: Post(
          id: "sample_3",
          userId: uid,
          likeCnt: 5,
          commentCnt: 1,
          shareCnt: 0,
          caption:
          "[FOUND | Keys] Royal Enfield Bike Key with Leather Tag — Found near the East Gate parking stand.",
          location: "East Gate Two-Wheeler Parking",
          imgUrl:
          "https://images.unsplash.com/photo-1582139329536-e7284fece509?auto=format&fit=crop&w=900&q=80",
          createdAt: Timestamp.fromDate(now.subtract(const Duration(days: 1))),
        ),
        meta: _MyPostMeta(
          isResolved: false,
          status: "Found",
          category: "Keys",
          title: "Bike Key with Brown Leather Tag",
          description:
          "Single ignition key attached to a stitched brown leather keychain.",
        ),
      ),
      _MyPostItem(
        docId: "sample_6",
        isSample: true,
        post: Post(
          id: "sample_6",
          userId: uid,
          likeCnt: 11,
          commentCnt: 5,
          shareCnt: 2,
          caption:
          "[RESOLVED | LOST | Accessories] Matte Black Hydro Flask Bottle — Returned safely via campus security desk.",
          location: "Auditorium Lobby",
          imgUrl:
          "https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=900&q=80",
          createdAt: Timestamp.fromDate(now.subtract(const Duration(days: 4))),
        ),
        meta: _MyPostMeta(
          isResolved: true,
          status: "Lost",
          category: "Accessories",
          title: "Matte Black Hydro Flask Bottle",
          description:
          "32oz insulated water bottle with a Spider-Man sticker on the side.",
        ),
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _deletePost(_MyPostItem item) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Delete Report",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          content: Text(
            "Are you sure you want to permanently delete this post? This action cannot be undone.",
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
                "Delete",
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    if (item.isSample) {
      setState(() {
        _samplePosts.removeWhere((p) => p.docId == item.docId);
      });
      _showSnackBar("Post deleted successfully.");
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection("Post")
          .doc(item.docId)
          .delete();
      if (!mounted) return;
      _showSnackBar("Post deleted successfully.");
    } catch (e) {
      if (!mounted) return;
      _showSnackBar("Failed to delete post: $e", isError: true);
    }
  }

  Future<void> _toggleResolved(_MyPostItem item) async {
    final String statusTag = item.meta.status.toUpperCase();
    final String category = item.meta.category;
    final String title = item.meta.title;
    final String desc = item.meta.description;
    final bool nextResolved = !item.meta.isResolved;

    final String updatedCaption = nextResolved
        ? "[RESOLVED | $statusTag | $category] $title — $desc"
        : "[$statusTag | $category] $title — $desc";

    if (item.isSample) {
      setState(() {
        final idx = _samplePosts.indexWhere((p) => p.docId == item.docId);
        if (idx != -1) {
          _samplePosts[idx] = _MyPostItem(
            docId: item.docId,
            isSample: true,
            post: Post(
              id: item.post.id,
              userId: item.post.userId,
              likeCnt: item.post.likeCnt,
              commentCnt: item.post.commentCnt,
              shareCnt: item.post.shareCnt,
              caption: updatedCaption,
              location: item.post.location,
              imgUrl: item.post.imgUrl,
              createdAt: item.post.createdAt,
            ),
            meta: _MyPostMeta(
              isResolved: nextResolved,
              status: item.meta.status,
              category: item.meta.category,
              title: item.meta.title,
              description: item.meta.description,
            ),
          );
        }
      });
      _showSnackBar(
        nextResolved
            ? "Marked as returned / resolved!"
            : "Report reopened as active.",
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection("Post")
          .doc(item.docId)
          .update({'caption': updatedCaption});

      if (!mounted) return;
      _showSnackBar(
        nextResolved
            ? "Marked as returned / resolved!"
            : "Report reopened as active.",
      );
    } catch (e) {
      if (!mounted) return;
      _showSnackBar("Failed to update status: $e", isError: true);
    }
  }

  void _openEditSheet(_MyPostItem item) {
    final TextEditingController titleCtrl =
    TextEditingController(text: item.meta.title);
    final TextEditingController descCtrl =
    TextEditingController(text: item.meta.description);
    final TextEditingController locCtrl =
    TextEditingController(text: item.post.location);
    final GlobalKey<FormState> editFormKey = GlobalKey<FormState>();

    String editStatus = item.meta.status;
    String editCategory = item.meta.category;
    bool isSaving = false;

    const List<String> categories = [
      "Electronics",
      "Documents",
      "Bags",
      "Keys",
      "Accessories",
      "Others",
    ];
    if (!categories.contains(editCategory)) {
      editCategory = "Others";
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: editFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Edit Report",
                        style: GoogleFonts.poppins(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: _darkText,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Lost / Found Toggle
                      Row(
                        children: ["Lost", "Found"].map((type) {
                          final bool selected = editStatus == type;
                          final Color activeColor =
                          type == "Lost" ? _coral : _emerald;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: type == "Lost" ? 6 : 0,
                                left: type == "Found" ? 6 : 0,
                              ),
                              child: GestureDetector(
                                onTap: () =>
                                    setSheetState(() => editStatus = type),
                                child: Container(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 11),
                                  decoration: BoxDecoration(
                                    color: selected ? activeColor : _surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? activeColor
                                          : _borderColor,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      type,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? Colors.white
                                            : _darkText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 14),

                      DropdownButtonFormField<String>(
                        initialValue: editCategory,
                        decoration: InputDecoration(
                          labelText: "Category",
                          labelStyle: GoogleFonts.poppins(fontSize: 13),
                          filled: true,
                          fillColor: _surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: _borderColor),
                          ),
                        ),
                        items: categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Text(
                              cat,
                              style: GoogleFonts.inter(fontSize: 14),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() => editCategory = val);
                          }
                        },
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: titleCtrl,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? "Item name is required"
                            : null,
                        decoration: InputDecoration(
                          labelText: "Item Name",
                          filled: true,
                          fillColor: _surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: _borderColor),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: descCtrl,
                        maxLines: 2,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? "Description is required"
                            : null,
                        decoration: InputDecoration(
                          labelText: "Description",
                          filled: true,
                          fillColor: _surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: _borderColor),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: locCtrl,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? "Location is required"
                            : null,
                        decoration: InputDecoration(
                          labelText: "Location",
                          filled: true,
                          fillColor: _surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: _borderColor),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                            if (!editFormKey.currentState!.validate()) {
                              return;
                            }

                            final String prefix = item.meta.isResolved
                                ? "[RESOLVED | ${editStatus.toUpperCase()} | $editCategory]"
                                : "[${editStatus.toUpperCase()} | $editCategory]";
                            final String formattedCaption =
                                "$prefix ${titleCtrl.text.trim()} — ${descCtrl.text.trim()}";

                            if (item.isSample) {
                              setState(() {
                                final idx = _samplePosts.indexWhere(
                                      (p) => p.docId == item.docId,
                                );
                                if (idx != -1) {
                                  _samplePosts[idx] = _MyPostItem(
                                    docId: item.docId,
                                    isSample: true,
                                    post: Post(
                                      id: item.post.id,
                                      userId: item.post.userId,
                                      likeCnt: item.post.likeCnt,
                                      commentCnt: item.post.commentCnt,
                                      shareCnt: item.post.shareCnt,
                                      caption: formattedCaption,
                                      location: locCtrl.text.trim(),
                                      imgUrl: item.post.imgUrl,
                                      createdAt: item.post.createdAt,
                                    ),
                                    meta: _MyPostMeta(
                                      isResolved: item.meta.isResolved,
                                      status: editStatus,
                                      category: editCategory,
                                      title: titleCtrl.text.trim(),
                                      description: descCtrl.text.trim(),
                                    ),
                                  );
                                }
                              });
                              if (!sheetContext.mounted) return;
                              Navigator.pop(sheetContext);
                              _showSnackBar("Post updated successfully!");
                              return;
                            }

                            setSheetState(() => isSaving = true);
                            try {
                              await FirebaseFirestore.instance
                                  .collection("Post")
                                  .doc(item.docId)
                                  .update({
                                'caption': formattedCaption,
                                'location': locCtrl.text.trim(),
                              });

                              if (!sheetContext.mounted) return;
                              Navigator.pop(sheetContext);
                              _showSnackBar("Post updated successfully!");
                            } catch (e) {
                              setSheetState(() => isSaving = false);
                              _showSnackBar(
                                "Failed to update post: $e",
                                isError: true,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _coral,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: isSaving
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.3,
                              color: Colors.white,
                            ),
                          )
                              : Text(
                            "Save Changes",
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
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
    final String uid =
        FirebaseAuth.instance.currentUser?.uid ?? "demo_user_me";

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("Post")
              .where("user_id", isEqualTo: uid)
              .snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];

            final List<_MyPostItem> firestorePosts = docs.map((doc) {
              final rawData = doc.data();
              final Map<String, dynamic> data =
              rawData is Map<String, dynamic>
                  ? rawData
                  : <String, dynamic>{};

              final post = Post(
                id: (data['id'] ?? doc.id).toString(),
                userId: (data['user_id'] ?? '').toString(),
                likeCnt:
                (data['like_cnt'] is int) ? data['like_cnt'] as int : 0,
                commentCnt: (data['comment_cnt'] is int)
                    ? data['comment_cnt'] as int
                    : 0,
                shareCnt:
                (data['share_cnt'] is int) ? data['share_cnt'] as int : 0,
                caption: (data['caption'] ?? '').toString(),
                location: (data['location'] ?? '').toString(),
                imgUrl: (data['imgUrl'] ?? '').toString(),
                createdAt: data['createdAt'] is Timestamp
                    ? data['createdAt'] as Timestamp
                    : Timestamp.now(),
              );

              return _MyPostItem(
                docId: doc.id,
                isSample: false,
                post: post,
                meta: _MyPostMeta.fromFirestore(data, post.caption),
              );
            }).toList();

            final List<_MyPostItem> allPosts = [
              ...firestorePosts,
              ..._samplePosts,
            ];

            allPosts.sort(
                  (a, b) => b.post.createdAt.compareTo(a.post.createdAt),
            );

            final int lostCount =
                allPosts.where((p) => p.meta.status == "Lost").length;
            final int foundCount =
                allPosts.where((p) => p.meta.status == "Found").length;

            final filteredPosts = allPosts.where((item) {
              final matchesTab = _selectedTab == "All" ||
                  item.meta.status.toLowerCase() ==
                      _selectedTab.toLowerCase();

              final matchesQuery = _searchQuery.isEmpty ||
                  item.meta.title.toLowerCase().contains(_searchQuery) ||
                  item.meta.description
                      .toLowerCase()
                      .contains(_searchQuery) ||
                  item.post.location.toLowerCase().contains(_searchQuery);

              return matchesTab && matchesQuery;
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header + Stats + Search + Filter Tabs
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "My Posts",
                            style: GoogleFonts.poppins(
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                              color: _darkText,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _coralSoft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              "${allPosts.length} Total",
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _coral,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Manage, update, or mark your reported items as resolved.",
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: _mutedText,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Search Bar
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value.trim().toLowerCase();
                          });
                        },
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: _darkText,
                        ),
                        decoration: InputDecoration(
                          hintText: "Search your reports...",
                          hintStyle: GoogleFonts.inter(
                            fontSize: 13.5,
                            color: const Color(0xFF9CA3AF),
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: _coral,
                            size: 21,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = "");
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 19,
                              color: _mutedText,
                            ),
                          )
                              : null,
                          filled: true,
                          fillColor: _surface,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 13,
                            horizontal: 16,
                          ),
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
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Filter Tabs: All Posts | Lost | Found
                      Row(
                        children: [
                          _FilterTabChip(
                            label: "All (${allPosts.length})",
                            selected: _selectedTab == "All",
                            activeColor: _darkText,
                            onTap: () => setState(() => _selectedTab = "All"),
                          ),
                          const SizedBox(width: 8),
                          _FilterTabChip(
                            label: "Lost ($lostCount)",
                            selected: _selectedTab == "Lost",
                            activeColor: _coral,
                            onTap: () => setState(() => _selectedTab = "Lost"),
                          ),
                          const SizedBox(width: 8),
                          _FilterTabChip(
                            label: "Found ($foundCount)",
                            selected: _selectedTab == "Found",
                            activeColor: _emerald,
                            onTap: () =>
                                setState(() => _selectedTab = "Found"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),

                // Posts List
                Expanded(
                  child: filteredPosts.isEmpty
                      ? _emptyState(
                    icon: Icons.search_off_rounded,
                    title: "No matching reports",
                    subtitle:
                    "Try switching tabs or clearing your search keywords.",
                  )
                      : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    itemCount: filteredPosts.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = filteredPosts[index];
                      return _MyPostCard(
                        item: item,
                        onEdit: () => _openEditSheet(item),
                        onDelete: () => _deletePost(item),
                        onToggleResolved: () => _toggleResolved(item),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 82,
              width: 82,
              decoration: BoxDecoration(
                color: _coralSoft,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, size: 38, color: _coral),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: _mutedText,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTabChip extends StatelessWidget {
  const _FilterTabChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? activeColor : const Color(0xFFFAFAFC),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? activeColor : const Color(0xFFEAECEF),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF1A1D26),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MyPostCard extends StatelessWidget {
  const _MyPostCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleResolved,
  });

  final _MyPostItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleResolved;

  @override
  Widget build(BuildContext context) {
    const Color coral = Color(0xFFE0746E);
    const Color coralSoft = Color(0xFFFCECEB);
    const Color emerald = Color(0xFF2E9E75);
    const Color emeraldSoft = Color(0xFFE8F7F1);
    const Color darkText = Color(0xFF1A1D26);
    const Color mutedText = Color(0xFF6B7280);

    final bool isLost = item.meta.status == "Lost";
    final bool isResolved = item.meta.isResolved;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isResolved
              ? emerald.withValues(alpha: 0.45)
              : const Color(0xFFEAECEF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 88,
                    width: 88,
                    child: Image.network(
                      item.post.imgUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFFAFAFC),
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: isLost ? coralSoft : emeraldSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.meta.status.toUpperCase(),
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isLost ? coral : emerald,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAFAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFEAECEF),
                              ),
                            ),
                            child: Text(
                              item.meta.category,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: darkText,
                              ),
                            ),
                          ),
                          if (isResolved)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: emerald,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "RESOLVED",
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 7),

                      Text(
                        item.meta.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: darkText,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: coral,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              item.post.location.isNotEmpty
                                  ? item.post.location
                                  : "No location",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: mutedText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            timeago.format(item.post.createdAt.toDate()),
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              color: mutedText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFEAECEF)),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onToggleResolved,
                    style: TextButton.styleFrom(
                      foregroundColor: isResolved ? mutedText : emerald,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    icon: Icon(
                      isResolved
                          ? Icons.replay_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 17,
                    ),
                    label: Text(
                      isResolved ? "Reopen" : "Mark Resolved",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Container(
                  height: 20,
                  width: 1,
                  color: const Color(0xFFEAECEF),
                ),
                TextButton.icon(
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    foregroundColor: darkText,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 17,
                    color: coral,
                  ),
                  label: Text(
                    "Edit",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  height: 20,
                  width: 1,
                  color: const Color(0xFFEAECEF),
                ),
                IconButton(
                  onPressed: onDelete,
                  tooltip: "Delete Post",
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: Color(0xFFD93025),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MyPostItem {
  final String docId;
  final bool isSample;
  final Post post;
  final _MyPostMeta meta;

  _MyPostItem({
    required this.docId,
    this.isSample = false,
    required this.post,
    required this.meta,
  });
}

class _MyPostMeta {
  final bool isResolved;
  final String status;
  final String category;
  final String title;
  final String description;

  _MyPostMeta({
    required this.isResolved,
    required this.status,
    required this.category,
    required this.title,
    required this.description,
  });

  factory _MyPostMeta.fromFirestore(
      Map<String, dynamic> data,
      String rawCaption,
      ) {
    final RegExp resolvedRegex = RegExp(
      r'^\[RESOLVED\s*\|\s*(LOST|FOUND)\s*\|\s*([^\]]+)\]\s*(.+)$',
      caseSensitive: false,
      dotAll: true,
    );
    final resolvedMatch = resolvedRegex.firstMatch(rawCaption.trim());
    if (resolvedMatch != null) {
      final parsedStatus =
      resolvedMatch.group(1)!.toUpperCase() == "FOUND" ? "Found" : "Lost";
      final parsedCategory = resolvedMatch.group(2)!.trim();
      final body = resolvedMatch.group(3)!.trim();
      final parts = body.split(" — ");
      final parsedTitle = parts.first.trim();
      final parsedDesc =
      parts.length > 1 ? parts.sublist(1).join(" — ").trim() : parsedTitle;

      return _MyPostMeta(
        isResolved: true,
        status: parsedStatus,
        category: parsedCategory,
        title: parsedTitle,
        description: parsedDesc,
      );
    }

    final RegExp tagRegex = RegExp(
      r'^\[(LOST|FOUND)\s*\|\s*([^\]]+)\]\s*(.+)$',
      caseSensitive: false,
      dotAll: true,
    );
    final match = tagRegex.firstMatch(rawCaption.trim());
    if (match != null) {
      final parsedStatus =
      match.group(1)!.toUpperCase() == "FOUND" ? "Found" : "Lost";
      final parsedCategory = match.group(2)!.trim();
      final body = match.group(3)!.trim();
      final parts = body.split(" — ");
      final parsedTitle = parts.first.trim();
      final parsedDesc =
      parts.length > 1 ? parts.sublist(1).join(" — ").trim() : parsedTitle;

      return _MyPostMeta(
        isResolved: false,
        status: parsedStatus,
        category: parsedCategory,
        title: parsedTitle,
        description: parsedDesc,
      );
    }

    final lower = rawCaption.toLowerCase();
    final inferredStatus =
    (data['status']?.toString().toLowerCase() == 'found' ||
        lower.contains('found'))
        ? "Found"
        : "Lost";

    return _MyPostMeta(
      isResolved: false,
      status: inferredStatus,
      category: (data['category'] ?? "Others").toString(),
      title: rawCaption.isNotEmpty ? rawCaption : "Reported Item",
      description:
      rawCaption.isNotEmpty ? rawCaption : "No description provided.",
    );
  }
}