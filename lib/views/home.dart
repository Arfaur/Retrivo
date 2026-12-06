import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:retrivo/components/post.dart';
import 'package:retrivo/views/create.dart';
import 'package:timeago/timeago.dart' as timeago;

class _CategoryOption {
  final String label;
  final IconData icon;

  const _CategoryOption(this.label, this.icon);
}

class Home extends StatefulWidget {
  const Home({super.key, this.onQuickReport});

  final void Function(String initialType)? onQuickReport;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  static const Color _coral = Color(0xFFE0746E);
  static const Color _coralSoft = Color(0xFFFCECEB);
  static const Color _emerald = Color(0xFF2E9E75);
  static const Color _emeraldSoft = Color(0xFFE8F7F1);
  static const Color _darkText = Color(0xFF1A1D26);
  static const Color _mutedText = Color(0xFF6B7280);
  static const Color _surface = Color(0xFFFAFAFC);
  static const Color _borderColor = Color(0xFFEAECEF);

  static const List<_CategoryOption> _categories = [
    _CategoryOption("All", Icons.grid_view_rounded),
    _CategoryOption("Electronics", Icons.devices_rounded),
    _CategoryOption("Documents", Icons.description_outlined),
    _CategoryOption("Bags", Icons.backpack_outlined),
    _CategoryOption("Keys", Icons.vpn_key_outlined),
    _CategoryOption("Accessories", Icons.watch_outlined),
    _CategoryOption("Others", Icons.category_outlined),
  ];

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedCategory = "All";
  String _selectedStatusFilter = "All";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCreateScreen(String type) {
    if (widget.onQuickReport != null) {
      widget.onQuickReport!(type);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CreatePage()),
      );
    }
  }

  List<_FeedItem> _buildSampleItems() {
    final now = DateTime.now();
    final String myUid =
        FirebaseAuth.instance.currentUser?.uid ?? "demo_user_me";
    final String myName =
    FirebaseAuth.instance.currentUser?.displayName?.trim().isNotEmpty ==
        true
        ? FirebaseAuth.instance.currentUser!.displayName!.trim()
        : "Arfaur Rahaman";
    final String myEmail =
        FirebaseAuth.instance.currentUser?.email ?? "arfaur.cse@retrivo.app";

    return [
      _FeedItem(
        post: Post(
          id: "sample_1",
          userId: myUid,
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
        meta: _ParsedPostMeta(
          status: "Lost",
          category: "Electronics",
          title: "Sony WH-1000XM5 Headphones",
          description:
          "Matte black noise-cancelling headphones inside a dark grey carrying case with a USB-C charging cable.",
        ),
        fallbackReporter: _ReporterInfo(
          name: myName,
          email: myEmail,
          phone: "+91 98304 55120",
        ),
      ),
      _FeedItem(
        post: Post(
          id: "sample_2",
          userId: "sample_user_2",
          likeCnt: 7,
          commentCnt: 3,
          shareCnt: 2,
          caption:
          "[FOUND | Documents] B.Tech CSE Student ID Card & Lanyard — Found near the Main Cafeteria entrance counter.",
          location: "Block B Cafeteria Entrance",
          imgUrl:
          "https://images.unsplash.com/photo-1589829545856-d10d557cf95f?auto=format&fit=crop&w=900&q=80",
          createdAt: Timestamp.fromDate(now.subtract(const Duration(hours: 5))),
        ),
        meta: _ParsedPostMeta(
          status: "Found",
          category: "Documents",
          title: "Student ID Card & Blue Lanyard",
          description:
          "Found a laminated university ID card with a navy blue lanyard lying on a table near the cafeteria billing desk.",
        ),
        fallbackReporter: const _ReporterInfo(
          name: "Abdul Wajid Mallik",
          email: "wajid.mallik@retrivo.app",
          phone: "+91 97482 11904",
        ),
      ),
      _FeedItem(
        post: Post(
          id: "sample_3",
          userId: myUid,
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
        meta: _ParsedPostMeta(
          status: "Found",
          category: "Keys",
          title: "Bike Key with Brown Leather Tag",
          description:
          "Single ignition key attached to a stitched brown leather keychain and small brass ring.",
        ),
        fallbackReporter: _ReporterInfo(
          name: myName,
          email: myEmail,
          phone: "+91 98304 55120",
        ),
      ),
      _FeedItem(
        post: Post(
          id: "sample_4",
          userId: "sample_user_4",
          likeCnt: 9,
          commentCnt: 4,
          shareCnt: 3,
          caption:
          "[LOST | Bags] Charcoal Dell Laptop Backpack — Contains a lab notebook, charger, and stainless steel water bottle.",
          location: "CSE Lab Complex, Room 304",
          imgUrl:
          "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=900&q=80",
          createdAt: Timestamp.fromDate(
              now.subtract(const Duration(days: 1, hours: 6))),
        ),
        meta: _ParsedPostMeta(
          status: "Lost",
          category: "Bags",
          title: "Charcoal Grey Laptop Backpack",
          description:
          "Water-resistant grey backpack left under the third row desk after the afternoon database lab session.",
        ),
        fallbackReporter: const _ReporterInfo(
          name: "Ashish Majumder",
          email: "ashish.m@retrivo.app",
          phone: "+91 90518 77341",
        ),
      ),
      _FeedItem(
        post: Post(
          id: "sample_5",
          userId: "sample_user_5",
          likeCnt: 6,
          commentCnt: 2,
          shareCnt: 1,
          caption:
          "[FOUND | Accessories] Casio Vintage Silver Digital Watch — Found beside the indoor badminton court bench.",
          location: "Sports Complex, Court 2",
          imgUrl:
          "https://images.unsplash.com/photo-1524592094714-0f0654e20314?auto=format&fit=crop&w=900&q=80",
          createdAt: Timestamp.fromDate(now.subtract(const Duration(days: 2))),
        ),
        meta: _ParsedPostMeta(
          status: "Found",
          category: "Accessories",
          title: "Casio Silver Digital Wristwatch",
          description:
          "Classic stainless steel strap digital watch found on the wooden bench near Court 2.",
        ),
        fallbackReporter: const _ReporterInfo(
          name: "Debraj Dandapat",
          email: "debraj.d@retrivo.app",
          phone: "+91 96741 30289",
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final String displayName = currentUser?.displayName?.trim() ?? "";
    final String firstName =
    displayName.isNotEmpty ? displayName.split(' ').first : "Explorer";

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Brand Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 42,
                              width: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _coral.withValues(alpha: 0.35),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                "images/lost_and_found.png",
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: _coral,
                                    child: const Icon(
                                      Icons.travel_explore_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "Retrivo",
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _coralSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                color: _coral,
                                size: 15,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "Lost & Found",
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: _coral,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Welcome Greeting
                    Text(
                      "Hello, $firstName 👋",
                      style: GoogleFonts.poppins(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        color: _darkText,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Search reported items or help reunite lost belongings.",
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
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
                        hintText: "Search items, locations, keywords...",
                        hintStyle: GoogleFonts.inter(
                          fontSize: 13.5,
                          color: const Color(0xFF9CA3AF),
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: _coral,
                          size: 22,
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
                          vertical: 14,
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

                    const SizedBox(height: 18),

                    // Quick Action Cards
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionCard(
                            title: "Report Lost",
                            subtitle: "Lost an item?",
                            icon: Icons.search_off_rounded,
                            accentColor: _coral,
                            backgroundColor: _coralSoft,
                            onTap: () => _openCreateScreen("Lost"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickActionCard(
                            title: "Report Found",
                            subtitle: "Found something?",
                            icon: Icons.volunteer_activism_rounded,
                            accentColor: _emerald,
                            backgroundColor: _emeraldSoft,
                            onTap: () => _openCreateScreen("Found"),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Browse Categories Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Browse Categories",
                          style: GoogleFonts.poppins(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: _darkText,
                          ),
                        ),
                        if (_selectedCategory != "All")
                          GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCategory = "All"),
                            child: Text(
                              "Reset",
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _coral,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Horizontal Category Chips
            SliverToBoxAdapter(
              child: SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final bool isSelected = _selectedCategory == cat.label;

                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedCategory = cat.label);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? _coral : _surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? _coral : _borderColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              cat.icon,
                              size: 16,
                              color: isSelected ? Colors.white : _mutedText,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              cat.label,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : _darkText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Recently Reported Section Header + Status Filter Pills
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Recently Reported",
                      style: GoogleFonts.poppins(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: _darkText,
                      ),
                    ),
                    Row(
                      children: ["All", "Lost", "Found"].map((status) {
                        final bool active = _selectedStatusFilter == status;
                        return Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedStatusFilter = status),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: active ? _darkText : _surface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: active ? _darkText : _borderColor,
                                ),
                              ),
                              child: Text(
                                status,
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: active ? Colors.white : _mutedText,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // Live Firestore Feed + Seeded Sample Items
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection("Post").snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];

                final List<_FeedItem> firestoreItems = docs.map((doc) {
                  final rawData = doc.data();
                  final Map<String, dynamic> data =
                  rawData is Map<String, dynamic>
                      ? rawData
                      : <String, dynamic>{};

                  final post = Post(
                    id: (data['id'] ?? doc.id).toString(),
                    userId: (data['user_id'] ?? '').toString(),
                    likeCnt: (data['like_cnt'] is int)
                        ? data['like_cnt'] as int
                        : 0,
                    commentCnt: (data['comment_cnt'] is int)
                        ? data['comment_cnt'] as int
                        : 0,
                    shareCnt: (data['share_cnt'] is int)
                        ? data['share_cnt'] as int
                        : 0,
                    caption: (data['caption'] ?? '').toString(),
                    location: (data['location'] ?? '').toString(),
                    imgUrl: (data['imgUrl'] ?? '').toString(),
                    createdAt: data['createdAt'] is Timestamp
                        ? data['createdAt'] as Timestamp
                        : Timestamp.now(),
                  );
                  return _FeedItem(
                    post: post,
                    meta: _ParsedPostMeta.fromFirestore(data, post.caption),
                  );
                }).toList();

                final List<_FeedItem> allItems = [
                  ...firestoreItems,
                  ..._buildSampleItems(),
                ];

                allItems.sort(
                      (a, b) => b.post.createdAt.compareTo(a.post.createdAt),
                );

                final filteredItems = allItems.where((item) {
                  final matchesQuery = _searchQuery.isEmpty ||
                      item.meta.title.toLowerCase().contains(_searchQuery) ||
                      item.meta.description
                          .toLowerCase()
                          .contains(_searchQuery) ||
                      item.post.location.toLowerCase().contains(_searchQuery);

                  final matchesCategory = _selectedCategory == "All" ||
                      item.meta.category.toLowerCase() ==
                          _selectedCategory.toLowerCase();

                  final matchesStatus = _selectedStatusFilter == "All" ||
                      item.meta.status.toLowerCase() ==
                          _selectedStatusFilter.toLowerCase();

                  return matchesQuery && matchesCategory && matchesStatus;
                }).toList();

                if (filteredItems.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: "No matching items found",
                      subtitle:
                      "Try clearing your filters or searching with different keywords.",
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final item = filteredItems[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _HomePostCard(
                            item: item,
                            onViewDetails: () => _showItemDetailsSheet(item),
                          ),
                        );
                      },
                      childCount: filteredItems.length,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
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

  void _showItemDetailsSheet(_FeedItem item) {
    final bool isLost = item.meta.status == "Lost";
    final String formattedTime = timeago.format(item.post.createdAt.toDate());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.55,
          maxChildSize: 0.94,
          expand: false,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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

                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: Image.network(
                        item.post.imgUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: _surface,
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              size: 42,
                              color: _mutedText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isLost ? _coralSoft : _emeraldSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.meta.status.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isLost ? _coral : _emerald,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _borderColor),
                        ),
                        child: Text(
                          item.meta.category,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: _darkText,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        formattedTime,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: _mutedText,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Text(
                    item.meta.title,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 18,
                        color: _coral,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.post.location.isNotEmpty
                              ? item.post.location
                              : "Location not specified",
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: _darkText,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(color: _borderColor),
                  const SizedBox(height: 12),

                  Text(
                    "Description",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.meta.description,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: _mutedText,
                      height: 1.55,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Reported By",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection("User")
                        .doc(item.post.userId)
                        .get(),
                    builder: (context, userSnap) {
                      final rawUser = userSnap.data?.data();
                      final Map<String, dynamic> userData =
                      rawUser is Map<String, dynamic>
                          ? rawUser
                          : <String, dynamic>{};

                      final String reporterName = (userData['name'] ??
                          item.fallbackReporter?.name ??
                          'Retrivo Member')
                          .toString();
                      final String reporterEmail = (userData['email'] ??
                          item.fallbackReporter?.email ??
                          '')
                          .toString();
                      final String reporterPhone = (userData['phone'] ??
                          item.fallbackReporter?.phone ??
                          '')
                          .toString();
                      final String reporterImg =
                      (userData['imgUrl'] ?? '').toString();

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: _borderColor),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 23,
                                  backgroundColor: _coralSoft,
                                  backgroundImage: reporterImg.isNotEmpty
                                      ? NetworkImage(reporterImg)
                                      : null,
                                  child: reporterImg.isEmpty
                                      ? Text(
                                    reporterName.isNotEmpty
                                        ? reporterName[0].toUpperCase()
                                        : "R",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w700,
                                      color: _coral,
                                    ),
                                  )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        reporterName,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: _darkText,
                                        ),
                                      ),
                                      if (reporterEmail.isNotEmpty)
                                        Text(
                                          reporterEmail,
                                          style: GoogleFonts.inter(
                                            fontSize: 12.5,
                                            color: _mutedText,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (reporterPhone.isNotEmpty ||
                                reporterEmail.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  if (reporterPhone.isNotEmpty)
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(text: reporterPhone),
                                          );
                                          Navigator.pop(sheetContext);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              behavior:
                                              SnackBarBehavior.floating,
                                              content: Text(
                                                "Phone copied: $reporterPhone",
                                              ),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: _coral,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.phone_outlined,
                                          size: 17,
                                        ),
                                        label: Text(
                                          reporterPhone,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (reporterPhone.isNotEmpty &&
                                      reporterEmail.isNotEmpty)
                                    const SizedBox(width: 8),
                                  if (reporterEmail.isNotEmpty)
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(text: reporterEmail),
                                          );
                                          Navigator.pop(sheetContext);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              behavior:
                                              SnackBarBehavior.floating,
                                              content: Text(
                                                "Email copied: $reporterEmail",
                                              ),
                                            ),
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: _darkText,
                                          side: const BorderSide(
                                            color: _borderColor,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.copy_rounded,
                                          size: 16,
                                          color: _coral,
                                        ),
                                        label: Text(
                                          "Copy Email",
                                          style: GoogleFonts.poppins(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1D26),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomePostCard extends StatelessWidget {
  const _HomePostCard({
    required this.item,
    required this.onViewDetails,
  });

  final _FeedItem item;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final bool isLost = item.meta.status == "Lost";
    const Color coral = Color(0xFFE0746E);
    const Color coralSoft = Color(0xFFFCECEB);
    const Color emerald = Color(0xFF2E9E75);
    const Color emeraldSoft = Color(0xFFE8F7F1);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEAECEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 185,
                width: double.infinity,
                child: Image.network(
                  item.post.imgUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFFAFAFC),
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 38,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isLost ? coralSoft : emeraldSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.meta.status.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isLost ? coral : emerald,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.meta.category,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.meta.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1D26),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: coral,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.post.location.isNotEmpty
                            ? item.post.location
                            : "Unknown location",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: Color(0xFF9CA3AF),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      timeago.format(item.post.createdAt.toDate()),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton(
                    onPressed: onViewDetails,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: coral,
                      side: const BorderSide(color: coral, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "View Details",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

class _ReporterInfo {
  final String name;
  final String email;
  final String phone;

  const _ReporterInfo({
    required this.name,
    required this.email,
    required this.phone,
  });
}

class _FeedItem {
  final Post post;
  final _ParsedPostMeta meta;
  final _ReporterInfo? fallbackReporter;

  _FeedItem({
    required this.post,
    required this.meta,
    this.fallbackReporter,
  });
}

class _ParsedPostMeta {
  final String status;
  final String category;
  final String title;
  final String description;

  _ParsedPostMeta({
    required this.status,
    required this.category,
    required this.title,
    required this.description,
  });

  factory _ParsedPostMeta.fromFirestore(
      Map<String, dynamic> data,
      String rawCaption,
      ) {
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

      return _ParsedPostMeta(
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

    return _ParsedPostMeta(
      status: inferredStatus,
      category: (data['category'] ?? "Others").toString(),
      title: rawCaption.isNotEmpty ? rawCaption : "Reported Item",
      description:
      rawCaption.isNotEmpty ? rawCaption : "No description provided.",
    );
  }
}