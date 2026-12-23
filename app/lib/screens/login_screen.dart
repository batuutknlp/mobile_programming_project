import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../viewmodels/auth_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool isRegister}) async {
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthViewModel>();
    final ok = isRegister
        ? await auth.register(
            username: _usernameController.text,
            password: _passwordController.text,
          )
        : await auth.login(
            username: _usernameController.text,
            password: _passwordController.text,
          );
    if (!mounted) return;
    if (ok) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: FoodRouteColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 18),
                  _buildLogoCard(),
                  const SizedBox(height: 46),
                  _buildInputField(
                    controller: _usernameController,
                    hintText: 'Kullanıcı Adı',
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => auth.clearError(),
                  ),
                  const SizedBox(height: 18),
                  _buildInputField(
                    controller: _passwordController,
                    hintText: 'Şifre',
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => auth.clearError(),
                    onSubmitted: (_) => _submit(isRegister: false),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: FoodRouteColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => auth.setKeepLoggedIn(!auth.keepLoggedIn),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: auth.keepLoggedIn,
                              onChanged: (value) =>
                                  auth.setKeepLoggedIn(value ?? false),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Oturumu Açık Tut',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: FoodRouteColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (auth.errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7DDDD),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: FoodRouteColors.crossRed),
                      ),
                      child: Text(
                        auth.errorMessage!,
                        style: const TextStyle(
                          color: FoodRouteColors.crossRed,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(
                        label: 'Kaydol',
                        isLoading: auth.isLoading,
                        onTap: () => _submit(isRegister: true),
                      ),
                      _buildActionButton(
                        label: 'Giriş Yap',
                        isLoading: auth.isLoading,
                        onTap: () => _submit(isRegister: false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 92),
                  _buildConsentRow(
                    value: auth.kvkkAccepted,
                    onChanged: (value) => auth.setKvkkAccepted(value ?? false),
                    text: 'KVKK Hakkında Aydınlatma Metnini Kabul Ediyorum',
                  ),
                  const SizedBox(height: 12),
                  _buildConsentRow(
                    value: auth.marketingAccepted,
                    onChanged: (value) =>
                        auth.setMarketingAccepted(value ?? false),
                    text:
                        'Kampanya, indirim ve duyurulardan haberdar olmak için tarafıma ticari elektronik ileti (SMS, E-posta) gönderilmesine onay veriyorum.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: FoodRouteColors.cardSurface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: FoodRouteColors.softShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const SweepGradient(
                    colors: [
                      Color(0xFFE63946),
                      Color(0xFFF4A261),
                      Color(0xFF2A9D8F),
                      Color(0xFF1B3CC9),
                      Color(0xFFE63946),
                    ],
                  ),
                  boxShadow: FoodRouteColors.pressedShadow,
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: FoodRouteColors.cardSurface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.restaurant_rounded,
                  color: Color(0xFFD93D28),
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
              children: [
                TextSpan(
                  text: 'Food',
                  style: TextStyle(color: Color(0xFFD93D28)),
                ),
                TextSpan(
                  text: 'Route',
                  style: TextStyle(color: Color(0xFF1F5E72)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: FoodRouteColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: FoodRouteColors.softShadow,
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: const TextStyle(
          color: FoodRouteColors.textPrimary,
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          filled: true,
          fillColor: Colors.transparent,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 15,
          ),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: FoodRouteColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: FoodRouteColors.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: isLoading ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
            child: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: FoodRouteColors.textPrimary,
                    ),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: FoodRouteColors.textPrimary,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildConsentRow({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String text,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => onChanged(!value),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: value,
              onChanged: onChanged,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  color: FoodRouteColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
