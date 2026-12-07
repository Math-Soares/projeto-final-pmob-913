import 'package:albedo/domain/city.dart';
import 'package:albedo/screens/citymap_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:albedo/widget/info_card_citydetails.dart';

class CityDetailsPage extends StatefulWidget {
  final City city;

  const CityDetailsPage({super.key, required this.city});

  @override
  State<CityDetailsPage> createState() => _CityDetailsPageState();
}

class _CityDetailsPageState extends State<CityDetailsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // SingleChildScrollView: com o botão novo o conteúdo pode passar da tela
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Row(
                  children: [
                    Icon(Icons.arrow_back, size: 16),
                    SizedBox(width: 4),
                    Text('Voltar'),
                  ],
                ),
              ),
              SizedBox(height: 12),

              Text(
                '${widget.city.name} - ${widget.city.state}',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 20),

              Center(
                child: Column(
                  children: [
                    Icon(Icons.cloud, size: 60),
                    SizedBox(height: 8),
                    Text(
                      '${widget.city.degrees}°C',
                      style: GoogleFonts.inter(
                        fontSize: 56,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${widget.city.condition} · Max ${widget.city.max}°  Min ${widget.city.min}°',
                      style: GoogleFonts.inter(fontSize: 13),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),

              /*
              Text(
                'Por hora',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: 10),
              SizedBox(
                height: 70,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    HourCardCitydetails(
                      hour: '9h',
                      temp: '26°',
                      selected: false,
                    ),
                    HourCardCitydetails(
                      hour: '10h',
                      temp: '29°',
                      selected: false,
                    ),
                    HourCardCitydetails(
                      hour: '12h',
                      temp: '32°',
                      selected: true,
                    ),
                    HourCardCitydetails(
                      hour: '13h',
                      temp: '31°',
                      selected: false,
                    ),
                    HourCardCitydetails(
                      hour: '14h',
                      temp: '28°',
                      selected: false,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              */
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2,
                children: [
                  InfoCardCitydetails(
                    label: 'Sensação',
                    value: '${widget.city.feelsLike}°C',
                  ),
                  InfoCardCitydetails(label: 'Índice UV', value: widget.city.uvTexto),
                  InfoCardCitydetails(
                    label: 'Pressão',
                    value: '${widget.city.pressure}hPa',
                  ),
                  InfoCardCitydetails(
                    label: 'Visib.',
                    value: '${widget.city.visibility} km',
                  ),
                  InfoCardCitydetails(
                    label: 'Umidade',
                    value: '${widget.city.humidity}%',
                  ),
                  InfoCardCitydetails(
                    label: 'Vento',
                    value: '${widget.city.wind} km/h',
                  ),
                ],
              ),

              if (widget.city.hasCoordinates) ...[
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CityMapPage(city: widget.city),
                        ),
                      );
                    },
                    icon: Icon(Icons.map_outlined),
                    label: Text('Ver no mapa', style: GoogleFonts.inter()),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
