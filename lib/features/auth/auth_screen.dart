import 'package:flutter/material.dart';

import '../../core/app_config.dart';
import '../../core/app_theme.dart';
import '../../data/app_controller.dart';
import '../../models/user_profile.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({required this.controller, super.key});

  final AppController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _documentNumber = TextEditingController();
  final _email = TextEditingController(text: 'hola@nitida.co');
  final _phone = TextEditingController();
  final _password = TextEditingController(text: 'aseo2026');
  final _confirmPassword = TextEditingController();
  String _documentType = 'Cédula de ciudadanía';
  bool _isRegistering = false;
  bool _acceptedTerms = false;
  bool _showPassword = false;
  bool _loading = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _documentNumber.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio'
      : null;

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa tu correo electrónico';
    }
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())
        ? null
        : 'Ingresa un correo válido';
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa tu contraseña';
    if (_isRegistering && value.length < 8) {
      return 'Usa al menos 8 caracteres';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isRegistering && !_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Acepta los términos para continuar.')),
      );
      return;
    }
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    if (_isRegistering) {
      widget.controller.register(
        UserProfile(
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          email: _email.text.trim(),
          documentType: _documentType,
          documentNumber: _documentNumber.text.trim(),
          phone: _phone.text.trim(),
        ),
      );
    } else {
      widget.controller.signIn(_email.text);
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) const Expanded(flex: 5, child: _WelcomePanel()),
            Expanded(
              flex: wide ? 4 : 1,
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 56 : 24,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 450),
                    child: _buildForm(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (MediaQuery.sizeOf(context).width < 900)
            const Padding(
              padding: EdgeInsets.only(bottom: 34),
              child: BrandMark(),
            ),
          Text(
            _isRegistering ? 'Crea tu cuenta' : 'Qué bueno tenerte aquí',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _isRegistering
                ? 'Un hogar en orden empieza con un paso.'
                : 'Inicia sesión y deja el aseo en nuestras manos.',
            style: const TextStyle(color: AppTheme.muted, height: 1.5),
          ),
          const SizedBox(height: 28),
          if (_isRegistering) ...[
            Row(
              children: [
                Expanded(
                  child: _field(
                    _firstName,
                    'Nombres',
                    validator: _required,
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _field(
                    _lastName,
                    'Apellidos',
                    validator: _required,
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _documentType,
              decoration: const InputDecoration(labelText: 'Tipo de documento'),
              items:
                  const [
                        'Cédula de ciudadanía',
                        'Cédula de extranjería',
                        'Pasaporte',
                      ]
                      .map(
                        (item) =>
                            DropdownMenuItem(value: item, child: Text(item)),
                      )
                      .toList(),
              onChanged: (value) => setState(() => _documentType = value!),
            ),
            const SizedBox(height: 14),
            _field(
              _documentNumber,
              'Número de documento',
              validator: _required,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),
          ],
          _field(
            _email,
            'Correo electrónico',
            validator: _emailValidator,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.mail_outline,
          ),
          if (_isRegistering) ...[
            const SizedBox(height: 14),
            _field(
              _phone,
              'Teléfono / WhatsApp',
              validator: _required,
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.phone_outlined,
            ),
          ],
          const SizedBox(height: 14),
          _field(
            _password,
            'Contraseña',
            validator: _passwordValidator,
            obscureText: !_showPassword,
            prefixIcon: Icons.lock_outline,
            suffixIcon: IconButton(
              tooltip: _showPassword
                  ? 'Ocultar contraseña'
                  : 'Mostrar contraseña',
              onPressed: () => setState(() => _showPassword = !_showPassword),
              icon: Icon(
                _showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          if (_isRegistering) ...[
            const SizedBox(height: 14),
            _field(
              _confirmPassword,
              'Confirmar contraseña',
              obscureText: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Confirma tu contraseña';
                }
                return value == _password.text
                    ? null
                    : 'Las contraseñas no coinciden';
              },
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _acceptedTerms,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Acepto los términos y condiciones',
                style: TextStyle(fontSize: 13),
              ),
              onChanged: (value) =>
                  setState(() => _acceptedTerms = value ?? false),
            ),
          ] else
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Si tuviéramos una cuenta real, te enviaríamos un enlace de recuperación.',
                    ),
                  ),
                ),
                child: const Text('¿Olvidaste tu contraseña?'),
              ),
            ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(_isRegistering ? 'Crear mi cuenta' : 'Iniciar sesión'),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _isRegistering
                    ? '¿Ya tienes una cuenta?'
                    : '¿Aún no tienes cuenta?',
                style: const TextStyle(color: AppTheme.muted),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => _isRegistering = !_isRegistering),
                child: Text(_isRegistering ? 'Inicia sesión' : 'Regístrate'),
              ),
            ],
          ),
          if (!_isRegistering) ...[
            const SizedBox(height: 12),
            const Text(
              'Modo demostración · Puedes usar cualquier correo y contraseña válidos.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    IconData? prefixIcon,
    Widget? suffixIcon,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: keyboardType,
    obscureText: obscureText,
    textCapitalization: textCapitalization,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      suffixIcon: suffixIcon,
    ),
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.onLight = false});

  final bool onLight;

  @override
  Widget build(BuildContext context) {
    final foreground = onLight ? Colors.white : AppTheme.forest;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: onLight
                ? Colors.white.withValues(alpha: 0.15)
                : AppTheme.mint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(Icons.spa_outlined, color: foreground, size: 23),
        ),
        const SizedBox(width: 10),
        Text(
          AppConfig.businessName,
          style: TextStyle(
            color: foreground,
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
      ],
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: AppTheme.forest,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandMark(onLight: true),
          const Spacer(),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(height: 26),
          Text(
            AppConfig.tagline,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Aseo confiable, a tu ritmo. Agenda en minutos y disfruta más de tu espacio.',
            style: TextStyle(
              color: Color(0xFFD7E8E2),
              fontSize: 16,
              height: 1.6,
            ),
          ),
          const Spacer(),
          const Row(
            children: [
              Icon(Icons.verified_user_outlined, color: Color(0xFFA7D5C2)),
              SizedBox(width: 10),
              Text(
                'Un servicio pensado para ti y tu hogar',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
