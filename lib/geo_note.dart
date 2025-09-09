class GeoNote {
  int? id;
  final String title;
  final String description;
  final double latitude;
  final double longitude;

  GeoNote(
      {this.id,
      required this.title,
      required this.description,
      required this.latitude,
      required this.longitude});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory GeoNote.fromMap(Map<String, dynamic> map) {
    return GeoNote(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      latitude: map['latitude'],
      longitude: map['longitude'],
    );
  }
}
