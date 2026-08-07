import 'models/trip.dart';

class TripStorage {
  static final TripStorage _instance = TripStorage._internal();
  final List<Trip> _trips = [];

  factory TripStorage() => _instance;

  TripStorage._internal();

  List<Trip> get trips => _trips;

  void addTrip(Trip trip) {
    _trips.add(trip);
  }
}
