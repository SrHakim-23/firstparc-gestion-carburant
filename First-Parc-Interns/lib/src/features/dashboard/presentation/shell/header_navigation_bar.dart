import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:First_Parc_Web/src/features/dashboard/presentation/shell/menu_data.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/shell/menu_utils.dart';

const _navAccentStart = Color(0xFF1E88E5);
const _navAccentEnd = Color(0xFF1565C0);
const _navBlue = Color(0xFF0D47A1);

class HeaderNavigationBar extends StatefulWidget {
  const HeaderNavigationBar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.accessibleMenuSet,
    this.isCompact = false,
    this.userName,
    this.userRole,
    this.userMenuItems,
    this.onUserMenuItemSelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final Set<String> accessibleMenuSet;
  final bool isCompact;
  final String? userName;
  final String? userRole;
  final List<String>? userMenuItems;
  final ValueChanged<String>? onUserMenuItemSelected;

  @override
  State<HeaderNavigationBar> createState() => _HeaderNavigationBarState();
}

class _HeaderNavigationBarState extends State<HeaderNavigationBar> {
  @override
  Widget build(BuildContext context) {
    final filteredStructure =
        MenuData.filteredStructure(widget.accessibleMenuSet);
    final List<Widget> navItems = [];
    List<String> userMenuItems = widget.userMenuItems ?? const [];

    filteredStructure.forEach((category, subCategories) {
      if (subCategories.isEmpty) {
        return;
      }

      if (category == 'Fichier') {
        userMenuItems = subCategories.values
            .expand((items) => items)
            .where(
              (item) =>
                  item.trim().isNotEmpty &&
                  item != 'Connexion' &&
                  item != 'Quitter',
            )
            .toList();
        return;
      }

      final bool hasActiveItem = widget.selectedCategory == category;

      navItems.add(
        Padding(
          padding: EdgeInsets.symmetric(horizontal: widget.isCompact ? 6 : 10),
          child: _CategoryNavButton(
            icon: MenuData.iconForCategory(category),
            label: category,
            isActive: hasActiveItem,
            isCompact: widget.isCompact,
            onTap: () => widget.onCategorySelected(category),
          ),
        ),
      );
    });

    if (navItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.white,
        elevation: widget.isCompact ? 2 : 4,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.isCompact ? 12 : 28,
              vertical: widget.isCompact ? 8 : 14,
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 160),
                  child: Image.asset(
                    'assets/images/Header_Logo2.png',
                    height: widget.isCompact ? 44 : 56,
                    fit: BoxFit.contain,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: navItems),
                  ),
                ),
                if (_shouldShowUserInfo) ...[
                  SizedBox(width: widget.isCompact ? 8 : 20),
                  _UserInfoChip(
                    name: widget.userName!,
                    role: widget.userRole,
                    isCompact: widget.isCompact,
                    menuItems: userMenuItems,
                    onItemSelected: widget.onUserMenuItemSelected,
                    showDetails: false,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _shouldShowUserInfo =>
      (widget.userName != null && widget.userName!.trim().isNotEmpty);
}

class _CategoryNavButton extends StatefulWidget {
  const _CategoryNavButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isCompact,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final bool isCompact;
  final VoidCallback onTap;

  @override
  State<_CategoryNavButton> createState() => _CategoryNavButtonState();
}

class _CategoryNavButtonState extends State<_CategoryNavButton> {
  bool _isHovered = false;
  bool _showLabel = false;
  Timer? _labelTimer;

  void _handleHoverChange(bool value) {
    if (_isHovered == value) return;

    setState(() {
      _isHovered = value;
      if (!value) {
        _showLabel = false;
      }
    });

    _labelTimer?.cancel();
    if (value) {
      _labelTimer = Timer(const Duration(milliseconds: 140), () {
        if (!mounted || !_isHovered) return;
        setState(() => _showLabel = true);
      });
    }
  }

  @override
  void dispose() {
    _labelTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _handleHoverChange(true),
      onExit: (_) => _handleHoverChange(false),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.onTap,
        child: _NavigationIcon(
          icon: widget.icon,
          label: widget.label,
          isActive: widget.isActive,
          isCompact: widget.isCompact,
          isHovered: _isHovered,
          showLabel: _showLabel,
        ),
      ),
    );
  }
}

