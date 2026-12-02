import 'package:flutter/widgets.dart';

import 'app_drawer_item.dart';

/// Controller for programmatically managing an [AppDrawer].
///
/// Supports opening, closing, and toggling the drawer, as well as managing
/// navigation items, selected item state, active page, and optional page
/// history.
class AppDrawerController extends ChangeNotifier {
  AppDrawerController({
    List<AppDrawerItem> items = const <AppDrawerItem>[],
    Widget? initialPage,
    String? initialSelectedId,
    this.maintainPageHistory = false,
  }) : _items = List<AppDrawerItem>.of(items),
       _page = initialPage,
       _selectedId = initialSelectedId;

  List<AppDrawerItem> _items;
  Widget? _page;
  String? _selectedId;
  final List<Widget> _pageHistory = <Widget>[];

  VoidCallback? _open;
  VoidCallback? _close;
  VoidCallback? _toggle;
  ValueGetter<bool>? _isOpen;

  /// Whether [page] transitions are recorded in an internal history stack
  /// for [goBack].
  final bool maintainPageHistory;

  /// Whether the attached drawer is currently open.
  bool get isOpen => _isOpen?.call() ?? false;

  /// Attaches drawer state callbacks to this controller.
  ///
  /// Used internally by [AppDrawer].
  void attach({
    required VoidCallback open,
    required VoidCallback close,
    required VoidCallback toggle,
    required ValueGetter<bool> isOpen,
  }) {
    _open = open;
    _close = close;
    _toggle = toggle;
    _isOpen = isOpen;
  }

  /// Detaches drawer state callbacks from this controller.
  ///
  /// Used internally by [AppDrawer].
  void detach() {
    _open = null;
    _close = null;
    _toggle = null;
    _isOpen = null;
  }

  /// Opens the attached drawer.
  void open() => _open?.call();

  /// Closes the attached drawer.
  void close() => _close?.call();

  /// Toggles the attached drawer between open and closed states.
  void toggle() => _toggle?.call();

  /// The current list of drawer navigation items.
  List<AppDrawerItem> get items => List<AppDrawerItem>.unmodifiable(_items);

  set items(List<AppDrawerItem> value) {
    _items = List<AppDrawerItem>.of(value);
    notifyListeners();
  }

  /// The currently active page widget, if managed by this controller.
  Widget? get page => _page;

  set page(Widget? value) {
    if (identical(_page, value)) {
      return;
    }
    if (maintainPageHistory && _page != null && value != null) {
      _pageHistory.add(_page!);
    }
    _page = value;
    notifyListeners();
  }

  /// The identifier of the currently selected navigation item, if any.
  String? get selectedId => _selectedId;

  set selectedId(String? value) {
    if (_selectedId == value) {
      return;
    }
    _selectedId = value;
    notifyListeners();
  }

  /// Whether there is a previous page in the history stack.
  bool get canGoBack => _pageHistory.isNotEmpty;

  /// Appends [item] to the drawer items and notifies listeners.
  void addItem(AppDrawerItem item) {
    _items.add(item);
    notifyListeners();
  }

  /// Removes [item] from the drawer items if present.
  bool removeItem(AppDrawerItem item) {
    final removed = _items.remove(item);
    if (removed) {
      notifyListeners();
    }
    return removed;
  }

  /// Removes all drawer items and notifies listeners.
  void clearItems() {
    if (_items.isEmpty) {
      return;
    }
    _items.clear();
    notifyListeners();
  }

  /// Notifies listeners to rebuild with the current items.
  void refreshItems() {
    notifyListeners();
  }

  /// Selects the first item (including nested children) whose
  /// [AppDrawerItem.effectiveId] or [AppDrawerItem.alias] matches [idOrAlias].
  ///
  /// Updates [selectedId] and, if the matching item has a non-null
  /// [AppDrawerItem.page], updates [page]. Returns `true` if a match was found.
  bool selectItem(String idOrAlias) {
    final match = _findItem(_items, idOrAlias);
    if (match == null) {
      return false;
    }
    _selectedId = match.effectiveId ?? idOrAlias;
    if (match.page != null) {
      if (maintainPageHistory &&
          _page != null &&
          !identical(_page, match.page)) {
        _pageHistory.add(_page!);
      }
      _page = match.page;
    }
    notifyListeners();
    return true;
  }

  AppDrawerItem? _findItem(List<AppDrawerItem> list, String idOrAlias) {
    for (final item in list) {
      if (item.effectiveId == idOrAlias || item.alias == idOrAlias) {
        return item;
      }
      if (item.children.isNotEmpty) {
        final childMatch = _findItem(item.children, idOrAlias);
        if (childMatch != null) {
          return childMatch;
        }
      }
    }
    return null;
  }

  /// Replaces [page] without recording the previous page in history.
  void replacePage(Widget? value) {
    if (identical(_page, value)) {
      return;
    }
    _page = value;
    notifyListeners();
  }

  /// Restores the previous page from history when [maintainPageHistory] is
  /// enabled. Returns `true` if a page was restored.
  bool goBack() {
    if (_pageHistory.isEmpty) {
      return false;
    }
    _page = _pageHistory.removeLast();
    notifyListeners();
    return true;
  }

  /// Clears the recorded page history.
  void clearHistory() {
    if (_pageHistory.isEmpty) {
      return;
    }
    _pageHistory.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    detach();
    _pageHistory.clear();
    super.dispose();
  }
}
