import 'package:material_ui/material_ui.dart';
import 'package:form_fields/form_fields.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:form_fields_example/localization/localizations.dart'
    hide Localizations, LocalizationsDelegate;
import 'package:form_fields_example/state/app_state_notifier.dart';
import 'package:form_fields_example/config/app_routes.dart';

// SafeScaffold with Drawer wrapper
class ScaffoldWithDrawer extends StatefulWidget {
  final Widget child;

  const ScaffoldWithDrawer({super.key, required this.child});

  @override
  State<ScaffoldWithDrawer> createState() => ScaffoldWithDrawerView();
}

abstract class ScaffoldWithDrawerPresenterState
    extends State<ScaffoldWithDrawer> {
  late final ScaffoldWithDrawerViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = ScaffoldWithDrawerViewModel();
  }
}

class ScaffoldWithDrawerView extends ScaffoldWithDrawerPresenterState {
  void _showLanguageDialog(BuildContext context) {
    final currentLocale = Localizations.localeOf(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.language, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Text(context.tr('selectLanguage')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageOption(
              flag: '🇺🇸',
              language: context.tr('english'),
              subtitle: context.tr('unitedStates'),
              locale: const Locale('en', 'US'),
              isSelected: currentLocale.languageCode == 'en',
            ),
            const Divider(),
            _LanguageOption(
              flag: '🇮🇩',
              language: context.tr('indonesian'),
              subtitle: context.tr('indonesia'),
              locale: const Locale('id', 'ID'),
              isSelected: currentLocale.languageCode == 'id',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('close')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = Localizations.localeOf(context);

    return SafeScaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.goNamed(AppRoute.menu.name);
            }
          },
          tooltip: context.tr('back'),
        ),
        title: Text(context.tr('indonesian')),
        backgroundColor: const Color(0xFF1F2937),
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          // Language indicator button
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => _showLanguageDialog(context),
              icon: Text(
                currentLocale.languageCode == 'id' ? '🇮🇩' : '🇺🇸',
                style: const TextStyle(fontSize: 20),
              ),
              label: Text(
                currentLocale.languageCode == 'id' ? 'ID' : 'EN',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .onPrimary
                    .withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: widget.child,
    );
  }
}

class _LanguageOption extends StatefulWidget {
  final String flag;
  final String language;
  final String subtitle;
  final Locale locale;
  final bool isSelected;

  const _LanguageOption({
    required this.flag,
    required this.language,
    required this.subtitle,
    required this.locale,
    required this.isSelected,
  });

  @override
  State<_LanguageOption> createState() => _LanguageOptionView();
}

abstract class _LanguageOptionPresenterState extends State<_LanguageOption> {
  late final _LanguageOptionViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = _LanguageOptionViewModel();
  }
}

class _LanguageOptionView extends _LanguageOptionPresenterState {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(
        widget.flag,
        style: const TextStyle(fontSize: 32),
      ),
      title: Text(
        widget.language,
        style: TextStyle(
          fontWeight: widget.isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(widget.subtitle),
      trailing: widget.isSelected
          ? const Icon(Icons.check_circle, color: Colors.blue)
          : null,
      selected: widget.isSelected,
      onTap: () {
        context.read<AppStateNotifier>().setLocale(widget.locale);
        Navigator.pop(context);
      },
    );
  }
}

// Custom Drawer Widget
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => AppDrawerView();
}

abstract class AppDrawerPresenterState extends State<AppDrawer> {
  late final AppDrawerViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = AppDrawerViewModel();
  }
}

