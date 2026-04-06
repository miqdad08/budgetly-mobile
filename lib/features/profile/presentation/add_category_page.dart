import 'package:budgetly/common_widgets/custom_app_bar.dart';
import 'package:budgetly/common_widgets/custom_button.dart';
import 'package:budgetly/features/main_nav/main_nav.dart';
import 'package:dynamic_icons/dynamic_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../finance/domain/category.dart';
import 'bloc/categories_bloc/categories_bloc.dart';

class AddCategoryPage extends StatefulWidget {
  static const String routeName = 'category-form-page';
  final Category? category;

  const AddCategoryPage({super.key, this.category});

  @override
  State<AddCategoryPage> createState() => _AddCategoryPageState();
}

class _AddCategoryPageState extends State<AddCategoryPage> {
  final TextEditingController _nameController = TextEditingController();
  String _selectedType = 'expense';
  String _selectedIcon = 'restaurant';
  int _selectedColorIndex = 0;

  final List<Color> _colorOptions = [
    const Color(0xff10b981), // emerald
    const Color(0xff3b82f6), // blue
    const Color(0xff8b5cf6), // purple
    const Color(0xfff97316), // orange
    const Color(0xfff59e0b), // amber
    const Color(0xffec4899), // pink
    const Color(0xff14b8a6), // teal
  ];

  final List<String> _colorNames = [
    '0xff10b981',
    '0xff3b82f6',
    '0xff8b5cf6',
    '0xfff97316',
    '0xfff59e0b',
    '0xffec4899',
    '0xff14b8a6',
  ];

  final List<String> _iconOptions = [
    'restaurant',
    'shopping_bag',
    'commute',
    'movie',
    'fitness_center',
    'work',
    'payments',
    'savings',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = widget.category!.name;
      _selectedType = widget.category!.type;
      _selectedIcon = widget.category!.icon;
      final colorIndex = _colorNames.indexOf(widget.category!.color);
      if (colorIndex != -1) _selectedColorIndex = colorIndex;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveCategory() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter category name')),
      );
      return;
    }
    final selectedColor = _colorNames[_selectedColorIndex];
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id.toString();

    if (widget.category != null) {

      context.read<CategoriesBloc>().add(
        UpdateCategory(
          id: widget.category!.id,
          userId: userId,
          name: name,
          type: _selectedType,
          icon: _selectedIcon,
          color: selectedColor,
        ),
      );
    } else {
      // Add
      context.read<CategoriesBloc>().add(
        AddCategory(
          userId: userId,
          name: name,
          type: _selectedType,
          icon: _selectedIcon,
          color: selectedColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.category != null;
    return BlocConsumer<CategoriesBloc, CategoriesState>(
      listener: (context, state) {
        if (state is CategoriesOperationSuccess) {
          context.pushNamed(MainPage.routeName, extra: 3);
        } else if (state is CategoriesFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: CustomAppBar(
            title: isEdit ? "Edit Category" : "New Category",
            showBackButton: true,
          ),
          backgroundColor: AppTheme.surface,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  _buildTypeToggle(),
                  const SizedBox(height: 28),
                  _buildTextField(
                    label: 'Category Name',
                    hint: 'e.g. Groceries, Entertainment...',
                    controller: _nameController,
                  ),
                  const SizedBox(height: 28),
                  _buildIconSelector(),
                  const SizedBox(height: 28),
                  _buildColorSelector(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
            child: CustomButton(
              isLoading: state is CategoriesLoading,
              text: isEdit ? 'Update Category' : 'Save Category',
              onPressed: _saveCategory,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTypeToggle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'CATEGORY TYPE',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 1.2,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            children: [
              _typeButton('expense', 'Expense'),
              _typeButton('income', 'Income'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _typeButton(String type, String label) {
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.surfaceContainerLowest : Colors.transparent,
            borderRadius: BorderRadius.circular(100),
            boxShadow: isSelected
                ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isSelected ? AppTheme.primary : AppTheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 0, bottom: 8),
          child: Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 1.2,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(fontSize: 16, color: AppTheme.onSurface),
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIconSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'SELECT ICON',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 1.2,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: List.generate(_iconOptions.length, (index) {
              final iconName = _iconOptions[index];
              final isSelected = _selectedIcon == iconName;
              return GestureDetector(
                onTap: () => setState(() => _selectedIcon = iconName),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryContainer : AppTheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected ? Border.all(color: AppTheme.primary, width: 2) : null,
                  ),
                  child: DynamicIcons.getIconFromName(
                    iconName,
                    size: 28,
                    color: isSelected ? AppTheme.primary : AppTheme.onSurfaceVariant,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildColorSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'CATEGORY COLOR',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 1.2,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: List.generate(_colorOptions.length, (index) {
              final isSelected = _selectedColorIndex == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedColorIndex = index),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _colorOptions[index],
                    shape: BoxShape.circle,
                    border: isSelected ? Border.all(color: AppTheme.primary, width: 3) : null,
                    boxShadow: isSelected
                        ? [BoxShadow(color: _colorOptions[index].withOpacity(0.4), blurRadius: 8)]
                        : null,
                  ),
                  child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 28) : null,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}