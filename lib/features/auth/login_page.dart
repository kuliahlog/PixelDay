import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/auth/welcome_header.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.controller, this.onAuthenticated});

  final SessionController controller;
  final VoidCallback? onAuthenticated;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  var _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _registering = false;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _switchMode() {
    if (widget.controller.isBusy) return;
    FocusScope.of(context).unfocus();
    widget.controller.clearFeedback();
    _passwordController.clear();
    _confirmationController.clear();
    setState(() {
      _formKey = GlobalKey<FormState>();
      _registering = !_registering;
      _obscurePassword = _obscureConfirmation = true;
    });
  }

  Future<void> _handleSubmit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final submit = _registering
        ? widget.controller.register
        : widget.controller.signIn;
    final success = await submit(
      _emailController.text,
      _passwordController.text,
    );
    if (!mounted) {
      return;
    }
    if (success) {
      _passwordController.clear();
      _confirmationController.clear();
      widget.onAuthenticated?.call();
    }
  }

  Widget _passwordField({bool confirmation = false}) {
    final isBusy = widget.controller.isBusy;
    final hidden = confirmation ? _obscureConfirmation : _obscurePassword;
    final last = !_registering || confirmation;
    final label = confirmation ? 'konfirmasi sandi' : 'sandi';
    return TextFormField(
      key: Key(
        confirmation
            ? 'register_confirmation_field'
            : '${_mode}_password_field',
      ),
      controller: confirmation ? _confirmationController : _passwordController,
      enabled: !isBusy,
      obscureText: hidden,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onFieldSubmitted: last ? (_) => _handleSubmit() : null,
      decoration: InputDecoration(
        prefixIcon: Icon(
          confirmation
              ? Icons.verified_user_outlined
              : Icons.lock_outline_rounded,
          size: 21,
        ),
        hintText: confirmation ? 'Ulangi sandi' : 'Masukkan sandi',
        helperText: _registering && !confirmation ? 'Minimal 8 karakter' : null,
        errorMaxLines: 3,
        suffixIcon: IconButton(
          tooltip: '${hidden ? 'Tampilkan' : 'Sembunyikan'} $label',
          onPressed: isBusy
              ? null
              : () {
                  setState(() {
                    if (confirmation) {
                      _obscureConfirmation = !hidden;
                    } else {
                      _obscurePassword = !hidden;
                    }
                  });
                },
          icon: Icon(
            hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: (value) {
        if (confirmation) {
          if (value == null || value.isEmpty) return 'Ulangi sandi.';
          return value == _passwordController.text
              ? null
              : 'Konfirmasi sandi tidak cocok.';
        }
        return _registering
            ? SessionController.validateNewPassword(value)
            : SessionController.validatePassword(value);
      },
    );
  }

  String get _mode => _registering ? 'register' : 'login';

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: !_registering,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _registering) _switchMode();
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: PixelDayColors.primarySoft,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: _buildPage(context),
    ),
  );

  Widget _buildPage(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return Scaffold(
      backgroundColor: PixelDayColors.primarySoft,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WelcomeHeader(registering: _registering),
            SafeArea(
              top: false,
              minimum: EdgeInsets.fromLTRB(
                narrow ? 14 : 22,
                0,
                narrow ? 14 : 22,
                16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: ListenableBuilder(
                    listenable: widget.controller,
                    builder: (context, _) => _buildForm(context, narrow),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool narrow) {
    final textTheme = Theme.of(context).textTheme;
    final isBusy = widget.controller.isBusy;
    final feedback = widget.controller.feedbackMessage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelCard(
          borderRadius: 16,
          shadowOffset: const Offset(3, 5),
          padding: EdgeInsets.all(narrow ? 16 : 22),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 6,
                  spacing: 6,
                  children: [
                    Text(
                      _registering ? 'Buat akun' : 'Hai lagi!',
                      style: textTheme.headlineMedium,
                    ),
                    _MoodFriends(registering: _registering),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  _registering
                      ? 'Daftar untuk mulai menulis jurnal.'
                      : 'Masuk untuk melanjutkan jurnalmu.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                Text('Email', style: textTheme.labelLarge),
                const SizedBox(height: 7),
                TextFormField(
                  key: Key('${_mode}_email_field'),
                  controller: _emailController,
                  enabled: !isBusy,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.mail_outline_rounded, size: 21),
                    hintText: 'nama@email.com',
                    errorMaxLines: 2,
                  ),
                  validator: SessionController.validateEmail,
                ),
                const SizedBox(height: 15),
                Text('Sandi', style: textTheme.labelLarge),
                const SizedBox(height: 7),
                _passwordField(),
                if (_registering) ...[
                  const SizedBox(height: 15),
                  Text('Konfirmasi sandi', style: textTheme.labelLarge),
                  const SizedBox(height: 7),
                  _passwordField(confirmation: true),
                ],
                if (feedback != null)
                  _FeedbackBanner(
                    message: feedback,
                    error: !widget.controller.isAuthenticated,
                  ),
                const SizedBox(height: 22),
                PixelShadowBox(
                  shadowColor: PixelDayColors.pixelBorder,
                  child: FilledButton.icon(
                    key: Key('${_mode}_submit_button'),
                    onPressed: isBusy ? null : _handleSubmit,
                    iconAlignment: IconAlignment.end,
                    icon: isBusy
                        ? null
                        : const Icon(Icons.arrow_forward_rounded, size: 20),
                    label: isBusy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: PixelDayColors.onPrimary,
                            ),
                          )
                        : Text(
                            _registering ? 'Daftar' : 'Masuk',
                            style: const TextStyle(fontSize: 18),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        TextButton(
          onPressed: isBusy ? null : _switchMode,
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            textStyle: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(
            _registering
                ? 'Sudah punya akun? Masuk'
                : 'Belum punya akun? Daftar',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _MoodFriends extends StatelessWidget {
  const _MoodFriends({required this.registering});
  final bool registering;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: -.15,
          child: PixelMoodIcon(
            moodCode: registering ? 'tired' : 'normal',
            size: 26,
          ),
        ),
        Transform.rotate(
          angle: .13,
          child: const PixelMoodIcon(moodCode: 'happy', size: 31),
        ),
      ],
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.message, required this.error});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error ? PixelDayColors.error : PixelDayColors.primary;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: error ? PixelDayColors.errorSoft : PixelDayColors.primarySoft,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
        ),
        child: Row(
          children: [
            Icon(
              error ? Icons.error_outline : Icons.check_circle_outline,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
