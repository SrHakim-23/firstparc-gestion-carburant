import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'gradient_table_card.dart';

class SearchableDropdown<T> extends StatefulWidget {
  const SearchableDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.decoration,
    this.onChanged,
    this.searchHint = 'Rechercher...',
  });

  final T? value;
  final List<DropdownOption<T>> options;
  final InputDecoration decoration;
  final ValueChanged<T?>? onChanged;
  final String searchHint;

  @override
  State<SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
}

class _SearchableDropdownState<T> extends State<SearchableDropdown<T>> {
  final LayerLink _layerLink = LayerLink();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  OverlayEntry? _overlayEntry;
  T? _currentValue;
  bool _isOpen = false;
  late final ScrollController _scrollController;
  List<DropdownOption<T>> _filteredOptions = [];

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
    _scrollController = ScrollController();
    _filteredOptions = widget.options;
    _searchController.addListener(_filterOptions);
  }

  @override
  void didUpdateWidget(covariant SearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _currentValue = widget.value;
    }
    if (widget.options != oldWidget.options) {
      _filterOptions();
    }
  }

  void _filterOptions() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredOptions = widget.options;
      } else {
        _filteredOptions = widget.options
            .where((option) =>
                option.label.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  void _toggleOverlay() {
    if (_isOpen) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _showOverlay() {
    _searchController.clear();
    _filteredOptions = widget.options;
    
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject() as RenderBox;
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final Offset targetOffset =
        renderBox.localToGlobal(Offset.zero, ancestor: overlayBox);

    const double maxDropdownHeight = 320;
    final double availableBelow =
        overlayBox.size.height - (targetOffset.dy + size.height) - 16;
    // Always open downwards; clamp height to what is safely available below.
    final double safeBelow = math.max(160, availableBelow);
    final double dropdownHeight =
        math.min(maxDropdownHeight, safeBelow);

    final double overlayWidth = size.width;
    final Offset overlayOffset = Offset(0, size.height + 8);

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
            offset: overlayOffset,
            child: ClipRect(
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Search field
                      Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: widget.searchHint,
                          prefixIcon: const Icon(Icons.search, size: 20),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFF0D47A1),
                              width: 1.5,
                            ),
                          ),
                        ),
                        style: const TextStyle(fontSize: 13),
                      ),
                      ),
                      const Divider(height: 1),
                      // Options list
                      Flexible(
                      child: _filteredOptions.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Text(
                                'Aucun résultat trouvé',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : Scrollbar(
                              controller: _scrollController,
                              thumbVisibility: true,
                              radius: const Radius.circular(12),
                              child: ListView.separated(
                                controller: _scrollController,
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: _filteredOptions.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1, color: Color(0xFFE5E7EB)),
                                itemBuilder: (context, index) {
                                  final option = _filteredOptions[index];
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
                    ],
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
    
    // Focus search field after overlay is shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  void _removeOverlay() {
    if (!mounted) return;
    
    _searchController.clear();
    _searchFocusNode.unfocus();
    _overlayEntry?..remove();
    _overlayEntry = null;
    if (_isOpen && mounted) {
      setState(() => _isOpen = false);
    }
  }

  @override
  void dispose() {
    // Remove listener first to prevent notifications during dispose
    _searchController.removeListener(_filterOptions);
    
    // Remove overlay without clearing controller (it will be disposed anyway)
    _searchFocusNode.unfocus();
    _overlayEntry?..remove();
    _overlayEntry = null;
    
    // Dispose resources
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String selectedLabel = '';
    try {
      final selectedOption = widget.options.firstWhere(
        (option) => option.value == _currentValue,
        orElse: () => widget.options.isNotEmpty ? widget.options.first : DropdownOption(value: null as T, label: ''),
      );
      selectedLabel = selectedOption.label;
    } catch (e) {
      selectedLabel = widget.decoration.labelText ?? '';
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleOverlay,
        child: InputDecorator(
          isEmpty: _currentValue == null,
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: _currentValue == null 
                  ? Colors.grey[600]
                  : const Color(0xFF1F2937),
            ),
          ),
        ),
      ),
    );
  }
}