class _NavigationIcon extends StatelessWidget {
  const _NavigationIcon({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isCompact,
    required this.isHovered,
    required this.showLabel,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final bool isCompact;
  final bool isHovered;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final double iconSize = isCompact ? 20 : 26;
    final double horizontalPadding = 12;
    final double size = isCompact ? 44 : 56;
    final double labelSpace = isCompact ? 90 : 140;
    
    // Calculate minimum width needed for icon + padding + spacing
    final double minWidth = iconSize + (horizontalPadding * 2) + 4;
    final double targetWidth = isHovered ? size + labelSpace : size;
    
    // Ensure targetWidth is never less than minWidth
    final double actualWidth = math.max(targetWidth, minWidth);

    final bool highlight = isActive || isHovered;
    final Color iconColor =
        highlight ? Colors.white : _navBlue.withValues(alpha: 0.8);
    final Color labelColor =
        highlight ? Colors.white : _navBlue.withValues(alpha: 0.9);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: actualWidth,
      height: size,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        gradient: highlight
            ? const LinearGradient(
                colors: [_navAccentStart, _navAccentEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: highlight ? null : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlight
              ? _navAccentStart.withValues(alpha: 0.6)
              : Colors.grey[200]!,
          width: highlight ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (highlight ? _navAccentEnd : _navBlue)
                .withValues(alpha: highlight ? 0.32 : 0.12),
            blurRadius: highlight ? 20 : 10,
            offset: Offset(0, highlight ? 8 : 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: iconColor,
            size: iconSize,
          ),
          if (showLabel) ...[
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  fontSize: isCompact ? 12 : 14,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UserInfoChip extends StatefulWidget {
  const _UserInfoChip({
    required this.name,
    this.role,
    required this.isCompact,
    required this.menuItems,
    this.onItemSelected,
    this.showDetails = true,
  });

  final String name;
  final String? role;
  final bool isCompact;
  final List<String> menuItems;
  final ValueChanged<String>? onItemSelected;
  final bool showDetails;

  @override
  State<_UserInfoChip> createState() => _UserInfoChipState();
}

class _UserInfoChipState extends State<_UserInfoChip> {
  final GlobalKey _chipKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  bool _isMenuOpen = false;
  Size? _chipSize;
  Offset? _chipOffset;

  bool get _hasMenu =>
      widget.menuItems.isNotEmpty && widget.onItemSelected != null;

  String get _initials {
    final parts = widget.name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) {
      return '';
    }
    if (parts.length == 1) {
      return parts.first
          .substring(0, math.min(2, parts.first.length))
          .toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  void _toggleMenu() {
    if (!_hasMenu) {
      return;
    }
    if (_isMenuOpen) {
      _closeMenu();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    final renderBox =
        _chipKey.currentContext?.findRenderObject() as RenderBox?;
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (renderBox == null || overlayBox == null) return;

    _chipSize = renderBox.size;
    _chipOffset = renderBox.localToGlobal(Offset.zero, ancestor: overlayBox);
    _overlayEntry = _buildOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isMenuOpen = true);
  }

  void _closeMenu({bool fromDispose = false}) {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (fromDispose) {
      // We are in dispose: never call setState here
      _isMenuOpen = false;
      return;
    }

    if (!mounted) return;

    setState(() => _isMenuOpen = false);
  }

  OverlayEntry _buildOverlayEntry() {
    final double chipWidth = _chipSize?.width ?? 280;
    final double chipHeight = _chipSize?.height ?? 0;
    final double minWidth = widget.isCompact ? 240 : 280;
    final double width = math.max(chipWidth, minWidth);
    final double offsetY = chipHeight + (widget.isCompact ? 6 : 8);
    final mediaQuery = MediaQuery.of(context);
    final double screenWidth = mediaQuery.size.width;
    final double rawLeft =
        ((_chipOffset?.dx ?? 0) + chipWidth) - width;
    final double minLeft = 12;
    final double maxLeft = screenWidth - width - 12;
    final double left = rawLeft.clamp(
      minLeft,
      math.max(minLeft, maxLeft),
    );
    final double top = (_chipOffset?.dy ?? 0) + offsetY;

    final headerSection = Container(
      padding: EdgeInsets.all(widget.isCompact ? 14 : 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_navBlue, Color(0xFF16336A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [_navAccentStart, _navAccentEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: CircleAvatar(
              radius: widget.isCompact ? 20 : 24,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              child: Text(
                _initials,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: widget.isCompact ? 14 : 16,
                ),
              ),
            ),
          ),
          SizedBox(width: widget.isCompact ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: TextStyle(
                    fontSize: widget.isCompact ? 14 : 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.role != null && widget.role!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.18),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                    child: Text(
                      widget.role!,
                      style: TextStyle(
                        fontSize: widget.isCompact ? 10 : 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    final overlayChildren = <Widget>[
      headerSection,
      const SizedBox(height: 8),
      Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              _navBlue.withValues(alpha: 0.2),
              Colors.transparent,
            ],
          ),
        ),
      ),
    ];

    if (widget.menuItems.isNotEmpty) {
      overlayChildren.add(
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              vertical: widget.isCompact ? 6 : 8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: widget.menuItems
                  .map(
                    (item) => _UserMenuItemTile(
                      label: item,
                      icon: MenuUtils.getIconForItem(item),
                      isCompact: widget.isCompact,
                      onTap: () {
                        widget.onItemSelected?.call(item);
                        _closeMenu();
                      },
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      );
    }

    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _closeMenu,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(color: Colors.transparent),
            ),
            Positioned(
              left: left,
              top: top,
              child: Material(
                elevation: 0,
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: width,
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: overlayChildren,
                      ),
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

  @override
  void dispose() {
    // Close the overlay without triggering setState during dispose
    _closeMenu(fromDispose: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double avatarSize = widget.isCompact ? 32 : 36;

    final chipContent = _UserChipContent(
      key: _chipKey,
      avatarSize: avatarSize,
      initials: _initials,
      isCompact: widget.isCompact,
      textColor: _navBlue,
      name: widget.name,
      role: widget.role,
      isExpanded: _isMenuOpen,
      hasMenu: _hasMenu,
      showDetails: widget.showDetails,
    );

    return MouseRegion(
      cursor: _hasMenu ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: InkWell(
        onTap: _hasMenu ? _toggleMenu : null,
        borderRadius: BorderRadius.circular(28),
        splashColor: Colors.white.withValues(alpha: 0.12),
        highlightColor: Colors.white.withValues(alpha: 0.08),
        child: chipContent,
      ),
    );
  }
}

class _UserChipContent extends StatelessWidget {
  const _UserChipContent({
    super.key,
    required this.avatarSize,
    required this.initials,
    required this.isCompact,
    required this.textColor,
    required this.name,
    this.role,
    this.isExpanded = false,
    required this.hasMenu,
    this.showDetails = true,
  });

  final double avatarSize;
  final String initials;
  final bool isCompact;
  final Color textColor;
  final String name;
  final String? role;
  final bool isExpanded;
  final bool hasMenu;
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding =
        showDetails ? (isCompact ? 12 : 18) : (isCompact ? 6 : 8);
    final double verticalPadding =
        showDetails ? (isCompact ? 7 : 10) : (isCompact ? 4 : 6);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _navBlue.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [_navBlue, _navBlue],
              ),
            ),
            child: CircleAvatar(
              radius: avatarSize / 2,
              backgroundColor: Colors.white,
              child: Text(
                initials,
                style: TextStyle(
                  color: _navBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: isCompact ? 12 : 14,
                ),
              ),
            ),
          ),
          if (showDetails) ...[
            SizedBox(width: isCompact ? 8 : 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: isCompact ? 12 : 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (role != null && role!.trim().isNotEmpty)
                    Text(
                      role!,
                      style: TextStyle(
                        fontSize: isCompact ? 10 : 12,
                        color: textColor.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (hasMenu) ...[
              SizedBox(width: isCompact ? 6 : 8),
              AnimatedRotation(
                turns: isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: isCompact ? 18 : 20,
                  color: _navBlue.withValues(alpha: 0.7),
                ),
              ),
            ],
          ] else if (hasMenu) ...[
            SizedBox(width: isCompact ? 6 : 8),
            AnimatedRotation(
              turns: isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: isCompact ? 18 : 20,
                color: _navBlue.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UserMenuItemTile extends StatefulWidget {
  const _UserMenuItemTile({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.isCompact,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isCompact;

  @override
  State<_UserMenuItemTile> createState() => _UserMenuItemTileState();
}

class _UserMenuItemTileState extends State<_UserMenuItemTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: EdgeInsets.symmetric(
          horizontal: widget.isCompact ? 6 : 8,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: _isHovered
              ? _navBlue.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.isCompact ? 12 : 14,
              vertical: widget.isCompact ? 10 : 12,
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: _isHovered
                        ? const LinearGradient(
                            colors: [_navAccentStart, _navAccentEnd],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: _isHovered
                        ? null
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 18,
                    color: _isHovered
                        ? Colors.white
                        : _navBlue.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: _isHovered ? FontWeight.w600 : FontWeight.w500,
                      color: _isHovered ? _navBlue : _navBlue.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                if (_isHovered)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}