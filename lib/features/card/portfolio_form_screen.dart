import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_spacing.dart';
import '../../theme/circle_icon_button.dart';
import '../../app_messages.dart';
import '../auth/auth_provider.dart';
import 'card_model.dart';
import 'card_repository.dart';
import '../../theme/bottom_action_bar.dart';
import '../../theme/pill_button.dart';
import '../../theme/initials_avatar.dart';
import '../../theme/profile_card_surface.dart';
import 'card_format.dart';
import 'portfolio_validators.dart';
import 'portfolio_link.dart';

/// One screen for both CREATE and EDIT.
///
/// - `card == null`  -> create mode ("New portfolio")
/// - `card != null`  -> edit mode, fields start with the card's values
///
/// The card is passed through the route:
///   Navigator.pushNamed(context, AppRoutes.portfolioForm, arguments: card)
///
/// When saved, the screen closes and returns the saved card to the screen
/// that opened it (the scan screen will need the new id to write the sticker).
class PortfolioFormScreen extends StatefulWidget {
  const PortfolioFormScreen({super.key, this.card});

  final CardModel? card;

  @override
  State<PortfolioFormScreen> createState() => _PortfolioFormScreenState();
}

class _PortfolioFormScreenState extends State<PortfolioFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // One controller per field. They start with the card's values in edit
  // mode, or empty in create mode.
  late final _fullName = TextEditingController(text: widget.card?.fullName);
  late final _title = TextEditingController(text: widget.card?.title);
  late final _organization = TextEditingController(
    text: widget.card?.organization,
  );
  late final _email = TextEditingController(text: widget.card?.email);
  late final _phone = TextEditingController(text: widget.card?.phone);
  late final _website = TextEditingController(text: widget.card?.website);
  late final _bio = TextEditingController(text: widget.card?.bio);

  /// The extra links being edited. Each row has its own two controllers.
  late final List<_LinkRow> _links = [
    for (final link in widget.card?.links ?? const <PortfolioLink>[])
      _LinkRow(title: link.title, url: link.url),
  ];

  /// The values when the screen opened, used to detect unsaved changes.
  late final List<String> _startValues;

  bool _isSaving = false;

  bool get _isEditing => widget.card != null;

  List<TextEditingController> get _controllers => [
    _fullName,
    _title,
    _organization,
    _email,
    _phone,
    _website,
    _bio,
  ];

  /// Every field's text, including each link's title and address.
  List<String> _currentValues() => [
    for (final c in _controllers) c.text,
    for (final row in _links) ...[row.title.text, row.url.text],
  ];

  /// True when any field is different from when the screen opened
  /// (or a link was added or removed).
  bool get _hasChanges {
    final now = _currentValues();
    if (now.length != _startValues.length) return true;
    for (var i = 0; i < now.length; i++) {
      if (now[i] != _startValues[i]) return true;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _startValues = _currentValues();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final row in _links) {
      row.dispose();
    }
    super.dispose();
  }

  void _addLink() {
    setState(() => _links.add(_LinkRow()));
  }

  void _removeLink(_LinkRow row) {
    setState(() => _links.remove(row));
    // Free its controllers after the screen has redrawn without it.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  Future<void> _save() async {
    // 1. Check every field. Errors appear under the wrong fields.
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context)
          .showMessage('Please fix the highlighted fields.');
      return;
    }

    // 2. Build the card from the fields (trimmed, links get https://).
    final ownerId =
        widget.card?.ownerId ?? context.read<AuthProvider>().user?.id ?? '';
    final card = CardModel(
      id: widget.card?.id ?? '', // empty in create mode; the repository adds it
      ownerId: ownerId,
      fullName: _fullName.text.trim(),
      title: _title.text.trim(),
      organization: _organization.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      website: normalizeWebsite(_website.text),
      bio: _bio.text.trim(),
      links: [
        for (final row in _links)
          PortfolioLink(
            title: row.title.text.trim(),
            url: normalizeWebsite(row.url.text),
          ),
      ],
      createdAt: widget.card?.createdAt,
      updatedAt: widget.card?.updatedAt,
    );

    // 3. Save it, then close the screen and send the saved card back.
    setState(() => _isSaving = true);
    final repository = context.read<CardRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final CardModel saved;
      if (_isEditing) {
        await repository.updateCard(card);
        saved = card;
      } else {
        saved = await repository.createCard(card);
      }
      messenger.showMessage(
        _isEditing ? 'Changes saved.' : 'Portfolio created.',
      );
      navigator.pop(saved);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      messenger.showMessage(
        cardErrorMessage(error, 'Could not save. Please try again.'),
      );
    }
  }

  /// Asked when leaving with unsaved changes. Returns true to leave anyway.
  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your changes to this portfolio will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    // In edit mode, Save is only enabled after something was changed.
    final canSave = !_isSaving && (!_isEditing || _hasChanges);
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final hint = Theme.of(context).textTheme.bodySmall;

    final fields = ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      children: [
        const _SectionTitle(Icons.person_outline, 'About you'),
        _field(
          controller: _fullName,
          label: 'Full name *',
          icon: Icons.badge_outlined,
          validator: validateFullName,
          maxLength: maxNameLength,
          capitalization: TextCapitalization.words,
        ),
        _field(
          controller: _title,
          label: 'Title',
          hint: 'e.g. IT Student, Web Developer',
          icon: Icons.work_outline,
          validator: validateShortText,
          maxLength: maxShortTextLength,
          capitalization: TextCapitalization.words,
        ),
        _field(
          controller: _organization,
          label: 'Organization',
          hint: 'School or company',
          icon: Icons.apartment_outlined,
          validator: validateShortText,
          maxLength: maxShortTextLength,
          capitalization: TextCapitalization.words,
        ),
        const _SectionTitle(Icons.contact_mail_outlined, 'Contact'),
        _field(
          controller: _email,
          label: 'Email',
          icon: Icons.mail_outline,
          validator: validateOptionalEmail,
          keyboard: TextInputType.emailAddress,
        ),
        _field(
          controller: _phone,
          label: 'Phone',
          icon: Icons.phone_outlined,
          validator: validateOptionalPhone,
          keyboard: TextInputType.phone,
        ),
        _field(
          controller: _website,
          label: 'Website',
          hint: 'example.com',
          icon: Icons.language,
          validator: validateOptionalWebsite,
          keyboard: TextInputType.url,
        ),
        const _SectionTitle(Icons.link, 'Links'),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            'Optional. Add GitHub, LinkedIn, Behance, or any other '
            'link, and give it your own title.',
            style: hint,
          ),
        ),
        for (var i = 0; i < _links.length; i++) _linkEditor(i + 1, _links[i]),
        OutlinedButton.icon(
          onPressed: _isSaving || _links.length >= maxPortfolioLinks
              ? null
              : _addLink,
          icon: const Icon(Icons.add_link),
          label: Text(
            _links.length >= maxPortfolioLinks
                ? 'Maximum of $maxPortfolioLinks links'
                : 'Add link',
          ),
        ),
        const _SectionTitle(Icons.notes, 'Short bio'),
        _field(
          controller: _bio,
          label: 'Bio',
          hint: 'One or two sentences about you',
          icon: Icons.edit_note,
          validator: validateBio,
          maxLength: maxBioLength,
          maxLines: 4,
          capitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 4),
        Text('* Required. Everything else is optional.', style: hint),
      ],
    );

    // PopScope catches the back arrow / Android back button.
    // If there are unsaved changes, ask first instead of leaving.
    return PopScope(
      canPop: !_hasChanges || _isSaving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmDiscard()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: const CircleBackButton(),
          leadingWidth: 68,
          title: Text(_isEditing ? 'Edit portfolio' : 'New portfolio'),
        ),
        // The main button stays fixed at the bottom while the form scrolls.
        bottomNavigationBar: BottomActionBar(
          child: PillButton(
            label: _isEditing ? 'Save changes' : 'Create portfolio',
            isLoading: _isSaving,
            onPressed: canSave ? _save : null,
          ),
        ),
        body: Form(
          key: _formKey,
          // Rebuild on every keystroke so Save / back / preview update.
          onChanged: () => setState(() {}),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 1000 : 600),
              // Wide screens: the form, plus a live preview on the right.
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: fields),
                        SizedBox(
                          width: 340,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
                            child: _LivePreview(
                              name: _fullName.text.trim(),
                              title: _title.text.trim(),
                              organization: _organization.text.trim(),
                              contactCount: [
                                _email,
                                _phone,
                                _website,
                              ].where((c) => c.text.trim().isNotEmpty).length,
                              linkCount: _links.length,
                            ),
                          ),
                        ),
                      ],
                    )
                  : fields,
            ),
          ),
        ),
      ),
    );
  }

  /// One added link: "Link 1" header with a remove button, then the
  /// Title and Link fields.
  Widget _linkEditor(int number, _LinkRow row) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      // ObjectKey keeps each box tied to its own row when one is removed.
      key: ObjectKey(row),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Link $number',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              IconButton(
                tooltip: 'Remove link',
                icon: const Icon(Icons.close),
                onPressed: _isSaving ? null : () => _removeLink(row),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              children: [
                _field(
                  controller: row.title,
                  label: 'Link title',
                  hint: 'e.g. GitHub',
                  icon: Icons.label_outline,
                  validator: validateLinkTitle,
                  maxLength: maxLinkTitleLength,
                  capitalization: TextCapitalization.words,
                ),
                _field(
                  controller: row.url,
                  label: 'Link address',
                  hint: 'e.g. github.com/yourname',
                  icon: Icons.link,
                  validator: validateLinkUrl,
                  keyboard: TextInputType.url,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// One text field with the shared look. Keeps the build method short.
  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    String? hint,
    int? maxLength,
    int maxLines = 1,
    TextInputType? keyboard,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: !_isSaving,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          alignLabelWithHint: maxLines > 1,
        ),
        validator: validator,
        maxLength: maxLength,
        maxLines: maxLines,
        keyboardType: maxLines > 1 ? TextInputType.multiline : keyboard,
        textCapitalization: capitalization,
        textInputAction: maxLines > 1
            ? TextInputAction.newline
            : TextInputAction.next,
        autovalidateMode: AutovalidateMode.onUserInteraction,
      ),
    );
  }
}

