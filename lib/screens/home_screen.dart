import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/db/database_helper.dart';
import 'package:table_calendar/table_calendar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> tasks = [];
  List<Map<String, dynamic>> filteredTasks = [];
  final searchController = TextEditingController();
  int _selectedIndex = 0;
  DateTime selectedDate = DateTime.now();
  String taskTab = 'Active';

  // Palette Warna Modern & Clean
  final Color primaryColor = const Color(0xFF5D8BF4);
  final Color backgroundColor = const Color(0xFFF8FAFF);
  final Color textDark = const Color(0xFF1A1A1A);
  final Color textGrey = const Color(0xFF9E9E9E);

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadTasks() async {
    final data = await DatabaseHelper.instance.getTasks();
    if (!mounted) return;
    setState(() {
      tasks = data;
      applyFilter();
    });
  }

  void applyFilter() {
    List<Map<String, dynamic>> result = tasks;
    result = result.where((task) {
      return taskTab == 'Active' ? task['isDone'] == 0 : task['isDone'] == 1;
    }).toList();

    final query = searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((task) {
        return task['title'].toString().toLowerCase().contains(query);
      }).toList();
    }
    filteredTasks = result;
  }

  void _showNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.notifications_active, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text("TaskFlow Notification System is Active!"),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        backgroundColor: primaryColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High': return Colors.redAccent;
      case 'Medium': return Colors.orangeAccent;
      case 'Low': return Colors.greenAccent;
      default: return textGrey;
    }
  }

  // Fungsi untuk menandai tanggal yang ada tugasnya di kalender
  List<dynamic> _getEventsForDay(DateTime day) {
    return tasks.where((task) {
      if (task['dueDate'] == null) return false;
      final d = DateTime.tryParse(task['dueDate'].toString());
      return d != null && isSameDay(d, day);
    }).toList();
  }

  // ================= MODERN HEADER =================
  Widget _buildProfessionalHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      decoration: BoxDecoration(color: backgroundColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "TaskFlow",
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              GestureDetector(
                onTap: _showNotification,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                        ],
                      ),
                      child: Icon(Icons.notifications_active_outlined, color: primaryColor, size: 24),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Text(
            "Welcome Back,",
            style: TextStyle(color: textGrey, fontSize: 16, fontWeight: FontWeight.w500),
          ),
          Text(
            "Nazla Khayra!",
            style: TextStyle(
              color: textDark,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }

  // ================= CATEGORY SECTION =================
  Widget buildCategorySection() {
    int count(String cat) => tasks.where((t) => t['category'] == cat).length;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          _categoryCard("Work", "${count('Work')} Tasks", [const Color(0xFF8EACFD), const Color(0xFF5D8BF4)]),
          const SizedBox(width: 15),
          _categoryCard("School", "${count('School')} Tasks", [const Color(0xFF91E4FB), const Color(0xFF54C5EB)]),
          const SizedBox(width: 15),
          _categoryCard("Personal", "${count('Personal')} Tasks", [const Color(0xFFFDC39A), const Color(0xFFF6916B)]),
        ],
      ),
    );
  }

  Widget _categoryCard(String title, String subtitle, List<Color> colors) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: colors[1].withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.folder_copy_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12)),
        ],
      ),
    );
  }

  // ================= TASK CARD (WITH BLUE LIST ACCENT) =================
  Widget _taskCard(Map<String, dynamic> task) {
    String priority = task['priority'] ?? 'Low';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 15, left: 20, right: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: primaryColor, width: 6)), // Aksen List Biru Profesional
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Transform.scale(
                scale: 1.1,
                child: Checkbox(
                  value: task['isDone'] == 1,
                  activeColor: primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  onChanged: (_) async {
                    await DatabaseHelper.instance.updateTask({
                      ...task,
                      'isDone': task['isDone'] == 1 ? 0 : 1,
                    });
                    await loadTasks();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task['title'] ?? '', 
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: task['isDone'] == 1 ? TextDecoration.lineThrough : null,
                        color: task['isDone'] == 1 ? textGrey : textDark,
                      )),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 7, height: 7,
                          decoration: BoxDecoration(color: _getPriorityColor(priority), shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text("${task['category']} • $priority", style: TextStyle(color: textGrey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_note_rounded, color: Colors.blueAccent, size: 26),
                onPressed: () => showTaskDialog(task: task),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 24),
                onPressed: () async {
                  await DatabaseHelper.instance.deleteTask(task['id']);
                  await loadTasks();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= DIALOGS & OTHER BUILDERS =================
  void showTaskDialog({Map<String, dynamic>? task}) {
    final titleController = TextEditingController(text: task?['title'] ?? '');
    String selectedCategory = task?['category'] ?? 'Personal';
    String selectedPriority = task?['priority'] ?? 'Low';
    DateTime? dueDate = task?['dueDate'] != null ? DateTime.tryParse(task!['dueDate'].toString()) : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        child: StatefulBuilder(
          builder: (context, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(task == null ? "Add New Task" : "Edit Task", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  hintText: "What needs to be done?", 
                  filled: true, 
                  fillColor: Colors.grey[100], 
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: InputDecoration(labelText: 'Category', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      items: ['Personal', 'Work', 'School'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (val) => setModalState(() => selectedCategory = val!),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedPriority,
                      decoration: InputDecoration(labelText: 'Priority', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      items: ['Low', 'Medium', 'High'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (val) => setModalState(() => selectedPriority = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey[300]!)),
                title: Text(dueDate == null ? "Set Due Date" : DateFormat('dd MMMM yyyy').format(dueDate!)),
                leading: Icon(Icons.calendar_month, color: primaryColor),
                onTap: () async {
                  final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));
                  if (picked != null) setModalState(() => dueDate = picked);
                },
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor, 
                  foregroundColor: Colors.white, 
                  minimumSize: const Size(double.infinity, 55), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                onPressed: () async {
                  if (titleController.text.isEmpty) return;
                  final data = {
                    'title': titleController.text,
                    'category': selectedCategory,
                    'priority': selectedPriority,
                    'dueDate': dueDate?.toIso8601String(),
                    'isDone': task?['isDone'] ?? 0,
                  };
                  if (task == null) {
                    await DatabaseHelper.instance.insertTask(data);
                  } else {
                    await DatabaseHelper.instance.updateTask({'id': task['id'], ...data});
                  }
                  await loadTasks();
                  if (mounted) Navigator.pop(context);
                },
                child: Text(task == null ? "Create Task" : "Update Task", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 35),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHomeContent() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: const SizedBox(height: 10)),
        SliverToBoxAdapter(child: _buildProfessionalHeader()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextField(
              controller: searchController,
              onChanged: (_) => applyFilter(),
              decoration: InputDecoration(
                hintText: "Search your tasks...",
                prefixIcon: Icon(Icons.search, color: textGrey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.black.withOpacity(0.02))),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: const Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Text("Categories", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
          ),
        ),
        SliverToBoxAdapter(child: buildCategorySection()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                _tabButton("Active"),
                const SizedBox(width: 30),
                _tabButton("Completed"),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _taskCard(filteredTasks[index]),
            childCount: filteredTasks.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _tabButton(String label) {
    bool isActive = taskTab == label;
    return GestureDetector(
      onTap: () {
        setState(() => taskTab = label);
        applyFilter();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label, 
            style: TextStyle(
              fontSize: 18, 
              fontWeight: FontWeight.bold, 
              color: isActive ? primaryColor : textGrey,
            ),
          ),
          if (isActive) 
            Container(
              margin: const EdgeInsets.only(top: 6), 
              height: 4, 
              width: 20, 
              decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(10)),
            )
        ],
      ),
    );
  }

  Widget buildCalendarContent() {
    return Column(
      children: [
        const SizedBox(height: 60),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text("Task Calendar", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textDark)),
        ),
        const SizedBox(height: 10),
        TableCalendar(
          firstDay: DateTime(2020),
          lastDay: DateTime(2100),
          focusedDay: selectedDate,
          eventLoader: _getEventsForDay, // Marker titik orange untuk tanggal bertugas
          headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
          selectedDayPredicate: (day) => isSameDay(selectedDate, day),
          onDaySelected: (day, _) => setState(() => selectedDate = day),
          calendarStyle: CalendarStyle(
            selectedDecoration: BoxDecoration(color: primaryColor, shape: BoxShape.circle),
            todayDecoration: BoxDecoration(color: primaryColor.withOpacity(0.2), shape: BoxShape.circle),
            todayTextStyle: TextStyle(color: primaryColor),
            markerDecoration: const BoxDecoration(color: Colors.orangeAccent, shape: BoxShape.circle), // Style marker
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: tasks.where((task) {
              if (task['dueDate'] == null) return false;
              final d = DateTime.tryParse(task['dueDate'].toString());
              return d != null && isSameDay(d, selectedDate);
            }).map((task) => _taskCard(task)).toList(),
          ),
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: _selectedIndex == 0 ? buildHomeContent() : buildCalendarContent(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () => showTaskDialog(),
        backgroundColor: primaryColor,
        elevation: 10,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 35),
      ),
      bottomNavigationBar: BottomAppBar(
        height: 70,
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 10,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(Icons.grid_view_rounded, size: 28, color: _selectedIndex == 0 ? primaryColor : textGrey), 
              onPressed: () => setState(() => _selectedIndex = 0),
            ),
            const SizedBox(width: 40),
            IconButton(
              icon: Icon(Icons.calendar_today_rounded, size: 26, color: _selectedIndex == 1 ? primaryColor : textGrey), 
              onPressed: () => setState(() => _selectedIndex = 1),
            ),
          ],
        ),
      ),
    );
  }
}