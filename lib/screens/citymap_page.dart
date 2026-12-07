import 'dart:async';
import 'dart:math';

import 'package:albedo/domain/city.dart';
import 'package:albedo/services/location_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class CityMapPage extends StatefulWidget {
  final City city;

  const CityMapPage({super.key, required this.city});

  @override
  State<CityMapPage> createState() => _CityMapPageState();
}

class _CityMapPageState extends State<CityMapPage> {
  final Completer<GoogleMapController> _controller =
  Completer<GoogleMapController>();

  late final LatLng cityLocation;
  late final Future<Position?> futureMyPosition;

  @override
  void initState() {
    super.initState();
    cityLocation = LatLng(widget.city.latitude, widget.city.longitude);

    // Pede a localização do usuário uma única vez, ao abrir a tela.
    // Quando chegar, aproxima a câmera para aparecerem os dois marcadores.
    futureMyPosition = LocationService().getCurrentPosition().then((position) {
      if (position != null) _showBothMarkers(position);
      return position;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.city.name} - ${widget.city.state}',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      body: FutureBuilder<Position?>(
        future: futureMyPosition,
        builder: (context, snapshot) {
          final Position? myPosition = snapshot.data;

          return Stack(
            fit: StackFit.expand,
            children: [
              GoogleMap(
                mapType: MapType.normal,
                initialCameraPosition: CameraPosition(
                  target: cityLocation,
                  zoom: 10,
                ),
                markers: buildMarkers(myPosition),
                onMapCreated: (GoogleMapController controller) {
                  if (!_controller.isCompleted) _controller.complete(controller);
                },
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: buildInfoCard(snapshot, myPosition),
              ),
            ],
          );
        },
      ),
    );
  }

  // Distância em km, já formatada (ex.: 1234,5)
  String distanceText(Position myPosition) {
    double distanceInKm = LocationService().distanceInKm(
      myPosition.latitude,
      myPosition.longitude,
      cityLocation.latitude,
      cityLocation.longitude,
    );

    return distanceInKm.toStringAsFixed(1).replaceAll('.', ',');
  }

  Set<Marker> buildMarkers(Position? myPosition) {
    // A distância só existe se conseguimos a localização do usuário
    final String? distance = myPosition == null
        ? null
        : distanceText(myPosition);

    return {
      Marker(
        markerId: MarkerId('city'),
        position: cityLocation,
        infoWindow: InfoWindow(
          title: '${widget.city.name} - ${widget.city.state}',
          snippet: distance != null
              ? 'Distância de você: $distance km'
              : '${widget.city.degrees}°C · ${widget.city.condition}',
        ),
      ),
      if (myPosition != null && distance != null)
        Marker(
          markerId: MarkerId('me'),
          position: LatLng(myPosition.latitude, myPosition.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(
            title: 'Você está aqui!',
            snippet: 'Distância até ${widget.city.name}: $distance km',
          ),
        ),
    };
  }

  // Ajusta a câmera para o usuário e a cidade aparecerem ao mesmo tempo
  Future<void> _showBothMarkers(Position myPosition) async {
    try {
      final GoogleMapController controller = await _controller.future;
      if (!mounted) return;

      // Muito perto: não precisa ajustar a câmera
      double distanceInKm = LocationService().distanceInKm(
        myPosition.latitude,
        myPosition.longitude,
        cityLocation.latitude,
        cityLocation.longitude,
      );
      if (distanceInKm < 0.5) return;

      final bounds = LatLngBounds(
        southwest: LatLng(
          min(myPosition.latitude, cityLocation.latitude),
          min(myPosition.longitude, cityLocation.longitude),
        ),
        northeast: LatLng(
          max(myPosition.latitude, cityLocation.latitude),
          max(myPosition.longitude, cityLocation.longitude),
        ),
      );

      await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100));
    } catch (_) {
      // Se não der para ajustar, o mapa continua centralizado na cidade
    }
  }

  Widget buildInfoCard(AsyncSnapshot<Position?> snapshot, Position? myPosition) {
    String text;

    if (snapshot.connectionState == ConnectionState.waiting) {
      text = 'Obtendo sua localização...';
    } else if (myPosition == null) {
      text =
      'Ative a localização e dê permissão ao app para ver a distância até ${widget.city.name}.';
    } else {
      text =
      '${widget.city.name} fica a ${distanceText(myPosition)} km de você. '
          'Toque nos marcadores para ver os detalhes.';
    }

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.place_outlined),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
