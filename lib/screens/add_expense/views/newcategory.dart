import 'package:budget_manager/core/utils/helpers/add_expense_page/category_validation_helper.dart';
import 'package:budget_manager/screens/add_expense/blocs/create_categoryblocs/create_category_bloc.dart';
import 'package:budget_manager/screens/add_expense/views/icon.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class NewCategory extends StatefulWidget {
  final String type;

  const NewCategory({super.key, this.type = TransactionTypes.expense});

  @override
  State<NewCategory> createState() => _NewCategoryState();
}

class _NewCategoryState extends State<NewCategory> {
  final TextEditingController _nameController = TextEditingController();
  IconData? _selectedIcon;
  Color? _selectedColor;
  String? _selectedIconName;

  static const List<Color> _palette = [
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFF2563EB),
    Color(0xFF06B6D4),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFFEC4899),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _openIconPicker() {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: extraColors.container,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: icons.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final item = icons[index];
            final icon = item['icon'] as IconData;
            final isSelected = _selectedIcon == icon;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedIcon = icon;
                  _selectedIconName = item['name'] as String;
                });
                Navigator.pop(sheetContext);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primary
                      : extraColors.filledColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? colorScheme.primary
                        : extraColors.border,
                  ),
                ),
                child: Icon(
                  icon,
                  color: isSelected
                      ? AppTheme.onBrandGradient(context)
                      : extraColors.iconColor,
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openColorPicker() {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;

    showModalBottomSheet(
      context: context,
      backgroundColor: extraColors.container,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: _palette.map((color) {
              final isSelected = _selectedColor == color;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedColor = color;
                  });
                  Navigator.pop(sheetContext);
                },
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: color,
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: extraColors.container,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Create ${widget.type} Category',
        style: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              maxLength: 50,
              style: TextStyle(color: extraColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Category name',
                labelStyle: TextStyle(color: extraColors.fadeText),
                counterText: '',
                filled: true,
                fillColor: extraColors.filledColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              readOnly: true,
              onTap: _openIconPicker,
              style: TextStyle(color: extraColors.textPrimary),
              decoration: InputDecoration(
                hintText: _selectedIconName ?? 'Select icon',
                hintStyle: TextStyle(color: extraColors.textPrimary),
                filled: true,
                fillColor: extraColors.filledColor,
                prefixIcon: Icon(
                  _selectedIcon ?? Icons.category_outlined,
                  color: colorScheme.primary,
                ),
                suffixIcon: Icon(Icons.expand_more, color: extraColors.fadeText),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              readOnly: true,
              onTap: _openColorPicker,
              style: TextStyle(color: extraColors.textPrimary),
              decoration: InputDecoration(
                hintText: _selectedColor == null
                    ? 'Select color'
                    : 'Color selected',
                hintStyle: TextStyle(color: extraColors.textPrimary),
                filled: true,
                fillColor: extraColors.filledColor,
                prefixIcon: Container(
                  margin: const EdgeInsets.all(12),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: _selectedColor ?? colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                suffixIcon: Icon(Icons.palette_outlined, color: extraColors.fadeText),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppTheme.brandGradient(context),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    final error = CategoryValidationHelper.validate(
                      categoryName: _nameController.text,
                      selectedIcon: _selectedIcon,
                      selectedColor: _selectedColor,
                    );

                    if (error != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error)),
                      );
                      return;
                    }

                    final colorHex = _selectedColor!
                        .toARGB32()
                        .toRadixString(16)
                        .padLeft(8, '0')
                        .toUpperCase();

                    final category = Category(
                      categoryId: const Uuid().v4(),
                      name: _nameController.text.trim(),
                      icon: _selectedIconName ?? 'other',
                      color: '#$colorHex',
                      todayExpense: 0,
                      type: widget.type,
                    );

                    context
                        .read<CreateCategoryBloc>()
                        .add(CreateCategory(category: category));

                    Navigator.pop(context);
                  },
                  child: Text(
                    'Save Category',
                    style: TextStyle(
                      color: AppTheme.onBrandGradient(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
