import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../state/auth_notifier.dart';
import '../../shared/custom_button.dart';

class DesktopLoginScreen extends StatefulWidget {
  final AuthNotifier notifier;

  const DesktopLoginScreen({super.key, required this.notifier});

  @override
  State<DesktopLoginScreen> createState() => _DesktopLoginScreenState();
}

class _DesktopLoginScreenState extends State<DesktopLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar / Branding Illustration Panel
          Expanded(
            flex: 6,
            child: Container(
              color: Theme.of(context).primaryColor,
              child: const Center(
                child: Padding(
                  padding: EdgeInsets.all(48.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.dashboard_customize_outlined, size: 96, color: Colors.white),
                      SizedBox(height: 24),
                      Text(
                        'GMAO Premium Core',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Next-generation industrial asset management, real-time predictions, and preventive intervention workflows.',
                        style: TextStyle(fontSize: 18, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Form Login Panel
          Expanded(
            flex: 5,
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 64.0),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Administrative Login',
                            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Please authenticate to access your operations dashboard.',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 36),
                          AutofillGroup(
                            child: Column(
                              children: [
                                TextField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.email],
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: 'Email Address',
                                    prefixIcon: const Icon(Icons.email_outlined),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                TextField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  autofillHints: const [AutofillHints.password],
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) {
                                    TextInput.finishAutofillContext();
                                    widget.notifier.login(_emailController.text, _passwordController.text);
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Mot de passe',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          ListenableBuilder(
                            listenable: widget.notifier,
                            builder: (context, _) {
                              if (widget.notifier.status == AuthStatus.error) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Text(
                                    widget.notifier.errorMessage ?? '',
                                    style: const TextStyle(color: Colors.red, fontSize: 14),
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                          ListenableBuilder(
                            listenable: widget.notifier,
                            builder: (context, _) {
                              return CustomButton(
                                text: "S'identifier",
                                isLoading: widget.notifier.status == AuthStatus.loading,
                                onPressed: () {
                                  TextInput.finishAutofillContext();
                                  widget.notifier.login(
                                    _emailController.text,
                                    _passwordController.text,
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.center,
                            child: TextButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Forgot Password?'),
                                    content: const Text(
                                      'To reset your password, please contact your administrator directly (e.g., via phone call).\n\n'
                                      'They will generate a secure 6-digit temporary code for you. You can use this code in the password field to log in and set a new password.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(context).pop(),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              child: const Text('Forgot Password?'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
