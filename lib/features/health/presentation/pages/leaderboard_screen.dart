import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/datasources/exercise_data.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final ScrollController _scrollController = ScrollController();

  bool _showAll = false;
  String _myExerciseName = "";

  // Firebase Data Variables
  List<DocumentSnapshot> _usersData = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMoreData = true;
  static const int _limit = 50;
  DocumentSnapshot? _lastDocument;

  @override
  void initState() {
    super.initState();
    _loadMyExercise();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        _loadMoreData();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMyExercise() async {
    final prefs = await SharedPreferences.getInstance();
    final exerciseId = prefs.getString('selected_exercise_id');

    if (exerciseId != null) {
      if (exerciseId == '1') _myExerciseName = "O'tirib turish";
      else if (exerciseId == '2') _myExerciseName = "Planka";
      else if (exerciseId == '3') _myExerciseName = "Yugurish";
      else if (exerciseId == '4') _myExerciseName = "Turnik";
      else {
        final exercise = ExerciseData.exercises.firstWhere(
              (e) => e['id'] == exerciseId,
          orElse: () => {'title': ''},
        );
        _myExerciseName = exercise['title'];
      }
    }

    if (_myExerciseName.isEmpty) {
      _showAll = true;
    }

    _fetchFirstBatch();
  }

  // --- FIREBASE LOGIKASI ---

  Future<void> _fetchFirstBatch() async {
    setState(() {
      _isLoading = true;
      _usersData.clear();
      _lastDocument = null;
      _hasMoreData = true;
    });

    try {
      Query query = FirebaseFirestore.instance.collection('leaderboard');

      if (!_showAll && _myExerciseName.isNotEmpty) {
        query = query.where('exercise', isEqualTo: _myExerciseName);
      }

      // Tartiblash: Eng ko'p vaqtdan boshlab
      query = query.orderBy('mins', descending: true).limit(_limit);

      final QuerySnapshot querySnapshot = await query.get();

      if (querySnapshot.docs.isNotEmpty) {
        _lastDocument = querySnapshot.docs.last;
        _usersData.addAll(querySnapshot.docs);
      } else {
        _hasMoreData = false;
      }
    } catch (e) {
      debugPrint("Xatolik: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMoreData() async {
    if (_isLoadingMore || !_hasMoreData || _lastDocument == null) return;

    setState(() => _isLoadingMore = true);

    try {
      Query query = FirebaseFirestore.instance.collection('leaderboard');

      if (!_showAll && _myExerciseName.isNotEmpty) {
        query = query.where('exercise', isEqualTo: _myExerciseName);
      }

      query = query
          .orderBy('mins', descending: true)
          .startAfterDocument(_lastDocument!)
          .limit(_limit);

      final QuerySnapshot querySnapshot = await query.get();

      if (querySnapshot.docs.isNotEmpty) {
        _lastDocument = querySnapshot.docs.last;
        _usersData.addAll(querySnapshot.docs);
        if (querySnapshot.docs.length < _limit) _hasMoreData = false;
      } else {
        _hasMoreData = false;
      }
    } catch (e) {
      debugPrint("Load More Xatolik: $e");
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  void _onFilterChanged(bool showAll) {
    if (_showAll != showAll) {
      setState(() {
        _showAll = showAll;
      });
      _fetchFirstBatch();
    }
  }

  // YORDAMCHI FUNKSIYA: Vaqtni chiroyli formatlash
  String _formatTime(dynamic mins) {
    if (mins == null) return "0 daq";

    // Raqamga o'tkazish (int yoki double bo'lishi mumkin)
    num value = 0;
    if (mins is int) value = mins;
    if (mins is double) value = mins;

    if (value <= 0) return "0 daq";

    // Agar 1 daqiqadan kam bo'lsa
    if (value < 1) return "< 1 daq";

    // Butun qismini olish
    return "${value.toInt()} daq";
  }

  @override
  Widget build(BuildContext context) {
    List<DocumentSnapshot> top3 = [];
    List<DocumentSnapshot> restList = [];

    if (_usersData.length >= 3) {
      top3 = _usersData.sublist(0, 3);
      restList = _usersData.sublist(3);
    } else {
      top3 = _usersData;
      restList = [];
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Liderlar Reytingi")),
      body: Column(
        children: [
          // FILTR TUGMALARI
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildFilterBtn("Mening mashqim", !_showAll)),
                  Expanded(child: _buildFilterBtn("Barchasi", _showAll)),
                ],
              ),
            ),
          ),

          if (!_showAll && _myExerciseName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                "$_myExerciseName bo'yicha yetakchilar",
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
              ),
            ),

          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_usersData.isEmpty)
            const Expanded(child: Center(child: Text("Hozircha ma'lumot yo'q")))
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchFirstBatch,
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    // PODIUM QISMI
                    if (top3.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: SizedBox(
                                height: 180,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (top3.length >= 2)
                                      _buildPodiumPlace(top3[1], 2, const Color(0xFFC0C0C0), 130),
                                    if (top3.isNotEmpty)
                                      _buildPodiumPlace(top3[0], 1, const Color(0xFFFFD700), 160),
                                    if (top3.length >= 3)
                                      _buildPodiumPlace(top3[2], 3, const Color(0xFFCD7F32), 130),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              height: 20,
                              margin: const EdgeInsets.symmetric(horizontal: 40),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue.withOpacity(0.1),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // RO'YXAT QISMI
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final userDoc = restList[index];
                          final userData = userDoc.data() as Map<String, dynamic>;
                          final rank = top3.length + index + 1;
                          final String timeStr = _formatTime(userData['mins']);

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.grey.shade100,
                                child: Text(
                                  "$rank",
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54),
                                ),
                              ),
                              title: Text(userData['name'] ?? 'Noma\'lum', style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text("Mashq: ${userData['exercise'] ?? ''}"),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  timeStr,
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: restList.length,
                      ),
                    ),

                    // LOADING MORE
                    if (_isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterBtn(String text, bool isActive) {
    return GestureDetector(
      onTap: () => _onFilterChanged(text == "Barchasi"),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildPodiumPlace(DocumentSnapshot userDoc, int rank, Color color, double height) {
    final user = userDoc.data() as Map<String, dynamic>;
    final String name = user['name'] ?? 'User';
    final String timeStr = _formatTime(user['mins']);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Icon(Icons.emoji_events, color: color, size: rank == 1 ? 35 : 28),
          const SizedBox(height: 5),
          Container(
            width: rank == 1 ? 70 : 55,
            height: rank == 1 ? 70 : 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: color, width: 3),
              boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10)],
            ),
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(
                    fontSize: rank == 1 ? 28 : 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlueDark
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 80,
            child: Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: rank == 1 ? 16 : 14
                )
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
            child: Text(
                timeStr,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)
            ),
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}