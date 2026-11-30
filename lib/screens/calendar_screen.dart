import 'package:flutter/material.dart';

import '../models/meal_plan_entry.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_image.dart';
import 'meal_plan_form_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  DateTime _displayedMonth = DateTime(2026, 9);
  DateTime _selectedDate = DateTime(2026, 9, 10);

  String get _selectedDateKey => [
    _selectedDate.year.toString().padLeft(4, '0'),
    _selectedDate.month.toString().padLeft(2, '0'),
    _selectedDate.day.toString().padLeft(2, '0'),
  ].join('-');

  void _changeMonth(int offset) {
    final month = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + offset,
    );
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    setState(() {
      _displayedMonth = month;
      _selectedDate = DateTime(
        month.year,
        month.month,
        _selectedDate.day.clamp(1, lastDay),
      );
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: appState,
    builder: (context, _) => _buildCalendar(context),
  );

  Widget _buildCalendar(BuildContext context) {
    const weekDays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final firstDayOffset =
        DateTime(_displayedMonth.year, _displayedMonth.month).weekday % 7;
    final daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;
    final daysWithPlan = appState.mealPlan.map((e) => e.date).toSet();
    final todaysMeals = appState.mealsForDate(_selectedDateKey);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        if (appState.errorMessage != null)
          _DataErrorBanner(message: appState.errorMessage!),
        Text(
          'Calendar',
          style: Theme.of(context).textTheme.displayLarge
              ?.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => _changeMonth(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Center(
                child: Text(
                  '${_monthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: () => _changeMonth(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              Row(
                children: weekDays
                    .map(
                      (d) => Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: firstDayOffset + daysInMonth,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemBuilder: (context, i) {
                  if (i < firstDayOffset) return const SizedBox.shrink();

                  final date = i - firstDayOffset + 1;
                  final selected =
                      date == _selectedDate.day &&
                      _displayedMonth.year == _selectedDate.year &&
                      _displayedMonth.month == _selectedDate.month;
                  final dateKey = [
                    _displayedMonth.year.toString().padLeft(4, '0'),
                    _displayedMonth.month.toString().padLeft(2, '0'),
                    date.toString().padLeft(2, '0'),
                  ].join('-');
                  final hasPlan = daysWithPlan.contains(dateKey);
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(
                      () => _selectedDate = DateTime(
                        _displayedMonth.year,
                        _displayedMonth.month,
                        date,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected ? AppColors.orange : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$date',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: selected ? Colors.white : AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: hasPlan
                                  ? (selected ? Colors.white : AppColors.orange)
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Rencana ${_selectedDate.day} ${_monthNames[_selectedDate.month - 1]} ${_selectedDate.year}',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 10),
        if (!appState.mealPlansLoaded)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              appState.errorMessage ?? 'Memuat rencana makan...',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          )
        else if (todaysMeals.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text(
              'Belum ada rencana di tanggal ini.',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          )
        else
          ...todaysMeals.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PlannedMealRow(
                entry: entry,
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MealPlanFormScreen(
                        date: _selectedDateKey,
                        existingEntry: entry,
                      ),
                    ),
                  );
                  setState(() {});
                },
              ),
            ),
          ),
        const SizedBox(height: 4),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MealPlanFormScreen(date: _selectedDateKey),
              ),
            );
            setState(() {});
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line, width: 1.4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Text(
                '+ Tambah rencana makan',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DataErrorBanner extends StatelessWidget {
  const _DataErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFFBEAE6),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      'Data Firebase belum tersinkron: $message',
      style: const TextStyle(fontSize: 12, color: AppColors.red),
    ),
  );
}

class _PlannedMealRow extends StatelessWidget {
  const _PlannedMealRow({required this.entry, required this.onTap});

  final MealPlanEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final recipe = appState.recipeById(entry.recipeId);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: recipe == null
                  ? Container(
                      width: 40,
                      height: 40,
                      color: AppColors.orangeLight,
                      child: const Icon(
                        Icons.image_outlined,
                        color: AppColors.orange,
                      ),
                    )
                  : RecipeImage(
                      recipe: recipe,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      showPlaceholderIcon: false,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.mealType,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.orange,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    recipe?.title ?? 'Resep tidak tersedia',
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
