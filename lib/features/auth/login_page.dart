import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/auth/session_controller.dart';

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
    child: _buildPage(context),
  );

  Widget _buildPage(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isBusy = widget.controller.isBusy;
        final feedback = widget.controller.feedbackMessage;
        final isError = !widget.controller.isAuthenticated && feedback != null;

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(PixelDaySpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: PixelDaySpacing.md,
                        runSpacing: PixelDaySpacing.sm,
                        children: [
                          PixelCalendarLogo(size: 54),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'PixelDay',
                                style: TextStyle(
                                  fontFamily: PixelDayFonts.display,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  height: 1.05,
                                  color: PixelDayColors.textPrimary,
                                  shadows: [
                                    Shadow(
                                      color: PixelDayColors.pixelShadow,
                                      offset: Offset(2, 2),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'A YEAR IN PIXELS',
                                style: TextStyle(
                                  fontFamily: PixelDayFonts.display,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 1.2,
                                  color: PixelDayColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: PixelDaySpacing.md),
                      Text(
                        _registering
                            ? 'Buat akun'
                            : 'Masuk ke jurnal suasana hatimu',
                        textAlign: TextAlign.center,
                        style: _registering
                            ? textTheme.titleLarge
                            : textTheme.bodyMedium,
                      ),
                      const SizedBox(height: PixelDaySpacing.xl),
                      PixelCard(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (feedback != null && !_registering) ...[
                                Semantics(
                                  liveRegion: true,
                                  child: Container(
                                    padding: const EdgeInsets.all(
                                      PixelDaySpacing.md,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isError
                                          ? PixelDayColors.errorSoft
                                          : PixelDayColors.primarySoft,
                                      borderRadius: BorderRadius.circular(
                                        PixelDayRadius.pixelControl,
                                      ),
                                      border: Border.all(
                                        color: isError
                                            ? PixelDayColors.error
                                            : PixelDayColors.pixelBorder,
                                        width: 2,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 22,
                                          height: 22,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: isError
                                                ? PixelDayColors.error
                                                : PixelDayColors.primary,
                                            borderRadius: BorderRadius.circular(
                                              PixelDayRadius.yearPixel,
                                            ),
                                          ),
                                          child: Text(
                                            isError ? '!' : '✓',
                                            style: const TextStyle(
                                              fontFamily: PixelDayFonts.display,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: PixelDayColors.onPrimary,
                                              height: 1,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          width: PixelDaySpacing.sm,
                                        ),
                                        Expanded(
                                          child: Text(
                                            feedback,
                                            style: TextStyle(
                                              color: isError
                                                  ? PixelDayColors.error
                                                  : PixelDayColors.primary,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                              height: 1.35,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: PixelDaySpacing.lg),
                              ],
                              Text(
                                'Email',
                                style: textTheme.labelLarge?.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                key: Key('${_mode}_email_field'),
                                controller: _emailController,
                                enabled: !isBusy,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                decoration: const InputDecoration(
                                  hintText: 'nama@email.com',
                                  errorMaxLines: 2,
                                ),
                                validator: SessionController.validateEmail,
                              ),
                              const SizedBox(height: PixelDaySpacing.md),
                              Text(
                                'Sandi',
                                style: textTheme.labelLarge?.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _passwordField(),
                              if (_registering) ...[
                                const SizedBox(height: PixelDaySpacing.md),
                                Text(
                                  'Konfirmasi sandi',
                                  style: textTheme.labelLarge?.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _passwordField(confirmation: true),
                                if (feedback != null) ...[
                                  const SizedBox(height: PixelDaySpacing.md),
                                  Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      feedback,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: PixelDayColors.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                              const SizedBox(height: PixelDaySpacing.xl),
                              PixelShadowBox(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    key: Key('${_mode}_submit_button'),
                                    onPressed: isBusy
                                        ? null
                                        : () {
                                            _handleSubmit();
                                          },
                                    child: isBusy
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: PixelDayColors.onPrimary,
                                            ),
                                          )
                                        : Text(
                                            _registering ? 'Daftar' : 'Masuk',
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: PixelDaySpacing.sm),
                      TextButton(
                        onPressed: isBusy ? null : _switchMode,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(
                          _registering
                              ? 'Sudah punya akun? Masuk'
                              : 'Belum punya akun? Daftar',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
