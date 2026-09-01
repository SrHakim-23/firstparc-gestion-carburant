import 'dart:math' as math;

import 'package:flutter/material.dart';

class TableColumnDefinition {
  const TableColumnDefinition({
    required this.label,
    required this.width,
  });

  final String label;
  final double width;
}

class GradientTableCard extends StatelessWidget {
  const GradientTableCard({
    super.key,
    required this.title,
    required this.columns,
    required this.rows,
    this.addButtonLabel = 'Ajouter',
    this.addButtonIcon = Icons.add,
    this.onAddPressed,
    this.emptyPlaceholder,
    this.accentStartColor = const Color(0xFF0D47A1),
    this.accentEndColor = const Color(0xFF42A5F5),
    this.minTableWidth = 1040,
    this.columnSpacing = 20,
    this.horizontalScrollController,
    this.showHorizontalScrollbar = false,
    this.leadingHeader,
    this.trailingActions,
    this.columnFilters,
  }) : assert(columnFilters == null || columnFilters.length == columns.length);

  final String title;
  final List<TableColumnDefinition> columns;
  final List<Widget> rows;
  final String addButtonLabel;
  final IconData addButtonIcon;
  final VoidCallback? onAddPressed;
  final Widget? emptyPlaceholder;
  final Color accentStartColor;
  final Color accentEndColor;
  final double minTableWidth;
  final double columnSpacing;
  final ScrollController? horizontalScrollController;
  final bool showHorizontalScrollbar;
  final Widget? leadingHeader;
  final List<Widget>? trailingActions;
  final List<Widget>? columnFilters;
  List<Widget> _intersperseWidgets(List<Widget> widgets, Widget separator) {
    if (widgets.isEmpty) return widgets;
    final List<Widget> result = [];
    for (int i = 0; i < widgets.length; i++) {
      result.add(widgets[i]);
      if (i != widgets.length - 1) {
        result.add(separator);
      }
    }
    return result;
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isPrimary = false,
  }) {
    final Color primaryColor = accentStartColor;
    if (isPrimary) {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          side: BorderSide(color: primaryColor.withOpacity(0.1)),
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryColor,
        side: BorderSide(color: primaryColor.withOpacity(0.6)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double baseWidth = columns.isEmpty
        ? 0
        : columns
            .map((col) => col.width)
            .reduce((value, element) => value + element);
    final double spacingWidth =
        columnSpacing * (columns.isNotEmpty ? (columns.length - 1) : 0);
    final double leadingWidth = leadingHeader != null ? 54 : 0; // 42 + 12 gap
    final double computedWidth =
        baseWidth + spacingWidth + leadingWidth + 26; // padding
    final double tableWidth = math.max(minTableWidth, computedWidth);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accentStartColor, accentEndColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: accentEndColor.withOpacity(0.18),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF7F9FF),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: accentStartColor,
                      ),
                ),
                Row(
                  children: [
                    if (trailingActions != null && trailingActions!.isNotEmpty)
                      ..._intersperseWidgets(trailingActions!, const SizedBox(width: 8)),
                    if (trailingActions != null && trailingActions!.isNotEmpty)
                      const SizedBox(width: 8),
                    if (onAddPressed != null)
                      _actionButton(
                        icon: addButtonIcon,
                        label: addButtonLabel,
                        onPressed: onAddPressed!,
                        isPrimary: trailingActions == null || trailingActions!.isEmpty,
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildScrollableTable(tableWidth),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollableTable(double tableWidth) {
    List<Widget> children = [
      Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            if (leadingHeader != null) ...[
              SizedBox(width: 42, child: leadingHeader),
              const SizedBox(width: 12),
            ],
            for (int i = 0; i < columns.length; i++) ...[
              SizedBox(
                width: columns[i].width,
                child: Text(
                  columns[i].label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937),
                    fontSize: 15,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              if (i != columns.length - 1)
                SizedBox(
                  // Slightly reduce spacing before the very last column so
                  // the final header label (e.g. "T.T.T.C") appears less
                  // close to the right edge while staying aligned with cells.
                  width: i == columns.length - 2
                      ? math.max(4, columnSpacing - 8)
                      : columnSpacing,
                ),
            ],
          ],
        ),
      ),
    ];

    if (columnFilters != null && columnFilters!.isNotEmpty) {
      final filterRow = Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            if (leadingHeader != null) ...[
              const SizedBox(width: 54),
            ],
            for (int i = 0; i < columnFilters!.length; i++) ...[
              SizedBox(
                width: columns[i].width,
                child: columnFilters![i],
              ),
              if (i != columnFilters!.length - 1)
                SizedBox(width: columnSpacing),
            ],
          ],
        ),
      );
      children.add(filterRow);
    }

    children.add(
      const SizedBox(height: 6),
    );
    children.add(
      rows.isEmpty
          ? SizedBox(
              width: tableWidth,
              child: emptyPlaceholder ??
                  Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        color: Colors.grey[400],
                        size: 60,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Aucune donnée pour le moment.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
            )
          : Column(children: rows),
    );

    Widget content = ConstrainedBox(
      constraints: BoxConstraints(minWidth: tableWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );

    Widget scrollView = SingleChildScrollView(
      controller: horizontalScrollController,
      scrollDirection: Axis.horizontal,
      child: content,
    );

    if (showHorizontalScrollbar) {
      scrollView = Scrollbar(
        controller: horizontalScrollController,
        thumbVisibility: true,
        trackVisibility: true,
        child: scrollView,
      );
    }

    return scrollView;
  }
}

