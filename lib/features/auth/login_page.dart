import 'package:material_ui/material_ui.dart';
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
                  constraints: const BoxConstraints(
                    maxWidth: PixelDayBreakpoints.maxFormWidth,
                  ),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(PixelDaySpacing.xl),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'PixelDay',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: PixelDaySpacing.xs),
                            Text(
                              'Masuk ke jurnal suasana hatimu',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: PixelDaySpacing.xl),
                            TextFormField(
                              key: const Key('login_email_field'),
                              controller: _emailController,
                              enabled: !isBusy,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                border: OutlineInputBorder(),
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
                                border: const OutlineInputBorder(),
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
                              Container(
                                padding: const EdgeInsets.all(
                                  PixelDaySpacing.md,
                                ),
                                decoration: BoxDecoration(
                                  color: PixelDayColors.emptyCell,
                                  borderRadius: BorderRadius.circular(
                                    PixelDayRadius.pixel,
                                  ),
                                ),
                                child: Text(
                                  feedback,
                                  style: TextStyle(
                                    color: isError
                                        ? PixelDayColors.error
                                        : PixelDayColors.primary,
                                    fontWeight: FontWeight.w600,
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
                                      ),
                                    )
                                  : const Text('Masuk'),
                            ),
                          ],
                        ),
                      ),
                    ),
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