/// The two text boxes of one link in the form.
class _LinkRow {
  _LinkRow({String title = '', String url = ''})
    : title = TextEditingController(text: title),
      url = TextEditingController(text: url);

  final TextEditingController title;
  final TextEditingController url;

  void dispose() {
    title.dispose();
    url.dispose();
  }
}

/// Section heading: a small tinted icon square and the section name.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: scheme.primary),
          ),
          const SizedBox(width: 10),
          Text(text, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}

/// Wide screens only: how the portfolio card will look, updated while the
/// user types.
class _LivePreview extends StatelessWidget {
  const _LivePreview({
    required this.name,
    required this.title,
    required this.organization,
    required this.contactCount,
    required this.linkCount,
  });

  final String name;
  final String title;
  final String organization;
  final int contactCount;
  final int linkCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtitle = titleLine(title, organization);
    final shownName = name.isEmpty ? 'Your name' : name;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Live preview', style: theme.textTheme.labelLarge),
        const SizedBox(height: 12),
        ProfileCardSurface(
          child: Column(
            children: [
              InitialsAvatar(name: shownName, size: 72),
              const SizedBox(height: 16),
              Text(
                shownName,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle.isEmpty ? 'Title · Organization' : subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Text(
                '$contactCount contact ${contactCount == 1 ? 'detail' : 'details'}'
                ' · $linkCount ${linkCount == 1 ? 'link' : 'links'}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'This is what people see after tapping your sticker.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
