import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/onboarding/onboarding_service.dart';
import '../../../data/local/app_database.dart';
import '../../../data/repositories/account_repository_impl.dart';
import '../../../data/repositories/category_repository_impl.dart';
import '../../../data/repositories/transaction_repository_impl.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/usecases/create_account.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../accounts/account_type_label.dart';
import '../bloc/onboarding_bloc.dart';

/// Első-indítási folyamat: rövid bevezető a borítékos költségvetésbe, majd
/// egy varázsló, ami létrehozza az első fiókot és a kezdő kategóriákat.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = context.read<AppDatabase>();
    return BlocProvider(
      create: (_) => OnboardingBloc(
        createAccount: CreateAccount(
          accountRepository: AccountRepositoryImpl(database.accountsDao),
          transactionRepository: TransactionRepositoryImpl(
            database.transactionsDao,
          ),
        ),
        categoryRepository: CategoryRepositoryImpl(database.categoriesDao),
        onboardingService: context.read<OnboardingService>(),
      ),
      child: const _OnboardingView(),
    );
  }
}

/// The Hungarian-household starter category templates offered in the wizard.
List<String> starterCategoryNames(AppLocalizations l10n) => [
  l10n.templateHousing,
  l10n.templateGroceries,
  l10n.templateTransport,
  l10n.templateHealth,
  l10n.templateEntertainment,
  l10n.templateSavings,
];

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final _pageController = PageController();
  final _accountFormKey = GlobalKey<FormState>();
  final _accountNameController = TextEditingController();
  final _balanceController = TextEditingController(text: '0');
  AccountType _accountType = AccountType.checking;
  final Set<String> _selectedCategories = {};
  bool _categoriesInitialized = false;

  static const _pageCount = 5;
  int _page = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_categoriesInitialized) {
      _categoriesInitialized = true;
      // Everything pre-selected — deselecting is the exception.
      _selectedCategories.addAll(starterCategoryNames(context.l10n));
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _accountNameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _next() {
    // The account form must validate before the wizard can move past it.
    if (_page == 3 && !_accountFormKey.currentState!.validate()) return;
    _goToPage(_page + 1);
  }

  void _finish() {
    final uuid = const Uuid();
    context.read<OnboardingBloc>().add(
      OnboardingSubmitted(
        accountName: _accountNameController.text.trim(),
        accountType: _accountType,
        openingBalance: int.tryParse(_balanceController.text.trim()) ?? 0,
        categories: [
          for (final name in _selectedCategories)
            Category(id: uuid.v4(), name: name),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<OnboardingBloc, OnboardingState>(
      listener: (context, state) {
        if (state is OnboardingFinished) {
          context.go('/');
        } else if (state is OnboardingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.errorWithMessage(state.message))),
          );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pageController,
                  // The wizard steps build on each other — swiping is
                  // disabled so validation cannot be bypassed.
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    _IntroPage(
                      icon: Icons.mail_outline,
                      title: l10n.onboardingWelcomeTitle,
                      body: l10n.onboardingWelcomeBody,
                    ),
                    _IntroPage(
                      icon: Icons.savings_outlined,
                      title: l10n.onboardingBudgetTitle,
                      body: l10n.onboardingBudgetBody,
                    ),
                    _IntroPage(
                      icon: Icons.receipt_long_outlined,
                      title: l10n.onboardingTrackTitle,
                      body: l10n.onboardingTrackBody,
                    ),
                    _AccountStep(
                      formKey: _accountFormKey,
                      nameController: _accountNameController,
                      balanceController: _balanceController,
                      type: _accountType,
                      onTypeChanged: (type) =>
                          setState(() => _accountType = type),
                    ),
                    _CategoriesStep(
                      selected: _selectedCategories,
                      onToggled: (name, selected) => setState(() {
                        selected
                            ? _selectedCategories.add(name)
                            : _selectedCategories.remove(name);
                      }),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _PageDots(page: _page, count: _pageCount),
                    const Spacer(),
                    BlocBuilder<OnboardingBloc, OnboardingState>(
                      builder: (context, state) {
                        if (state is OnboardingSaving) {
                          return const CircularProgressIndicator();
                        }
                        return ElevatedButton(
                          key: const Key('onboarding-next'),
                          onPressed:
                              _page == _pageCount - 1 ? _finish : _next,
                          child: Text(
                            _page == _pageCount - 1
                                ? l10n.getStarted
                                : l10n.next,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  final int page;
  final int count;

  const _PageDots({required this.page, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == page
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
      ],
    );
  }
}

class _IntroPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _IntroPage({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Text(
            body,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _AccountStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController balanceController;
  final AccountType type;
  final ValueChanged<AccountType> onTypeChanged;

  const _AccountStep({
    required this.formKey,
    required this.nameController,
    required this.balanceController,
    required this.type,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.onboardingAccountStepTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(l10n.onboardingAccountStepBody),
            const SizedBox(height: 24),
            TextFormField(
              key: const Key('onboarding-account-name'),
              controller: nameController,
              decoration: InputDecoration(labelText: l10n.nameLabel),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? l10n.nameRequired
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<AccountType>(
              initialValue: type,
              decoration: InputDecoration(labelText: l10n.accountTypeLabel),
              items: AccountType.values
                  .map(
                    (accountType) => DropdownMenuItem(
                      value: accountType,
                      child: Text(accountType.label(l10n)),
                    ),
                  )
                  .toList(),
              onChanged: (value) => onTypeChanged(value!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('onboarding-opening-balance'),
              controller: balanceController,
              decoration: InputDecoration(labelText: l10n.openingBalanceLabel),
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                return int.tryParse(value.trim()) == null
                    ? l10n.invalidAmount
                    : null;
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriesStep extends StatelessWidget {
  final Set<String> selected;
  final void Function(String name, bool selected) onToggled;

  const _CategoriesStep({required this.selected, required this.onToggled});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        Text(
          l10n.onboardingCategoriesStepTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(l10n.onboardingCategoriesStepBody),
        const SizedBox(height: 16),
        for (final name in starterCategoryNames(l10n))
          CheckboxListTile(
            title: Text(name),
            value: selected.contains(name),
            onChanged: (value) => onToggled(name, value ?? false),
          ),
      ],
    );
  }
}
