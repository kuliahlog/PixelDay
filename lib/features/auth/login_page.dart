import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/brand_mark.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/auth/session_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.controller,
    this.onAuthenticated,
  });

  final SessionController controller;
  final VoidCallback? onAuthenticated;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    final success = await widget.controller.signIn(
      _emailController.text,
      _passwordController.text,
    );
    if (!mounted) {
      return;
    }
    if (success) {
      _passwordController.clear();
      widget.onAuthenticated?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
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
                padding: const EdgeInsets.symmetric(
                  horizontal: PixelDaySpacing.xl,
                  vertical: PixelDaySpacing.xl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const PixelDayBrandMark(pixelSize: 22, spacing: 6),
                      const SizedBox(height: PixelDaySpacing.lg),
                      Text(
                        'PixelDay',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: PixelDaySpacing.xs),
                      Text(
                        'Masuk ke jurnal suasana hatimu',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: PixelDaySpacing.xl),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(PixelDaySpacing.xl),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  key: const Key('login_email_field'),
                                  controller: _emailController,
                                  enabled: !isBusy,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(
                                      Icons.mail_outline_rounded,
                                    ),
                                  ),
                                  validator: SessionController.validateEmail,
                                ),
                                const SizedBox(height: PixelDaySpacing.md),
                                TextFormField(
                                  key: const Key('login_password_field'),
                                  controller: _passwordController,
                                  enabled: !isBusy,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) {
                                    _handleSubmit();
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Sandi',
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                    suffixIcon: IconButton(
                                      tooltip: _obscurePassword
                                          ? 'Tampilkan sandi'
                                          : 'Sembunyikan sandi',
                                      onPressed: isBusy
                                          ? null
                                          : () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: SessionController.validatePassword,
                                ),
                                if (feedback != null) ...[
                                  const SizedBox(height: PixelDaySpacing.md),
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
                                          PixelDayRadius.control,
                                        ),
                                        border: Border.all(
                                          color: isError
                                              ? PixelDayColors.error.withValues(
                                                  alpha: 0.25,
                                                )
                                              : PixelDayColors.border,
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            isError
                                                ? Icons.error_outline_rounded
                                                : Icons
                                                      .check_circle_outline_rounded,
                                            size: 18,
                                            color: isError
                                                ? PixelDayColors.error
                                                : PixelDayColors.primary,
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
                                                fontSize: 14,
                                                height: 1.35,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: PixelDaySpacing.lg),
                                FilledButton(
                                  key: const Key('login_submit_button'),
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
                                      : const Text('Masuk'),
                                ),
                              ],
                            ),
                          ),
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
