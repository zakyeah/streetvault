import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/providers/auth_provider.dart';
import 'package:streetvault_mobile/navigation/main_navigation.dart';
import 'package:streetvault_mobile/screens/welcome/welcome_screen.dart';

class AuthScreen extends StatefulWidget {
  final bool startWithRegister;
  const AuthScreen({super.key, this.startWithRegister = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  bool _isRegister = false;

  // Login controllers
  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();
  bool _loginObscure = true;
  bool _loginAgree = false;

  // Register controllers
  final _regName = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPassword = TextEditingController();
  final _regConfirm = TextEditingController();
  bool _regObscure = true;
  bool _regObscureConfirm = true;
  bool _regAgree = false;

  String? _error;
  bool _loading = false;

  static const Color _navy = Color(0xFF1F2A5C);
  static const Color _bgDark = Color(0xFF0B0F1A);

  @override
  void initState() {
    super.initState();
    _isRegister = widget.startWithRegister;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
      value: 1.0,
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    _loginEmail.dispose();
    _loginPassword.dispose();
    _regName.dispose();
    _regEmail.dispose();
    _regPassword.dispose();
    _regConfirm.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isRegister = !_isRegister;
      _error = null;
    });
    _controller.forward(from: 0.0);
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    }
  }

  Future<void> _submitLogin() async {
    if (!_loginAgree) {
      setState(() => _error = 'Centang persetujuan terlebih dahulu');
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      await context
          .read<AuthProvider>()
          .login(_loginEmail.text, _loginPassword.text);
      if (!mounted) return;
      // Hapus SEMUA route sebelumnya → MainNavigation jadi route tunggal
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigation()),
        (_) => false,
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _submitRegister() async {
    if (!_regAgree) {
      setState(() => _error = 'Centang persetujuan terlebih dahulu');
      return;
    }
    if (_regPassword.text != _regConfirm.text) {
      setState(() => _error = 'Password dan konfirmasi tidak sama');
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      await context.read<AuthProvider>().register(
            _regName.text,
            _regEmail.text,
            _regPassword.text,
            _regConfirm.text,
          );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigation()),
        (_) => false,
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: Stack(
        children: [
          // Background statis
          Positioned.fill(
            child: Image.asset(
              'assets/images/welcome_bg.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: _bgDark),
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.55)),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: TextButton.icon(
                    onPressed: _handleBack,
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    label: const Text(
                      'Back',
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ),
                ),

                const Spacer(),

                // Card putih statis
                Expanded(
                  flex: _isRegister ? 7 : 6,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return FadeTransition(
                            opacity: _fade,
                            child: SlideTransition(
                              position: _slide,
                              child: child,
                            ),
                          );
                        },
                        child: _isRegister
                            ? _buildRegisterContent()
                            : _buildLoginContent(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Welcome back',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111111),
          ),
        ),
        const SizedBox(height: 28),

        if (_error != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _error!,
              style: TextStyle(color: Colors.red.shade700, fontSize: 13),
            ),
          ),
          const SizedBox(height: 16),
        ],

        _LabeledField(
          label: 'Email',
          hint: 'Enter Email',
          controller: _loginEmail,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),

        _LabeledField(
          label: 'Password',
          hint: 'Enter Password',
          controller: _loginPassword,
          obscure: _loginObscure,
          suffix: IconButton(
            icon: Icon(
              _loginObscure ? Icons.visibility_off : Icons.visibility,
              size: 20,
              color: Colors.grey,
            ),
            onPressed: () => setState(() => _loginObscure = !_loginObscure),
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: _loginAgree,
                activeColor: _navy,
                onChanged: (v) => setState(() => _loginAgree = v ?? false),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'I agree to the processing of Personal data',
                style: TextStyle(fontSize: 12, color: Color(0xFF555555)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: _loading ? null : _submitLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: _navy,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(27),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Sign in'),
          ),
        ),
        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Don't have an account? ",
              style: TextStyle(fontSize: 13, color: Color(0xFF777777)),
            ),
            GestureDetector(
              onTap: _toggleMode,
              child: Text(
                'Sign up',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRegisterContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Get Started',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111111),
          ),
        ),
        const SizedBox(height: 28),

        if (_error != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _error!,
              style: TextStyle(color: Colors.red.shade700, fontSize: 13),
            ),
          ),
          const SizedBox(height: 16),
        ],

        _LabeledField(
          label: 'Name',
          hint: 'Enter Name',
          controller: _regName,
        ),
        const SizedBox(height: 18),

        _LabeledField(
          label: 'Email',
          hint: 'Enter Email',
          controller: _regEmail,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),

        _LabeledField(
          label: 'Password',
          hint: 'Enter Password',
          controller: _regPassword,
          obscure: _regObscure,
          suffix: IconButton(
            icon: Icon(
              _regObscure ? Icons.visibility_off : Icons.visibility,
              size: 20,
              color: Colors.grey,
            ),
            onPressed: () => setState(() => _regObscure = !_regObscure),
          ),
        ),
        const SizedBox(height: 18),

        _LabeledField(
          label: 'Confirm Password',
          hint: 'Re-enter Password',
          controller: _regConfirm,
          obscure: _regObscureConfirm,
          suffix: IconButton(
            icon: Icon(
              _regObscureConfirm ? Icons.visibility_off : Icons.visibility,
              size: 20,
              color: Colors.grey,
            ),
            onPressed: () =>
                setState(() => _regObscureConfirm = !_regObscureConfirm),
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: _regAgree,
                activeColor: _navy,
                onChanged: (v) => setState(() => _regAgree = v ?? false),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'I agree to the processing of Personal data',
                style: TextStyle(fontSize: 12, color: Color(0xFF555555)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: _loading ? null : _submitRegister,
            style: ElevatedButton.styleFrom(
              backgroundColor: _navy,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(27),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Sign up'),
          ),
        ),
        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Already have an account? ',
              style: TextStyle(fontSize: 13, color: Color(0xFF777777)),
            ),
            GestureDetector(
              onTap: _toggleMode,
              child: Text(
                'Sign in',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;

  const _LabeledField({
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              suffixIcon: suffix,
            ),
          ),
        ),
        Positioned(
          left: 20,
          top: -8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            color: Colors.white,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF444444),
              ),
            ),
          ),
        ),
      ],
    );
  }
}