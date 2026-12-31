import '../../../../core/network/api_service.dart';
import '../../domain/entities/event.dart';
import '../../domain/requests/create_event_request.dart';
import '../../domain/requests/update_event_request.dart';

abstract class EventRemoteDataSource {
  Future<List<Event>> getEvents();
  Future<Event> createEvent(CreateEventRequest request);
  Future<Event> updateEvent(String id, UpdateEventRequest request);
  Future<void> deleteEvent(String id);
}

class EventRemoteDataSourceImpl implements EventRemoteDataSource {
  final ApiService _api;

  EventRemoteDataSourceImpl(this._api);

  @override
  Future<List<Event>> getEvents() async {
    final response = await _api.get('/events');
    return [
      for (final json in response.data as List<dynamic>)
        Event.fromJson(json as Map<String, dynamic>),
    ];
  }

  @override
  Future<Event> createEvent(CreateEventRequest request) async {
    final response = await _api.post('/events', data: request.toJson());
    return Event.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Event> updateEvent(String id, UpdateEventRequest request) async {
    final response = await _api.put('/events/$id', data: request.toJson());
    return Event.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteEvent(String id) async {
    await _api.delete('/events/$id');
  }
}
