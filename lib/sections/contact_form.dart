import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../widgets/app_card.dart';

enum _SendState { idle, sending, sent }

/// Contact form -> Firestore `messages` (STEP 7).
/// Validates on the client with the same limits as the Step 8 rule;
/// the rule is the real guard.
class ContactForm extends StatefulWidget {
  const ContactForm({super.key, required this.repository});

  final PortfolioRepository repository;

  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();
  var _state = _SendState.idle;
  var _failed = false;
  var _sentName = '';
  var _thanks = false;

  /// Off until the first Send; then errors update as the user types.
  var _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_state != _SendState.idle) return;
    setState(() {
      _failed = false;
      _autovalidate = AutovalidateMode.onUserInteraction;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _state = _SendState.sending);
    try {
      await widget.repository.sendMessage(
        ContactMessage(
          name: _name.text.trim(),
          email: _email.text.trim(),
          message: _message.text.trim(),
        ),
      );
      if (!mounted) return;
      setState(() => _state = _SendState.sent);
      _sentName = _name.text.trim().split(RegExp(r'\s+')).first;
      // Let the check mark show briefly, then the thank-you panel.
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      _formKey.currentState?.reset();
      _name.clear();
      _email.clear();
      _message.clear();
      setState(() {
        _thanks = true;
        _autovalidate = AutovalidateMode.disabled;
      });
    } catch (e) {
      debugPrint('[portfolio] sendMessage failed: $e');
      if (!mounted) return;
      setState(() {
        _state = _SendState.idle;
        _failed = true;
      });
    }
  }

  void _sendAnother() => setState(() {
    _state = _SendState.idle;
    _sentName = '';
    _thanks = false;
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(context.isMobile ? AppSpacing.md : AppSpacing.xl),
      child: AnimatedSize(
        duration: AppMotion.entrance,
        curve: AppMotion.entranceCurve,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: AppMotion.entrance,
          switchInCurve: AppMotion.entranceCurve,
          child: _thanks
              ? _Thanks(
                  key: const ValueKey('thanks'),
                  name: _sentName,
                  onAgain: _sendAnother,
                )
              : _buildForm(context),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final busy = _state != _SendState.idle;

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(text, style: t.labelMedium),
    );

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidate,
      child: AutofillGroup(
        child: Column(
          key: const ValueKey('form'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Send a message', style: t.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            label('Name'),
            TextFormField(
              controller: _name,
              enabled: !busy,
              decoration: const InputDecoration(hintText: 'Your name'),
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [
                LengthLimitingTextInputFormatter(ContactMessage.maxName),
              ],
              validator: ContactMessage.validateName,
            ),
            const SizedBox(height: AppSpacing.md),
            label('Email'),
            TextFormField(
              controller: _email,
              enabled: !busy,
              decoration: const InputDecoration(hintText: 'you@example.com'),
              autofillHints: const [AutofillHints.email],
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              inputFormatters: [
                LengthLimitingTextInputFormatter(ContactMessage.maxEmail),
              ],
              validator: ContactMessage.validateEmail,
            ),
            const SizedBox(height: AppSpacing.md),
            label('Message'),
            TextFormField(
              controller: _message,
              enabled: !busy,
              decoration: const InputDecoration(
                hintText: 'What would you like to talk about?',
              ),
              minLines: 5,
              maxLines: 10,
              maxLength: ContactMessage.maxMessage,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              validator: ContactMessage.validateMessage,
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: busy ? null : _submit,
                style: FilledButton.styleFrom(
                  disabledBackgroundColor: _state == _SendState.sent
                      ? p.success
                      : p.primary.withValues(alpha: 0.7),
                  disabledForegroundColor: p.onPrimary,
                  minimumSize: const Size(160, 52),
                ),
                child: AnimatedSwitcher(
                  duration: AppMotion.hover,
                  child: switch (_state) {
                    _SendState.idle => const Row(
                      key: ValueKey('idle'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Send message'),
                        SizedBox(width: AppSpacing.xs),
                        Icon(Icons.send_rounded, size: 18),
                      ],
                    ),
                    _SendState.sending => SizedBox(
                      key: const ValueKey('sending'),
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: p.onPrimary,
                        semanticsLabel: 'Sending',
                      ),
                    ),
                    _SendState.sent => const Icon(
                      Icons.check_rounded,
                      key: ValueKey('sent'),
                      semanticLabel: 'Sent',
                    ),
                  },
                ),
              ),
            ),
            if (_failed) ...[
              const SizedBox(height: AppSpacing.md),
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    Icon(Icons.error_outline, size: 18, color: p.error),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        "Couldn't send your message. Please try again, or "
                        'message me on Telegram.',
                        style: t.bodySmall?.copyWith(color: p.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Thanks extends StatelessWidget {
  const _Thanks({super.key, required this.name, required this.onAgain});

  final String name;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: context.reduceMotion ? 1 : 0.6, end: 1),
              duration: AppMotion.entrance,
              curve: Curves.easeOutBack,
              builder: (_, s, child) => Transform.scale(scale: s, child: child),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: p.success.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded, color: p.success, size: 36),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              name.isEmpty ? 'Thank you!' : 'Thank you, $name!',
              style: t.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              "Your message was sent. I'll get back to you soon.",
              style: t.bodyMedium?.copyWith(color: p.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: onAgain,
              child: const Text('Send another message'),
            ),
          ],
        ),
      ),
    );
  }
}
