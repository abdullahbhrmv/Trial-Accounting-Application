import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../constants/app_constants.dart';
import '../utils/responsive_helper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    try {
      await authProvider.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );

      if (authProvider.isAuthenticated && mounted) {
        Navigator.of(context).pushReplacementNamed('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Giriş başarısız: ${e.toString()}');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.errorColor,
      ),
    );
  }

  void _togglePasswordVisibility() {
    setState(() => _obscurePassword = !_obscurePassword);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.isAuthenticated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushReplacementNamed('/dashboard');
            });
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final responsive = ResponsiveHelper(constraints.maxWidth);
              return _buildLoginContent(authProvider, responsive);
            },
          );
        },
      ),
    );
  }

  Widget _buildLoginContent(AuthProvider authProvider, ResponsiveHelper responsive) {
    return Container(
      decoration: _buildBackgroundGradient(),
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            responsive.getPadding(
              mobile: AppConstants.spacingXXLarge,
              tablet: AppConstants.spacingXXXLarge,
              desktop: AppConstants.spacingXXXLarge,
            ),
          ),
          child: _buildLoginCard(authProvider, responsive),
        ),
      ),
    );
  }

  BoxDecoration _buildBackgroundGradient() {
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppConstants.primaryColor,
          AppConstants.secondaryColor,
        ],
      ),
    );
  }

  Widget _buildLoginCard(AuthProvider authProvider, ResponsiveHelper responsive) {
    final maxWidth = responsive.isMobile ? double.infinity : 500.0;

    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: EdgeInsets.all(
        responsive.getPadding(
          mobile: AppConstants.spacingXXLarge,
          tablet: AppConstants.spacingXXXLarge,
          desktop: 40.0,
        ),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildLogo(responsive),
            SizedBox(height: responsive.isMobile ? AppConstants.spacingXXLarge : AppConstants.spacingXXXLarge),
            _buildTitle(responsive),
            const SizedBox(height: AppConstants.spacingSmall),
            _buildSubtitle(responsive),
            SizedBox(height: responsive.isMobile ? AppConstants.spacingXXXLarge : 48.0),
            _buildUsernameField(authProvider),
            const SizedBox(height: AppConstants.spacingLarge),
            _buildPasswordField(authProvider),
            const SizedBox(height: AppConstants.spacingXXLarge),
            if (authProvider.error != null) ...[
              _buildErrorMessage(authProvider.error!),
              const SizedBox(height: AppConstants.spacingLarge),
            ],
            _buildLoginButton(authProvider, responsive),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(ResponsiveHelper responsive) {
    final size = responsive.getFontSize(
      mobile: 64.0,
      tablet: 80.0,
      desktop: 80.0,
    );

    return Icon(
      Icons.account_balance,
      size: size,
      color: AppConstants.primaryColor,
    );
  }

  Widget _buildTitle(ResponsiveHelper responsive) {
    return Text(
      AppConstants.appName,
      style: TextStyle(
        fontSize: responsive.getFontSize(
          mobile: AppConstants.fontSizeXXLarge,
          tablet: AppConstants.fontSizeTitle,
          desktop: 28.0,
        ),
        fontWeight: FontWeight.bold,
        color: AppConstants.textPrimary,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSubtitle(ResponsiveHelper responsive) {
    return Text(
      'Lütfen giriş yapınız',
      style: TextStyle(
        fontSize: responsive.getFontSize(
          mobile: AppConstants.fontSizeMedium,
          tablet: AppConstants.fontSizeLarge,
          desktop: AppConstants.fontSizeLarge,
        ),
        color: AppConstants.textSecondary,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildUsernameField(AuthProvider authProvider) {
    return TextFormField(
      controller: _usernameController,
      decoration: InputDecoration(
        labelText: 'Kullanıcı Adı',
        prefixIcon: const Icon(Icons.person, color: AppConstants.primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: const BorderSide(color: AppConstants.primaryColor, width: 2),
        ),
      ),
      validator: _validateUsername,
      enabled: !authProvider.isLoading,
    );
  }

  Widget _buildPasswordField(AuthProvider authProvider) {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      decoration: InputDecoration(
        labelText: 'Şifre',
        prefixIcon: const Icon(Icons.lock, color: AppConstants.primaryColor),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility : Icons.visibility_off,
            color: AppConstants.textSecondary,
          ),
          onPressed: _togglePasswordVisibility,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          borderSide: const BorderSide(color: AppConstants.primaryColor, width: 2),
        ),
      ),
      validator: _validatePassword,
      enabled: !authProvider.isLoading,
      onFieldSubmitted: (_) => _handleLogin(),
    );
  }

  String? _validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kullanıcı adı gereklidir';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Şifre gereklidir';
    }
    return null;
  }

  Widget _buildErrorMessage(String error) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: AppConstants.errorColor.withValues(alpha: 0.1),
        border: Border.all(
          color: AppConstants.errorColor.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error,
            color: AppConstants.errorColor,
            size: AppConstants.iconSizeSmall,
          ),
          const SizedBox(width: AppConstants.spacingSmall),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(
                color: AppConstants.errorColor,
                fontSize: AppConstants.fontSizeMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton(AuthProvider authProvider, ResponsiveHelper responsive) {
    return ElevatedButton(
      onPressed: authProvider.isLoading ? null : _handleLogin,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          vertical: responsive.getPadding(
            mobile: AppConstants.spacingLarge,
            tablet: AppConstants.spacingXLarge,
            desktop: AppConstants.spacingXLarge,
          ),
        ),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        elevation: 2,
      ),
      child: authProvider.isLoading ? _buildLoadingIndicator() : _buildLoginButtonText(responsive),
    );
  }

  Widget _buildLoadingIndicator() {
    return const SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }

  Widget _buildLoginButtonText(ResponsiveHelper responsive) {
    return Text(
      'Giriş Yap',
      style: TextStyle(
        fontSize: responsive.getFontSize(
          mobile: AppConstants.fontSizeLarge,
          tablet: AppConstants.fontSizeXLarge,
          desktop: AppConstants.fontSizeXLarge,
        ),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
