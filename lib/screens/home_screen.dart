import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rutic_app/providers/app_provider.dart';
import 'package:rutic_app/screens/chat_screen.dart' as chat;
import 'package:google_fonts/google_fonts.dart';
import 'package:rutic_app/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    // Initial check connectivity warning
    if (!appProvider.isConnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Only show if not already showing something similar
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
            content: Text(
              appProvider.language == 'es' 
              ? 'Por favor verifica tu conexión a internet.'
              : 'Please check your internet connection.'
            ),
            backgroundColor: Colors.orangeAccent,
            duration: const Duration(seconds: 3),
          ),
        );
      });
    }

    final theme = Theme.of(context);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.primaryColor,
              theme.colorScheme.secondary,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. Header Area (Top)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Language Toggle
                    // Muestra el idioma ACTUAL
                    TextButton(
                      onPressed: () {
                        // Cambia al idioma opuesto
                        appProvider.setLanguage(appProvider.language == 'es' ? 'en' : 'es');
                      },
                      child: Text(
                        appProvider.language.toUpperCase(),
                        style: TextStyle(
                            color: theme.colorScheme.onBackground, 
                            fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Settings Button
                    IconButton(
                      icon: Icon(Icons.settings, color: theme.colorScheme.onBackground),
                      onPressed: () => _showSettingsModal(context, appProvider),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),

              // 2. Title Section
              Text(
                appProvider.language == 'es' ? 'Bienvenido a\nRutic' : 'Welcome\nto Rutic',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onBackground,
                  height: 1.2,
                ),
              ),

              const Spacer(flex: 1),

              // 3. MASCOT IMAGE SECTION
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.all(20),
                child: Image.asset(
                  'assets/images/rutic_mascot.png', // Ruta de la imagen
                  height: 300, 
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Placeholder mientras no agregas la imagen real
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.self_improvement_rounded, size: 100, color: Colors.white.withOpacity(0.8)),
                        const SizedBox(height: 10),
                        Text(
                          "Mascot Image Here",
                          style: TextStyle(color: Colors.white.withOpacity(0.6)),
                        )
                      ],
                    );
                  },
                ),
              ),

              const Spacer(flex: 2),

              // 4. Action Button (Bottom)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          if (appProvider.hasActiveChat) {
                             _checkInternetAndNavigate(context, appProvider, isNew: false);
                          } else {
                             _checkInternetAndNavigate(context, appProvider, isNew: true);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: theme.primaryColor,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          appProvider.hasActiveChat
                              ? (appProvider.language == 'es' ? 'Continuar Chat' : 'Continue Chat')
                              : (appProvider.language == 'es' ? 'Comenzar' : 'Start Chat'),
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    
                    if (appProvider.hasActiveChat) ...[
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                           _checkInternetAndNavigate(context, appProvider, isNew: true);
                        },
                        child: Text(
                          appProvider.language == 'es' ? 'Nueva Conversación' : 'New Conversation',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                      )
                    ]
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _checkInternetAndNavigate(BuildContext context, AppProvider provider, {required bool isNew}) async {
    if (!provider.isConnected) {
      _showNoInternetDialog(context, provider);
      return;
    }

    if (isNew) {
      // Create a simpler start without clearing everything manually if provider handles it
      // But based on previous logic:
      await provider.startNewChat();
    }
    
    if (context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const chat.ChatScreen()));
    }
  }

  void _showNoInternetDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.orangeAccent, size: 28),
            const SizedBox(width: 10),
            Expanded(child: Text(provider.language == 'es' ? 'Sin Conexión' : 'No Connection')),
          ],
        ),
        content: Text(
          provider.language == 'es' 
          ? 'No se puede conectar con Rutic. Por favor verifica tu internet.' 
          : 'Cannot connect to Rutic. Please check your internet.',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }

  void _showSettingsModal(BuildContext context, AppProvider provider) {
    final isDark = provider.isDarkMode;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E2C) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4, 
                  decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                provider.language == 'es' ? 'Configuración' : 'Settings',
                style: GoogleFonts.poppins(
                  fontSize: 20, 
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87
                ),
              ),
              const SizedBox(height: 24),
              
              // Dark Mode Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    provider.language == 'es' ? 'Modo Oscuro' : 'Dark Mode',
                    style: GoogleFonts.poppins(fontSize: 16, color: isDark ? Colors.white : Colors.black87),
                  ),
                  Switch(
                    value: isDark,
                    onChanged: (value) {
                      provider.toggleDarkMode();
                      // Provider updates listeners, so the modal will rebuild if we used Consumer, 
                      // but since we passed 'provider' context, we might need to rely on the parent rebuild.
                      // For a quick fix to visualize change immediately in modal:
                      Navigator.pop(context);
                      _showSettingsModal(context, provider); 
                    },
                    activeColor: const Color(0xFF6A5ACD),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Theme Selector
              Text(
                provider.language == 'es' ? 'Tema de Color' : 'Color Theme',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _ThemeOption(
                      color: const Color(0xFF6495ED), 
                      name: 'Calm Blue',
                      isSelected: provider.currentThemeName == AnxietyReliefTheme.calmBlue,
                      onTap: () => provider.setTheme(AnxietyReliefTheme.calmBlue),
                    ),
                    _ThemeOption(
                      color: const Color(0xFF88D8B0), 
                      name: 'Meadow',
                      isSelected: provider.currentThemeName == AnxietyReliefTheme.meadowGreen,
                      onTap: () => provider.setTheme(AnxietyReliefTheme.meadowGreen),
                    ),
                    _ThemeOption(
                      color: const Color(0xFFB39BC8), 
                      name: 'Lavender',
                      isSelected: provider.currentThemeName == AnxietyReliefTheme.softLavander,
                      onTap: () => provider.setTheme(AnxietyReliefTheme.softLavander),
                    ),
                    _ThemeOption(
                      color: const Color(0xFFFFDAB9), 
                      name: 'Warm Sand',
                      isSelected: provider.currentThemeName == AnxietyReliefTheme.warmSand,
                      onTap: () => provider.setTheme(AnxietyReliefTheme.warmSand),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final Color color;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.color,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected ? Border.all(color: Colors.grey, width: 2) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                  )
                ]
              ),
              child: isSelected 
                ? const Icon(Icons.check, color: Colors.white) 
                : null,
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black54
              ),
            )
          ],
        ),
      ),
    );
  }
}


class _ThemeCard extends StatelessWidget {
  final String name;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeCard({required this.name, required this.color, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 100,
        height: 120,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(isSelected ? 1.0 : 0.8),
          borderRadius: BorderRadius.circular(24),
          border: isSelected ? Border.all(color: Colors.white, width: 4) : null,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4), 
              blurRadius: 12, 
              offset: const Offset(0, 6)
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected) 
              const Icon(Icons.check_circle, color: Colors.white, size: 32),
            if (!isSelected)
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle
                ),
              )
          ],
        ),
      ),
    );
  }
}
