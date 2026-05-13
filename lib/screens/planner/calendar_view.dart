import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../common_widgets/app_colors.dart';
import '../../common_widgets/app_text_styles.dart';
import '../../models/idea_model.dart';
import '../../services/idea_service.dart';
import '../ideas/idea_detail_screen.dart';

class CalendarViewScreen extends StatefulWidget {
  const CalendarViewScreen({super.key});

  @override
  State<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends State<CalendarViewScreen> {
  final IdeaService _ideaService = IdeaService();
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedDay = DateTime.utc(now.year, now.month, now.day);
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Calendar Planner',
          style: AppTextStyles.h5.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: StreamBuilder<List<Idea>>(
        stream: _ideaService.getIdeasStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'Error loading data: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final allIdeas = snapshot.data ?? [];
          final plannedIdeas = allIdeas
              .where((i) => i.plannedDetails != null)
              .toList();

          return LayoutBuilder(
            builder: (context, constraints) {
              bool isWide = constraints.maxWidth > 800;

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left Side: Calendar
                    Expanded(
                      flex: 3,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _buildCalendarSection(plannedIdeas),
                      ),
                    ),
                    const VerticalDivider(width: 1, color: AppColors.divider),
                    // Right Side: Details & Stats (Independently scrollable)
                    Expanded(
                      flex: 2,
                      child: SingleChildScrollView(
                        child: _buildRightSidePanel(allIdeas, plannedIdeas),
                      ),
                    ),
                  ],
                );
              } else {
                // Mobile View: One continuous scroll
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildCalendarSection(plannedIdeas),
                      const Divider(height: 1, color: AppColors.divider),
                      _buildRightSidePanel(allIdeas, plannedIdeas),
                    ],
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildCalendarSection(List<Idea> plannedIdeas) {
    final now = DateTime.now();
    final firstDay = DateTime.utc(now.year - 5, 1, 1);
    final lastDay = DateTime.utc(now.year + 5, 12, 31);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: TableCalendar(
        firstDay: firstDay,
        lastDay: lastDay,
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        onPageChanged: (focusedDay) {
          setState(() {
            _focusedDay = focusedDay;
          });
        },
        onFormatChanged: (format) {
          setState(() {
            _calendarFormat = format;
          });
        },
        eventLoader: (day) {
          return plannedIdeas.where((idea) {
            final sd = idea.plannedDetails?.scheduleDate.toLocal();
            if (sd == null) return false;
            return sd.year == day.year &&
                sd.month == day.month &&
                sd.day == day.day;
          }).toList();
        },
        calendarStyle: CalendarStyle(
          todayDecoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withOpacity(0.5),
              width: 1,
            ),
          ),
          selectedDecoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.success.withOpacity(0.25),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          defaultTextStyle: const TextStyle(color: AppColors.textPrimary),
          todayTextStyle: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
          outsideTextStyle: const TextStyle(color: AppColors.textTertiary),
          weekendTextStyle: const TextStyle(color: AppColors.textSecondary),
        ),
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, date, events) {
            if (events.isEmpty) return const SizedBox();
            return Positioned(
              right: 1,
              bottom: 1,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.warning,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  '${events.length}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: true,
          titleCentered: true,
          titleTextStyle: AppTextStyles.h6.copyWith(
            color: AppColors.textPrimary,
          ),
          leftChevronIcon: const Icon(
            Icons.chevron_left,
            color: AppColors.primary,
          ),
          rightChevronIcon: const Icon(
            Icons.chevron_right,
            color: AppColors.primary,
          ),
          formatButtonTextStyle: const TextStyle(color: AppColors.primary),
          formatButtonDecoration: BoxDecoration(
            border: Border.all(color: AppColors.primary),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _buildRightSidePanel(List<Idea> allIdeas, List<Idea> plannedIdeas) {
    final selectedDayIdeas = plannedIdeas.where((idea) {
      final sd = idea.plannedDetails?.scheduleDate.toLocal();
      if (sd == null || _selectedDay == null) return false;
      return sd.year == _selectedDay!.year &&
          sd.month == _selectedDay!.month &&
          sd.day == _selectedDay!.day;
    }).toList();

    // Filter ideas for the currently focused month to show in the stats grid
    final monthlyIdeas = allIdeas.where((idea) {
      final sd = idea.plannedDetails?.scheduleDate;
      if (sd == null) return false;
      return sd.year == _focusedDay.year && sd.month == _focusedDay.month;
    }).toList();

    return Container(
      color: AppColors.cardBackground.withOpacity(0.5),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Monthly Overview Section (Stats)
          Text(
            'Monthly Overview - ${DateFormat('MMMM').format(_focusedDay)}',
            style: AppTextStyles.h6.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildStatsGrid(monthlyIdeas),
          const SizedBox(height: 32),

          // Feature Planning Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Daily Planner',
                  style: AppTextStyles.h6.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _selectedDay == null
                ? 'Select a date'
                : DateFormat('EEEE, MMM dd').format(_selectedDay!),
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          selectedDayIdeas.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/empty-planner-illustration.png',
                          width: 140,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No content planned for this day',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: selectedDayIdeas.length,
                  itemBuilder: (context, index) {
                    final idea = selectedDayIdeas[index];
                    return _buildSmallIdeaCard(idea);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(List<Idea> monthlyIdeas) {
    final total = monthlyIdeas.length;
    final planned = monthlyIdeas
        .where((i) => i.status == IdeaStatus.planned)
        .length;
    final posted = monthlyIdeas
        .where((i) => i.status == IdeaStatus.posted)
        .length;
    final reused = monthlyIdeas.where((i) => i.isReused).length;

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.2,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildStatItem('Month Hub', total.toString(), AppColors.primary),
        _buildStatItem('Planned', planned.toString(), AppColors.warning),
        _buildStatItem('Posted', posted.toString(), AppColors.success),
        _buildStatItem('Reused', reused.toString(), AppColors.accent1),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.7),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSmallIdeaCard(Idea idea) {
    return Card(
      color: AppColors.cardBackground,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: idea.thumbnailUrl != null && idea.thumbnailUrl!.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(
                  idea.thumbnailUrl!,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildPlaceholderIcon(),
                ),
              )
            : _buildPlaceholderIcon(),
        title: Text(
          idea.title.isNotEmpty ? idea.title : idea.text,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Builder(
          builder: (context) {
            final time = idea.plannedDetails?.scheduleTime;
            return Text(
              'Schedule: ${time ?? 'Full Day'}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            );
          },
        ),
        trailing: const Icon(
          CupertinoIcons.chevron_right,
          color: AppColors.textTertiary,
          size: 16,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => IdeaDetailScreen(ideaId: idea.id),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(
        CupertinoIcons.lightbulb,
        color: AppColors.primary.withOpacity(0.3),
        size: 20,
      ),
    );
  }
}
