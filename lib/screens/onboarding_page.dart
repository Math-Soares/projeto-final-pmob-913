import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../api/city_api.dart';
import '../db/shared_prefs.dart';
import '../services/location_service.dart';
import 'main_aux.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final SharedPrefs _prefs = SharedPrefs();
  bool _loading = false;

  Future<void> _allowLocation() async {
    setState(() => _loading = true);

    try {
      final position = await LocationService().getCurrentPosition();

      if (position == null) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível acessar o GPS. Você pode inserir a cidade manualmente.',
            ),
          ),
        );
        return;
      }

      final cityName = await CityApi().getCityNameByCoordinates(
        position.latitude,
        position.longitude,
      );

      if (cityName == null) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível identificar sua cidade. Insira manualmente.',
            ),
          ),
        );
        return;
      }

      await _prefs.setCurrentCity(cityName);
      await _goToMain();
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _enterManually() async {
    setState(() => _loading = true);
    try {
      // Índice 5 corresponde à aba de Configurações no MainAux
      await _goToMain(initialIndex: 5);
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _goToMain({int initialIndex = 0}) async {
    await _prefs.setOnBoardSeen(true);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => MainAux(initialIndex: initialIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            children: [
              Center(
                child: Card(
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: const Padding(
                    padding: EdgeInsets.all(20),
                    child: Icon(
                      Icons.location_on_outlined,
                      size: 50,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Usar sua localização?',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Permita o acesso para receber previsões automáticas da sua cidade em tempo real.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _loading ? null : _allowLocation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Permitir Localização',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _loading ? null : _enterManually,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.onSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                    horizontal: 16,
                  ),
                ),
                child: Text(
                  'Inserir cidade manualmente',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
