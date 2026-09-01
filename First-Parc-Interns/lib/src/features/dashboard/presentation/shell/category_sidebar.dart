import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:First_Parc_Web/src/features/dashboard/presentation/shell/menu_utils.dart';

const _sidebarAccentStart = Color(0xFF0D47A1);
const _sidebarAccentEnd = Color(0xFF42A5F5);
const _sidebarBlue = Color(0xFF0D47A1);
const _sidebarBackdrop = Color(0xFFE3F2FD);

class CategorySidebar extends StatelessWidget {
  const CategorySidebar({
    super.key,
    required this.category,
    required this.sections,
    required this.selectedItem,
    required this.selectedSection,
    required this.onSectionSelected,
    required this.onItemSelected,
    required this.isCompact,
    this.isCollapsed = false,
    this.onToggleCollapse,
  });

  final String category;
  final Map<String, List<String>> sections;
  final String selectedItem;
  final String selectedSection;
  final ValueChanged<String> onSectionSelected;
  final void Function(String item, String category, String section)
      onItemSelected;
  final bool isCompact;
  final bool isCollapsed;
  final VoidCallback? onToggleCollapse;

  @override
  Widget build(BuildContext context) {
    final sectionEntries = sections.entries.toList();
    final double expandedWidth = isCompact ? 240 : 300;
    final double collapsedWidth = 78;
    final double panelWidth = isCollapsed ? collapsedWidth : expandedWidth;

    Widget buildHeader() {
      return Padding(
        padding: EdgeInsets.fromLTRB(isCollapsed ? 12 : 20, 20, 12, 12),
        child: Row(
          children: [
            if (!isCollapsed)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey[900],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 3,
                      width: 46,
                      decoration: BoxDecoration(
                        color: _sidebarAccentStart,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              )
            else
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Tooltip(
                      message: category,
                      child: Icon(
                        Icons.widgets_outlined,
                        color: _sidebarBlue,
                      ),
                    ),
                  ],
                ),
              ),
            if (onToggleCollapse != null)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onToggleCollapse,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _sidebarBackdrop.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isCollapsed ? Icons.chevron_right : Icons.chevron_left,
                      color: _sidebarBlue,
                      size: 20,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    Widget buildCollapsedContent() {
      MapEntry<String, List<String>>? targetSection;

      if (selectedSection.trim().isNotEmpty) {
        for (final entry in sectionEntries) {
          if (entry.key == selectedSection && entry.value.isNotEmpty) {
            targetSection = entry;
            break;
          }
        }
      }

      targetSection ??= () {
        for (final entry in sectionEntries) {
          if (entry.value.isNotEmpty) return entry;
        }
        return null;
      }();

      final items = targetSection?.value ?? const [];
      final sectionTitle = targetSection?.key ?? '';

      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return _SidebarItem(
            item: items[index],
            isSelected: items[index] == selectedItem,
            onTap: () => onItemSelected(items[index], category, sectionTitle),
            isCollapsed: true,
          );
        },
      );
    }

    Widget buildExpandedContent() {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        itemCount: sectionEntries.length,
        itemBuilder: (context, index) {
          final entry = sectionEntries[index];
          if (entry.value.isEmpty) {
            return const SizedBox.shrink();
          }
          return _SidebarSection(
            category: category,
            title: entry.key,
            items: entry.value,
            isExpanded: selectedSection == entry.key,
            selectedItem: selectedItem,
            onSectionSelected: () => onSectionSelected(entry.key),
            onItemSelected: onItemSelected,
          );
        },
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: panelWidth,
      margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _sidebarBackdrop.withOpacity(0.85),
            Colors.white,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Keep collapsed visuals while the panel is mid-animation and narrow
              final bool effectiveCollapsed =
                  isCollapsed || constraints.maxWidth < 140;
              return Container(
                color: Colors.white.withOpacity(0.85),
                child: Column(
                  crossAxisAlignment: effectiveCollapsed
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    buildHeader(),
                    Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            _sidebarAccentStart.withOpacity(0.35),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: effectiveCollapsed
                          ? buildCollapsedContent()
                          : buildExpandedContent(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SidebarSection extends StatelessWidget {
  const _SidebarSection({
    required this.category,
    required this.title,
    required this.items,
    required this.isExpanded,
    required this.selectedItem,
    required this.onSectionSelected,
    required this.onItemSelected,
  });

  final String category;
  final String title;
  final List<String> items;
  final bool isExpanded;
  final String selectedItem;
  final VoidCallback onSectionSelected;
  final void Function(String item, String category, String section)
      onItemSelected;

  @override
  Widget build(BuildContext context) {
    final bool hasTitle = title.trim().isNotEmpty;
    final bool showItems = !hasTitle || isExpanded;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasTitle)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onSectionSelected,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isExpanded
                          ? _sidebarAccentStart.withOpacity(0.7)
                          : Colors.white.withOpacity(0.4),
                    ),
                    gradient: isExpanded
                        ? const LinearGradient(
                            colors: [_sidebarAccentStart, _sidebarAccentEnd],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: isExpanded
                        ? null
                        : _sidebarBackdrop.withOpacity(0.4),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isExpanded
                                ? Colors.white
                                : Colors.grey[800],
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      Icon(
                        isExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        color: isExpanded
                            ? Colors.white
                            : Colors.grey[500],
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (showItems) ...[
            const SizedBox(height: 8),
            ...items.map(
              (item) => _SidebarItem(
                item: item,
                isSelected: item == selectedItem,
                onTap: () => onItemSelected(item, category, title),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
    this.isCollapsed = false,
  });

  final String item;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isCollapsed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? 4 : 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? _sidebarAccentStart.withOpacity(0.16)
                  : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(
                  color: isSelected
                      ? _sidebarAccentStart
                      : Colors.white.withOpacity(0.4),
                  width: 3.5,
                ),
              ),
            ),
            child: Row(
              mainAxisSize:
                  isCollapsed ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Tooltip(
                  message: item,
                  preferBelow: false,
                  child: Icon(
                    MenuUtils.getIconForItem(item),
                    size: 18,
                    color: isSelected
                        ? _sidebarBlue
                        : _sidebarBlue.withOpacity(0.7),
                  ),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected
                            ? _sidebarBlue
                            : _sidebarBlue.withOpacity(0.85),
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.arrow_right,
                        color: _sidebarAccentStart, size: 18),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

