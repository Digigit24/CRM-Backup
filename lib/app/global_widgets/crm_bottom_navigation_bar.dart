import 'package:crm/app/global_widgets/crm_bottom_sheet_wrapper.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'package:crm/app/services/theme_service.dart';

class CrmBottomNavigationBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;
  final Function(String) onAddAction;

  const CrmBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAddAction,
  });

  @override
  State<CrmBottomNavigationBar> createState() => _CrmBottomNavigationBarState();
}

class _CrmBottomNavigationBarState extends State<CrmBottomNavigationBar>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _rippleController;
  late AnimationController _fabController;
  late AnimationController _menuController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rippleAnimation;
  late Animation<double> _fabRotation;
  late Animation<double> _fabScale;
  late Animation<double> _menuSlideAnimation;
  late Animation<double> _menuFadeAnimation;

  bool _isFabPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _menuController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOutQuart),
    );

    _fabRotation = Tween<double>(begin: 0.0, end: 0.125).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );

    _fabScale = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );

    _menuSlideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _menuController, curve: Curves.easeOutCubic),
    );

    _menuFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _menuController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _rippleController.dispose();
    _fabController.dispose();
    _menuController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_isFabPressed) {
      _closeMenu();
      return;
    }

    _rippleController.forward().then((_) {
      _rippleController.reset();
    });
    widget.onTap(index);
  }

  void _onFabPressed() {
    setState(() {
      _isFabPressed = !_isFabPressed;
    });

    if (_isFabPressed) {
      _fabController.forward();
      _menuController.forward();
    } else {
      _closeMenu();
    }
  }

  void _closeMenu() {
    setState(() {
      _isFabPressed = false;
    });
    _fabController.reverse();
    _menuController.reverse();
  }

  void _onMenuItemTapped(CrmBottomSheetType type) {
    _closeMenu();

    // Use a slight delay to ensure menu animation completes
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          useRootNavigator: false,
          isDismissible: true,
          enableDrag: true,
          builder: (BuildContext context) => CrmBottomSheetWrapper(type: type),
        ).catchError((error) {
          // Handle any errors that might occur
          print('Error opening bottom sheet: $error');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error opening form: ${error.toString()}'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService.to;
    final primary = themeService.primaryColor;
    final secondary = themeService.secondaryColor;
    final isDark = themeService.isDarkMode;

    final backgroundColor = isDark
        ? const Color(0xFF1A1A1A).withOpacity(0.95)
        : Colors.white.withOpacity(0.95);

    final borderColor = isDark
        ? Colors.white.withOpacity(0.1)
        : Colors.black.withOpacity(0.08);

    return SizedBox(
      height: _isFabPressed ? MediaQuery.of(context).size.height : 120,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Backdrop overlay - positioned to cover entire screen when menu is open
          if (_isFabPressed)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _menuFadeAnimation,
                builder: (context, child) {
                  return GestureDetector(
                    onTap: _closeMenu,
                    child: Container(
                      color: Colors.black.withOpacity(
                        0.2 * _menuFadeAnimation.value,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  );
                },
              ),
            ),

          // Main navigation bar - positioned at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withOpacity(0.4)
                              : primary.withOpacity(0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: isDark
                              ? Colors.white.withOpacity(0.05)
                              : Colors.white.withOpacity(0.8),
                          blurRadius: 1,
                          offset: const Offset(0, 1),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: Container(
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: borderColor, width: 1),
                            gradient: isDark
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Colors.white.withOpacity(0.1),
                                      Colors.white.withOpacity(0.05),
                                    ],
                                  )
                                : null,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final itemWidth = constraints.maxWidth / 5;
                              return Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildNavItem(
                                    icon: Icons.dashboard_rounded,
                                    activeIcon: Icons.dashboard,
                                    label: 'Dashboard',
                                    index: 0,
                                    primary: primary,
                                    secondary: secondary,
                                    isDark: isDark,
                                    maxWidth: itemWidth,
                                  ),
                                  _buildNavItem(
                                    icon: Icons.view_kanban_outlined,
                                    activeIcon: Icons.view_kanban,
                                    label: 'Kanban',
                                    index: 1,
                                    primary: primary,
                                    secondary: secondary,
                                    isDark: isDark,
                                    maxWidth: itemWidth,
                                  ),
                                  SizedBox(width: itemWidth),
                                  _buildNavItem(
                                    icon: Icons.task_alt_outlined,
                                    activeIcon: Icons.task_alt,
                                    label: 'Tasks',
                                    index: 2,
                                    primary: primary,
                                    secondary: secondary,
                                    isDark: isDark,
                                    maxWidth: itemWidth,
                                  ),
                                  _buildNavItem(
                                    icon: Icons.account_balance_wallet_outlined,
                                    activeIcon: Icons.account_balance_wallet,
                                    label: 'Finance',
                                    index: 3,
                                    primary: primary,
                                    secondary: secondary,
                                    isDark: isDark,
                                    maxWidth: itemWidth,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Floating Action Button - positioned above navigation bar
          Positioned(
            bottom: 64,
            child: AnimatedBuilder(
              animation: Listenable.merge([_fabRotation, _fabScale]),
              builder: (context, child) {
                return Transform.rotate(
                  angle: _fabRotation.value * 2 * math.pi,
                  child: Transform.scale(
                    scale: _fabScale.value,
                    child: Container(
                      height: 64,
                      width: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            primary,
                            primary.withOpacity(0.8),
                            primary.withBlue(math.min(255, primary.blue + 30)),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          stops: const [0.0, 0.5, 1.0],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withOpacity(0.4),
                            blurRadius: _isFabPressed ? 20 : 16,
                            offset: const Offset(0, 8),
                            spreadRadius: _isFabPressed ? 2 : 0,
                          ),
                          BoxShadow(
                            color: primary.withOpacity(0.2),
                            blurRadius: _isFabPressed ? 40 : 32,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _onFabPressed,
                          borderRadius: BorderRadius.circular(32),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (child, animation) {
                                return RotationTransition(
                                  turns: animation,
                                  child: ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                                );
                              },
                              child: Icon(
                                _isFabPressed
                                    ? Icons.close_rounded
                                    : Icons.add_rounded,
                                key: ValueKey(_isFabPressed),
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Floating Add Menu - positioned above FAB
          if (_isFabPressed)
            Positioned(
              bottom: 140,
              left: 16,
              right: 16,
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _menuSlideAnimation,
                  _menuFadeAnimation,
                ]),
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _menuSlideAnimation.value),
                    child: Opacity(
                      opacity: _menuFadeAnimation.value,
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                                spreadRadius: 0,
                              ),
                              BoxShadow(
                                color: primary.withOpacity(0.1),
                                blurRadius: 60,
                                offset: const Offset(0, 20),
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(
                                          0xFF2A2A2A,
                                        ).withOpacity(0.95)
                                      : Colors.white.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withOpacity(0.1)
                                        : Colors.black.withOpacity(0.08),
                                    width: 1,
                                  ),
                                  gradient: isDark
                                      ? LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.white.withOpacity(0.1),
                                            Colors.white.withOpacity(0.05),
                                          ],
                                        )
                                      : null,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Handle bar with glow effect
                                    Container(
                                      margin: const EdgeInsets.only(top: 12),
                                      height: 4,
                                      width: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(2),
                                        gradient: LinearGradient(
                                          colors: [
                                            primary.withOpacity(0.6),
                                            primary.withOpacity(0.3),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: primary.withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Title with enhanced typography
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        24,
                                        20,
                                        24,
                                        16,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: primary.withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              Icons.add_rounded,
                                              color: primary,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Quick Actions',
                                                  style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                    color: isDark
                                                        ? Colors.white
                                                        : Colors.black87,
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                                Text(
                                                  'Choose what to add',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: isDark
                                                        ? Colors.white60
                                                        : Colors.black54,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Enhanced menu options
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: Column(
                                        children: [
                                          _buildEnhancedAddOption(
                                            icon: Icons.person_add_rounded,
                                            title: 'Add Lead',
                                            subtitle: 'Create a new lead',
                                            color: const Color(0xFF4CAF50),
                                            onTap: () => _onMenuItemTapped(
                                              CrmBottomSheetType.leads,
                                            ),
                                            isDark: isDark,
                                          ),
                                          _buildEnhancedAddOption(
                                            icon: Icons.task_alt_rounded,
                                            title: 'Add Task',
                                            subtitle: 'Create a new task',
                                            color: const Color(0xFFFF9800),
                                            onTap: () => _onMenuItemTapped(
                                              CrmBottomSheetType.tasks,
                                            ),
                                            isDark: isDark,
                                          ),
                                          _buildEnhancedAddOption(
                                            icon: Icons.event_note_rounded,
                                            title: 'Add Activity',
                                            subtitle: 'Schedule an activity',
                                            color: const Color(0xFF2196F3),
                                            onTap: () => _onMenuItemTapped(
                                              CrmBottomSheetType.activities,
                                            ),
                                            isDark: isDark,
                                          ),
                                          _buildEnhancedAddOption(
                                            icon: Icons.payment_rounded,
                                            title: 'Add Payment',
                                            subtitle: 'Record a payment',
                                            color: const Color(0xFF9C27B0),
                                            onTap: () => _onMenuItemTapped(
                                              CrmBottomSheetType.payments,
                                            ),
                                            isDark: isDark,
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEnhancedAddOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.08)
                  : Colors.black.withOpacity(0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.2), width: 1),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color.withOpacity(0.05), color.withOpacity(0.02)],
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.2), color.withOpacity(0.1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: color.withOpacity(0.3), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : Colors.black87,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white60 : Colors.black54,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required Color primary,
    required Color secondary,
    required bool isDark,
    required double maxWidth,
  }) {
    final isActive = widget.currentIndex == index;
    final inactiveColor = isDark ? Colors.white60 : Colors.black54;

    final gradientColors = _getGradientColors(index, primary, secondary);

    return SizedBox(
      width: maxWidth,
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            vertical: 6,
            horizontal: isActive ? 4 : 0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: isActive ? 1 : 0),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutBack,
                builder: (context, activeValue, child) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutQuart,
                    height: 44,
                    width: (44 + (8 * activeValue)).clamp(44.0, maxWidth - 16),
                    decoration: BoxDecoration(
                      gradient: isActive
                          ? LinearGradient(
                              colors: gradientColors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : LinearGradient(
                              colors: [
                                (isDark ? Colors.white : Colors.black)
                                    .withOpacity(0.05),
                                (isDark ? Colors.white : Colors.black)
                                    .withOpacity(0.02),
                              ],
                            ),
                      borderRadius: BorderRadius.circular(
                        16 + (4 * activeValue),
                      ),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: gradientColors.first.withOpacity(0.3),
                                blurRadius: 12 * activeValue,
                                offset: const Offset(0, 4),
                                spreadRadius: 2 * activeValue,
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: (isDark ? Colors.white : Colors.black)
                                    .withOpacity(0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isActive)
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 800),
                            curve: Curves.easeInOut,
                            builder: (context, glowValue, child) {
                              return Container(
                                height: 44,
                                width: (44 + (8 * activeValue)).clamp(
                                  44.0,
                                  maxWidth - 16,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    16 + (4 * activeValue),
                                  ),
                                  gradient: RadialGradient(
                                    colors: [
                                      gradientColors.first.withOpacity(
                                        0.1 * glowValue,
                                      ),
                                      gradientColors.last.withOpacity(
                                        0.05 * glowValue,
                                      ),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.7, 1.0],
                                  ),
                                ),
                              );
                            },
                          ),
                        Transform.scale(
                          scale: 0.85 + (0.15 * activeValue),
                          child: Transform.translate(
                            offset: Offset(0, -2 * activeValue),
                            child: Icon(
                              isActive ? activeIcon : icon,
                              color: isActive
                                  ? (isDark ? Colors.black87 : Colors.white)
                                  : inactiveColor,
                              size: 22 + (2 * activeValue),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 4),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: isActive ? 1 : 0),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutQuart,
                builder: (context, labelValue, child) {
                  return Transform.translate(
                    offset: Offset(0, 2 * (1 - labelValue)),
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutQuart,
                      style: TextStyle(
                        color: isActive
                            ? Color.lerp(
                                inactiveColor,
                                gradientColors.first,
                                labelValue,
                              )
                            : inactiveColor,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 11 + (0.5 * labelValue),
                        letterSpacing: 0.5 + (0.2 * labelValue),
                        height: 1.2,
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _getGradientColors(int index, Color primary, Color secondary) {
    switch (index) {
      case 0: // Dashboard
        return [primary, primary.withBlue(255)];
      case 1: // Kanban
        return [const Color(0xFF4CAF50), const Color(0xFF8BC34A)];
      case 2: // Tasks
        return [const Color(0xFFFF9800), const Color(0xFFFFB74D)];
      case 3: // Finance
        return [const Color(0xFF9C27B0), const Color(0xFFBA68C8)];
      default:
        return [primary, secondary];
    }
  }
}
