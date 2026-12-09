import 'package:flutter/material.dart';

import '../data/recipe_data.dart';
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

  String get _selectedDateKey => _dateKey(_selectedDate);

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  void _changeMonth(int amount) {
    final month = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + amount,
    );
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    final day = _selectedDate.day <= lastDay ? _selectedDate.day : lastDay;

    setState(() {
      _displayedMonth = month;
      _selectedDate = DateTime(month.year, month.month, day);
    });
  }

  Future<void> _selectMonthAndYear() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (selected == null || !mounted) return;

    setState(() {
      _selectedDate = selected;
      _displayedMonth = DateTime(selected.year, selected.month);
    });
  }

  @override
  Widget build(BuildContext context) {
    const weekDays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;
    final firstWeekday =
        DateTime(_displayedMonth.year, _displayedMonth.month).weekday % 7;
    final plannedDates = appState.mealPlan.map((entry) => entry.date).toSet();
    final todaysMeals = appState.mealsForDate(_selectedDateKey);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(
          'Calendar',
          style: Theme.of(context).textTheme.displayLarge
              ?.copyWith(fontSize: 22),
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
                children: [
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                    color: AppColors.orange,
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: _selectMonthAndYear,
                      child: Text(
                        '${_monthNames[_displayedMonth.month - 1]} '
                        '${_displayedMonth.year}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_right_rounded),
                    color: AppColors.orange,
                  ),
                ],
              ),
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
                itemCount: firstWeekday + daysInMonth,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemBuilder: (context, i) {
                  if (i < firstWeekday) return const SizedBox.shrink();
                  final day = i - firstWeekday + 1;
                  final date = DateTime(
                    _displayedMonth.year,
                    _displayedMonth.month,
                    day,
                  );
                  final selected = date == _selectedDate;
                  final hasPlan = plannedDates.contains(_dateKey(date));
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _selectedDate = date),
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
                            '$day',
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
          'Rencana ${_selectedDate.day} '
          '${_monthNames[_selectedDate.month - 1]}',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 10),
        if (todaysMeals.isEmpty)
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

class _PlannedMealRow extends StatelessWidget {
  const _PlannedMealRow({required this.entry, required this.onTap});

  final MealPlanEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final recipe = dummyRecipes.firstWhere(
      (r) => r.id == entry.recipeId,
      orElse: () => dummyRecipes.first,
    );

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
              child: RecipeImage(
                recipeTitle: recipe.title,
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
                    recipe.title,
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