class DropdownOption<T> {
  const DropdownOption({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

class StyledDropdown<T> extends StatefulWidget {
  const StyledDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.decoration,
    this.onChanged,
  });

  final T value;
  final List<DropdownOption<T>> options;
  final InputDecoration decoration;
  final ValueChanged<T>? onChanged;

  @override
  State<StyledDropdown<T>> createState() => _StyledDropdownState<T>();
}

class _StyledDropdownState<T> extends State<StyledDropdown<T>> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  late T _currentValue;
  bool _isOpen = false;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
    _scrollController = ScrollController();
  }

  @override
  void didUpdateWidget(covariant StyledDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _currentValue = widget.value;
    }
  }

  void _toggleOverlay() {
    if (_isOpen) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _showOverlay() {
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject() as RenderBox;
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final Offset targetOffset =
        renderBox.localToGlobal(Offset.zero, ancestor: overlayBox);

    const double maxDropdownHeight = 220;
    final double availableBelow =
        overlayBox.size.height - (targetOffset.dy + size.height);
    final double availableAbove = targetOffset.dy;
    final bool openUpwards =
        availableBelow < maxDropdownHeight && availableAbove > availableBelow;
    final double desiredHeight =
        openUpwards ? availableAbove - 16 : availableBelow - 16;
    final double dropdownHeight =
        math.max(140, math.min(maxDropdownHeight, desiredHeight));

    final double overlayWidth = math.min(size.width * 1, 360);
    final double horizontalOffset = (size.width - overlayWidth) / 2;

    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _removeOverlay,
            ),
          ),
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: openUpwards
                ? Offset(horizontalOffset, -dropdownHeight - 8)
                : Offset(horizontalOffset, size.height + 8),
            child: Material(
              elevation: 12,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: dropdownHeight,
                  minWidth: overlayWidth,
                  maxWidth: overlayWidth,
                ),
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  radius: const Radius.circular(12),
                  child: ListView.separated(
                    controller: _scrollController,
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: widget.options.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    itemBuilder: (context, index) {
                      final option = widget.options[index];
                      final bool isSelected = option.value == _currentValue;
                      return InkWell(
                        onTap: () {
                          setState(() => _currentValue = option.value);
                          widget.onChanged?.call(option.value);
                          _removeOverlay();
                        },
                        child: Container(
                          color: isSelected
                              ? const Color(0xFFF1F5FE)
                              : Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Text(
                            option.label,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? const Color(0xFF1A48C5)
                                  : const Color(0xFF1F2937),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    overlay.insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _removeOverlay() {
    _overlayEntry?..remove();
    _overlayEntry = null;
    if (_isOpen) {
      setState(() => _isOpen = false);
    }
  }

  @override
  void dispose() {
    _removeOverlay();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedLabel = widget.options
        .firstWhere(
          (option) => option.value == _currentValue,
          orElse: () => widget.options.first,
        )
        .label;

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleOverlay,
        child: InputDecorator(
          isEmpty: false,
          decoration: widget.decoration.copyWith(
            suffixIcon: Icon(
              _isOpen
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              color: const Color(0xFF4B5563),
            ),
          ),
          child: Text(
            selectedLabel,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
      ),
    );
  }
}

