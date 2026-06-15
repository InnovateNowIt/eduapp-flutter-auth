// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../enums/app_enums.dart';
import '../validators/app_validator.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/gradient_scaffold.dart';
import '../utils/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  final AuthController authController;
  const RegisterScreen({super.key, required this.authController});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl  = TextEditingController();
  final _emailCtrl     = TextEditingController();
  final _passwordCtrl  = TextEditingController();
  final _confirmCtrl   = TextEditingController();

  bool _showPassword = false;
  bool _showConfirm  = false;
  Gender? _selectedGender;
  bool _formValid = false;
  int  _passwordStrength = 0;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();

    _firstNameCtrl.addListener(_checkValidity);
    _lastNameCtrl.addListener(_checkValidity);
    _emailCtrl.addListener(_checkValidity);
    _passwordCtrl.addListener(() {
      _checkValidity();
      setState(() => _passwordStrength = AppValidator.passwordStrength(_passwordCtrl.text));
    });
    _confirmCtrl.addListener(_checkValidity);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _firstNameCtrl.dispose(); _lastNameCtrl.dispose(); _emailCtrl.dispose();
    _passwordCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  void _checkValidity() {
    final valid =
        AppValidator.validateFirstName(_firstNameCtrl.text) == null &&
        AppValidator.validateLastName(_lastNameCtrl.text) == null &&
        AppValidator.validateEmail(_emailCtrl.text) == null &&
        AppValidator.validatePassword(_passwordCtrl.text) == null &&
        AppValidator.validateConfirmPassword(_confirmCtrl.text, _passwordCtrl.text) == null &&
        _selectedGender != null;
    if (valid != _formValid) setState(() => _formValid = valid);
  }

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGender == null) { _snack('Please select your gender', isError: true); return; }
    final success = await widget.authController.register(
      firstName: _firstNameCtrl.text, lastName: _lastNameCtrl.text,
      email: _emailCtrl.text, password: _passwordCtrl.text, gender: _selectedGender!,
    );
    if (!mounted) return;
    if (success) _showSuccessDialog();
    else _snack(widget.authController.errorMessage ?? 'Registration failed', isError: true);
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFFF4F3FF), Colors.white],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80, height: 80,
                decoration: const BoxDecoration(gradient: AppTheme.tealGradient, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 42),
              ),
              const SizedBox(height: 20),
              const Text('Account Created! 🎉', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
              const SizedBox(height: 10),
              Text('Welcome, ${_firstNameCtrl.text}! Your account is ready.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.5)),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () { Navigator.pop(context); Navigator.of(context).pushReplacementNamed('/login'); },
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accentLight]), borderRadius: BorderRadius.circular(16)),
                  child: const Center(child: Text('Go to Login', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white, size: 18), const SizedBox(width: 8), Expanded(child: Text(msg))]),
      backgroundColor: isError ? AppTheme.errorColor : AppTheme.successColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Create Account',
      subtitle: 'Join SE 8B — fill in your details',
      headerHeight: 260,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Step label ──────────────────────────────────────────
                _sectionLabel('Personal Information', Icons.person_rounded, AppTheme.accent),
                const SizedBox(height: 14),

                // ── Name Row ───────────────────────────────────────────
                Row(children: [
                  Expanded(child: CustomTextField(controller: _firstNameCtrl, label: 'First Name', hint: 'Muhammad', prefixIcon: Icons.badge_outlined, validator: AppValidator.validateFirstName, onChanged: (_) => _checkValidity())),
                  const SizedBox(width: 12),
                  Expanded(child: CustomTextField(controller: _lastNameCtrl, label: 'Last Name', hint: 'Rayyan', prefixIcon: Icons.badge_outlined, validator: AppValidator.validateLastName, onChanged: (_) => _checkValidity())),
                ]),
                const SizedBox(height: 14),

                // ── Email ──────────────────────────────────────────────
                CustomTextField(controller: _emailCtrl, label: 'Email Address', hint: 'rayyan@email.com', prefixIcon: Icons.alternate_email_rounded, keyboardType: TextInputType.emailAddress, validator: AppValidator.validateEmail, onChanged: (_) => _checkValidity()),
                const SizedBox(height: 14),

                // ── Gender Dropdown ────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.inputBorder, width: 1.5),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
                  ),
                  child: DropdownButtonFormField<Gender>(
                    value: _selectedGender,
                    decoration: InputDecoration(
                      labelText: 'Gender',
                      prefixIcon: const Icon(Icons.wc_rounded, size: 20, color: AppTheme.accent),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                    items: Gender.values.map((g) => DropdownMenuItem(value: g, child: Text(g.label))).toList(),
                    onChanged: (v) { setState(() => _selectedGender = v); _checkValidity(); },
                    validator: AppValidator.validateGender,
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 20),

                _sectionLabel('Security', Icons.lock_rounded, AppTheme.highlight),
                const SizedBox(height: 14),

                // ── Password ───────────────────────────────────────────
                CustomTextField(
                  controller: _passwordCtrl, label: 'Password', hint: 'Min 6 chars, 1 uppercase, 1 special',
                  prefixIcon: Icons.lock_outline_rounded, obscureText: !_showPassword,
                  validator: AppValidator.validatePassword, onChanged: (_) => _checkValidity(),
                  suffixIcon: IconButton(
                    icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                    onPressed: () => setState(() => _showPassword = !_showPassword),
                  ),
                ),
                if (_passwordCtrl.text.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _buildStrengthBar(),
                ],
                const SizedBox(height: 14),

                // ── Confirm Password ───────────────────────────────────
                CustomTextField(
                  controller: _confirmCtrl, label: 'Confirm Password', hint: 'Re-enter your password',
                  prefixIcon: Icons.lock_outline_rounded, obscureText: !_showConfirm,
                  textInputAction: TextInputAction.done,
                  validator: (v) => AppValidator.validateConfirmPassword(v, _passwordCtrl.text),
                  onChanged: (_) => _checkValidity(),
                  suffixIcon: IconButton(
                    icon: Icon(_showConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                    onPressed: () => setState(() => _showConfirm = !_showConfirm),
                  ),
                ),
                const SizedBox(height: 30),

                // ── Register Button ────────────────────────────────────
                AnimatedBuilder(
                  animation: widget.authController,
                  builder: (_, __) {
                    final loading = widget.authController.isLoading;
                    return GestureDetector(
                      onTap: (_formValid && !loading) ? _onRegister : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 56, width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: _formValid ? const LinearGradient(colors: [AppTheme.accent, AppTheme.accentLight]) : const LinearGradient(colors: [Color(0xFFD1D5DB), Color(0xFFD1D5DB)]),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: _formValid ? [BoxShadow(color: AppTheme.accent.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))] : [],
                        ),
                        child: Center(
                          child: loading
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 20),
                                const SizedBox(width: 10),
                                const Text('Create Account', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.3)),
                              ]),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),

                // ── Login link ─────────────────────────────────────────
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('Already have an account? ', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushReplacementNamed('/login'),
                    child: const Text('Login', style: TextStyle(color: AppTheme.accent, fontSize: 14, fontWeight: FontWeight.w800)),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label, IconData icon, Color color) {
    return Row(children: [
      Container(
        width: 32, height: 32,
        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 17),
      ),
      const SizedBox(width: 10),
      Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.3)),
    ]);
  }

  Widget _buildStrengthBar() {
    final colors = [AppTheme.errorColor, AppTheme.warningColor, AppTheme.amber, AppTheme.successColor];
    final color = _passwordStrength > 0 ? colors[_passwordStrength - 1] : Colors.grey.shade300;
    final labels = ['', 'Weak', 'Fair', 'Good', 'Strong'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: List.generate(4, (i) => Expanded(
          child: Container(
            margin: const EdgeInsets.only(right: 4),
            height: 5,
            decoration: BoxDecoration(
              color: i < _passwordStrength ? color : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ))),
        const SizedBox(height: 5),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Password Strength', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          Text(labels[_passwordStrength], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ]),
      ],
    );
  }
}
