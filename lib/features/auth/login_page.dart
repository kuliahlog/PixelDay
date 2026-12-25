import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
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
                        'Masuk ke jurnal suasana hatimu',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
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
                              if (feedback != null) ...[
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
                                key: const Key('login_email_field'),
                                controller: _emailController,
                                enabled: !isBusy,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                decoration: const InputDecoration(
                                  hintText: 'nama@email.com',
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
                                  hintText: 'Masukkan sandi',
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
                              const SizedBox(height: PixelDaySpacing.xl),
                              PixelShadowBox(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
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
                                ),
                              ),
                            ],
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
