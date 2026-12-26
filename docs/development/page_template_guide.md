# Page Template Guide

## Why This Template Exists

The KrishiKarobar Flutter application needed a standardized, reusable page architecture to ensure consistency across all feature pages. Previously, developers independently implemented the Scaffold, AppBar, background, padding, loading states, and other common UI elements, leading to:

- Inconsistent visual design across screens
- Duplicate code and maintenance overhead
- Difficulties in applying global design changes
- Incompatible state management patterns

This template solves those problems by providing a single source of truth for page structure, while remaining flexible enough for any feature's unique requirements.

## Folder Structure

```
lib/common/widgets/page/
├── u_page.dart           # Main reusable page widget
├── u_page_app_bar.dart   # Configurable app bar with title/subtitle
├── u_page_state.dart     # Page state management (loading/empty/error)
└── page_template_example.dart  # Usage examples
```

## Available Properties

### UPage Widget

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `appBar` | `PreferredSizeWidget?` | `null` | Optional custom app bar. If null, UAppBar is used with configured title/subtitle |
| `appBarHeight` | `double?` | `56.0` | Custom app bar height |
| `showAppBar` | `bool` | `true` | Whether to show the app bar |
| `title` | `String?` | - | Title text for the app bar |
| `subtitle` | `String?` | - | Subtitle text shown below title |
| `leading` | `Widget?` | - | Leading widget (back button, icon, etc.) |
| `leadingWidth` | `double?` | - | Width for leading widget |
| `actions` | `List<Widget>?` | - | Action widgets in app bar |
| `backgroundColor` | `Color?` | - | Background color for the page |
| `extendBody` | `bool` | `false` | Whether to extend body behind app bar |
| `safeArea` | `bool` | `true` | Whether to wrap body in SafeArea |
| `keyboardPadding` | `bool` | `true` | Whether to add keyboard padding |
| `scrollable` | `bool` | `true` | Whether content should be scrollable |
| `floatingActionButton` | `Widget?` | - | Floating action button |
| `bottomAction` | `Widget?` | - | Bottom persistent action area |
| `bottomContentPadding` | `EdgeInsets?` | - | Padding for bottom content area |
| `pageState` | `PageState` | `normal` | Page state controlling what content is shown |
| `onRefresh` | `VoidCallback?` | - | Refresh callback for refresh indicator |
| `refreshTitle` | `String?` | - | Title for refresh indicator |
| `customBody` | `Widget?` | - | Custom body content (overrides state-based content) |
| `responsive` | `bool?` | - | Whether to use responsive layout adaptations |

### PageState Enum

| State | Description |
|-------|-------------|
| `normal` | Normal content state (SizedBox.shrink()) |
| `loading` | Shows ULoading widget |
| `empty` | Shows UEmptyState with message |
| `error` | Shows error state with retry option |
| `accessDenied` | Shows AccessDeniedScreen |

### UPageBuilder (Shortcut shortcut)

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `child` | `Widget` | required | The main content child |
| `appBarTitle` | `String?` | - | Title for the app bar |
| `appBarSubtitle` | `String?` | - | Subtitle for the app bar |
| `showAppBar` | `bool` | `true` | Whether to show the app bar |
| `pageState` | `PageState` | `normal` | Page state |
| `onRefresh` | `VoidCallback?` | - | Refresh callback |
| `refreshTitle` | `String?` | - | Refresh title |
| `floatingActionButton` | `Widget?` | - | FAB |
| `bottomAction` | `Widget?` | - | Bottom action |

## How to Create a New Page

### Basic Pattern

```dart
import 'package:krishikarobar/common/common.dart';

// Simple page with app bar and content
class MyPage extends StatelessWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context) => UPage(
    title: 'My Page',
    child: const MyContent(),
  );
}
```

### With Custom App Bar

```dart
UPage(
  appBar: UAppBar(
    title: 'My Page',
    subtitle: 'Subtitle here',
    leading: IconButton(
      icon: const Icon(Iconsax.arrow_left),
      onPressed: () => Get.back(),
    ),
  ),
  pageState: PageState.normal,
  child: const MyContent(),
)
```

