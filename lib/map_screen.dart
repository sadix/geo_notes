import 'package:flutter/material.dart';
//import 'package:google_maps_flutter/google_maps_flutter.dart';
//import 'package:google_maps_flutter_web/google_maps_flutter_web.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'geo_note.dart';
import 'db_helper.dart';

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  //GoogleMapController? mapController;
  LatLng _initialPosition = LatLng(14.6928, -17.4467); // Dakar
  List<GeoNote> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  void loadNotes() async {
    final loadedNotes = await DBHelper.getNotes();
    setState(() {
      notes = loadedNotes;
    });
  }

  void _onMapTapped(TapPosition tp, LatLng latLng) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('New Geo-Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: 'Title')),
            TextField(
                controller: descController,
                decoration: InputDecoration(labelText: 'Description')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(), child: Text('Cancel')),
          TextButton(
            onPressed: () async {
              final note = GeoNote(
                title: titleController.text,
                description: descController.text,
                latitude: latLng.latitude,
                longitude: latLng.longitude,
              );
              await DBHelper.insertNote(note);
              loadNotes();
              Navigator.of(ctx).pop();
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final markers = notes
        .map(
          (note) => Marker(
              key: Key(note.id.toString()),
              point: LatLng(note.latitude, note.longitude),
              child: GestureDetector(
                onLongPress: () {
                  showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                            title: Text(note.title),
                            content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(note.description),
                                ]),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(),
                                  child: Text('Close')),
                              TextButton(
                                onPressed: () async {
                                  await DBHelper.deleteNote(note.id);
                                  loadNotes();
                                  Navigator.of(ctx).pop();
                                },
                                child: Text('Delete'),
                              ),
                            ],
                          ));
                },
                child: const Icon(
                  Icons.location_pin,
                  color: Colors.blue,
                  size: 36.0,
                ),
              )),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Geo-Notes Map")),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: _initialPosition, // Center the map over London
          initialZoom: 12,
          onTap: _onMapTapped,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.geo_notes',
            // + many other options
          ),
          MarkerLayer(
            markers: markers,
          ),
        ],
      ),
      /*GoogleMap(
        initialCameraPosition:
            CameraPosition(target: _initialPosition, zoom: 12),
        onMapCreated: (controller) => mapController = controller,
        onTap: _onMapTapped,
        markers: markers,
      ),*/
    );
  }
}
