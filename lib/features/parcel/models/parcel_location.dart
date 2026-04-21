import 'package:hive/hive.dart';

class ParcelLocation {
  final double lat;
  final double lng;
  final String name;

  const ParcelLocation({
    required this.lat,
    required this.lng,
    required this.name,
  });
}

class ParcelRouteData {
  final ParcelLocation pickup;
  final ParcelLocation dropoff;
  final int vehicleIndex;

  const ParcelRouteData({
    required this.pickup,
    required this.dropoff,
    this.vehicleIndex = 0,
  });
}

class ParcelLocationAdapter extends TypeAdapter<ParcelLocation> {
  @override
  final int typeId = 0;

  @override
  ParcelLocation read(BinaryReader reader) => ParcelLocation(
        lat: reader.readDouble(),
        lng: reader.readDouble(),
        name: reader.readString(),
      );

  @override
  void write(BinaryWriter writer, ParcelLocation obj) {
    writer.writeDouble(obj.lat);
    writer.writeDouble(obj.lng);
    writer.writeString(obj.name);
  }
}