class AppDrawerView extends AppDrawerPresenterState {
  @override
  Widget build(BuildContext context) {
    final currentLocation = GoRouterState.of(context).uri.toString();

    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1F2937),
              Colors.grey.shade900,
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.blue.shade700,
                    Colors.blue.shade500,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.widgets,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('formFields'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr('completeExamples'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _buildDrawerItem(
              context: context,
              icon: Icons.text_fields,
              title: context.tr('formFields'),
              subtitle: context.tr('formFieldsDesc'),
              routeName: AppRoute.formFields.name,
              isSelected: currentLocation == AppRoute.formFields.path,
              color: Colors.blue,
            ),
            const Divider(color: Colors.white24, height: 1),
            _buildDrawerItem(
              context: context,
              icon: Icons.arrow_drop_down_circle,
              title: context.tr('dropdown'),
              subtitle: context.tr('singleSelectDropdown'),
              routeName: AppRoute.dropdown.name,
              isSelected: currentLocation == AppRoute.dropdown.path,
              color: Colors.green,
            ),
            const Divider(color: Colors.white24, height: 1),
            _buildDrawerItem(
              context: context,
              icon: Icons.library_add_check,
              title: context.tr('dropdownMulti'),
              subtitle: context.tr('multiSelectDropdown'),
              routeName: AppRoute.dropdownMulti.name,
              isSelected: currentLocation == AppRoute.dropdownMulti.path,
              color: Colors.purple,
            ),
            const Divider(color: Colors.white24, height: 1),
            _buildDrawerItem(
              context: context,
              icon: Icons.radio_button_checked,
              title: context.tr('radioButton'),
              subtitle: context.tr('allRadioButtonExamples'),
              routeName: AppRoute.radioButton.name,
              isSelected: currentLocation == AppRoute.radioButton.path,
              color: Colors.orange,
            ),
            const Divider(color: Colors.white24, height: 1),
            _buildDrawerItem(
              context: context,
              icon: Icons.check_box,
              title: context.tr('checkbox'),
              subtitle: context.tr('allCheckboxExamples'),
              routeName: AppRoute.checkbox.name,
              isSelected: currentLocation == AppRoute.checkbox.path,
              color: Colors.pink,
            ),
            const Divider(color: Colors.white24, height: 1),
            _buildDrawerItem(
              context: context,
              icon: Icons.space_bar,
              title: context.tr('errorSpaceExamples'),
              subtitle: context.tr('errorSpaceExamplesHint'),
              routeName: AppRoute.errorSpaceExamples.name,
              isSelected: currentLocation == AppRoute.errorSpaceExamples.path,
              color: Colors.teal,
            ),
            const Divider(color: Colors.white24, height: 1),
            _buildDrawerItem(
              context: context,
              icon: Icons.class_,
              title: context.tr('customClass'),
              subtitle: context.tr('genericTypesWithModels'),
              routeName: AppRoute.customClass.name,
              isSelected: currentLocation == AppRoute.customClass.path,
              color: Colors.teal,
            ),
            const Divider(color: Colors.white24, height: 1),
            _buildDrawerItem(
              context: context,
              icon: Icons.rule,
              title: context.tr('nullNonNullValidation'),
              subtitle: context.tr('nullableVsNonNullable'),
              routeName: AppRoute.validation.name,
              isSelected: currentLocation == AppRoute.validation.path,
              color: Colors.indigo,
            ),
            const SizedBox(height: 16),
            _buildLanguageSection(context),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline,
                            color: Colors.white70, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          context.tr('about'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('aboutDescription'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSection(BuildContext context) {
    final currentLocale = Localizations.localeOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade700, Colors.indigo.shade500],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.indigo.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.language,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('language'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentLocale.languageCode == 'id'
                              ? '🇮🇩 ${context.tr("indonesian")}'
                              : '🇺🇸 ${context.tr("english")}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        context
                            .read<AppStateNotifier>()
                            .setLocale(const Locale('en', 'US'));
                      },
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: currentLocale.languageCode == 'en'
                              ? Colors.white.withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🇺🇸', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Text(
                              context.tr('english'),
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: currentLocale.languageCode == 'en'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            if (currentLocale.languageCode == 'en')
                              const SizedBox(width: 4),
                            if (currentLocale.languageCode == 'en')
                              const Icon(Icons.check,
                                  color: Colors.white, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 44,
                    color: Colors.white24,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        context
                            .read<AppStateNotifier>()
                            .setLocale(const Locale('id', 'ID'));
                      },
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(12),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: currentLocale.languageCode == 'id'
                              ? Colors.white.withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: const BorderRadius.only(
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🇮🇩', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Text(
                              context.tr('indonesian'),
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: currentLocale.languageCode == 'id'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            if (currentLocale.languageCode == 'id')
                              const SizedBox(width: 4),
                            if (currentLocale.languageCode == 'id')
                              const Icon(Icons.check,
                                  color: Colors.white, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String routeName,
    required bool isSelected,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? color : Colors.transparent,
          width: 2,
        ),
      ),
      // The background is set on the ListTile (tileColor), not on this
      // Container. A colored box around a ListTile hides its ink and triggers
      // a Flutter warning.
      child: ListTile(
        tileColor: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 12,
          ),
        ),
        trailing: isSelected
            ? Icon(Icons.check_circle, color: color, size: 24)
            : const Icon(Icons.arrow_forward_ios,
                color: Colors.white38, size: 16),
        onTap: () {
          context.pushNamed(routeName);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class ScaffoldWithDrawerViewModel {}

class _LanguageOptionViewModel {}

class AppDrawerViewModel {}