### Using Page States

```dart
UPage(
  pageState: _pageState, // changes dynamically based on data state
  child: const MyContent(), // only used if pageState is normal
)
```

Where `_pageState` can be: `PageState.loading`, `PageState.empty`, `PageState.error`, or `PageState.accessDenied`.

### With Refresh Indicator

```dart
UPage(
  onRefresh: _refreshData,
  refreshTitle: 'Pull to refresh',
  child: const MyList(),
)
```

### With FAB and Bottom Action

```dart
UPage(
  floatingActionButton: const AddButton(),
  bottomAction: const SaveButton(),
  bottomContentPadding: const EdgeInsets.all(USizes.md),
  child: const MyForm(),
)
```

## Implementing List Pages

```dart
UPage(
  title: 'My List',
  floatingActionButton: const AddFAB(),
  onRefresh: _refreshList,
  child: RefreshIndicator(
    onRefresh: _refreshList,
    child: ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) => ListTile(
        title: Text(items[index].title),
        subtitle: Text(items[index].subtitle),
      ),
    ),
  ),
)
```

## Implementing Form Pages

```dart
UPage(
  title: 'My Form',
  floatingActionButton: const SaveButton(),
  bottomAction: const SaveButton(),
  child: SingleChildScrollView(
    child: Form(
      key: _formKey,
      child: Column(
        children: [
          // form fields
        ],
      ),
    ),
  ),
)
```

## Handling Loading, Empty, and Error States

```dart
// Inside your view model or controller
final _pageState = PageState.normal; // switch as needed

UPage(
  pageState: _pageState,
  child: const MyContent(),
)

// Or with GetX reactive state
GetX(
  init: () => _initData(),
  builder: (_) => UPage(
    pageState: _data.value != null 
      ? _data.value!.isEmpty 
        ? PageState.empty 
        : PageState.normal 
      : PageState.loading,
    child: const MyContent(),
  ),
)
```

## Good Practices

✅ **DO** use the UPageBuilder shortcut for simple pages  
✅ **DO** use PageState for consistent loading/empty/error handling  
✅ **DO** provide `onRefresh` for list pages  
✅ **DO** use `floatingActionButton` for primary actions  
✅ **DO** use `bottomAction` for persistent bottom buttons  
✅ **DO** use `UAppBar` directly when you need full control  
✅ **DO** follow Material 3 conventions  
✅ **DO** respect the existing color scheme and typography  

❌ **DON'T** manually implement Scaffold, AppBar, or padding  
❌ **DON'T** bypass the page state system for simple states  
❌ **DON'T** nest SingleChildScrollView inside SingleChildScrollView  
❌ **DON'T** hardcode colors or dimensions - use theme tokens  
❌ **DON'T** ignore SafeArea on content that needs it  

## Things to Avoid

- Overusing `customBody` when state-based content would suffice
- Nesting scrollable widgets (use either UPage's scrollable or your own, not both)
- Using `bottomAction` and `floatingActionButton` simultaneously without consideration
- Ignoring the `keyboardPadding` feature for forms
- Creating duplicate app bar implementations - always use UAppBar

## Copy-Ready Examples

### A. Simple Page

```dart
UPage(
  title: 'Dashboard',
  child: const DashboardContent(),
)
```

### B. List Page

```dart
UPage(
  title: 'My Lists',
  floatingActionButton: const AddButton(),
  onRefresh: _refreshLists,
  child: const MyListContent(),
)
```

### C. Form Page

```dart
UPage(
  title: 'Add Item',
  floatingActionButton: const SaveButton(),
  child: const MyFormContent(),
)
```

### D. Loading / Empty / Error Page

```dart
UPage(
  pageState: _pageState, // switches based on data state
  child: const MyContent(),
)
```

Where `_pageState` is determined by your data state (loading, empty, error, or normal).

---

*This guide was generated as part of the Standard Reusable Page Template System implementation for KrishiKarobar.*