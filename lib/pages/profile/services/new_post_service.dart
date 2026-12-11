import 'package:team3/pages/profile/models/location_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/helpers/json_reader.dart';

class NewPostService {
  final ApiClient _api = ApiClient.instance;

  /// POST /Post/add-post — form-data: Title, Content, Images (ҳатмӣ, якчанд файл).
  /// Ҳар файл бояд `field: 'Images'` дошта бошад.
  Future<void> addPost({
    required List<ApiFile> images,
    String? title,
    String? content,
  }) => _api.multipart(
    'POST',
    '/Post/add-post',
    fields: {'Title': title, 'Content': content},
    files: images,
  );

  /// GET /Location/get-Locations (L-и калон!)
  Future<List<LocationModel>> getLocations({String? city}) async {
    final data = await _api.get(
      '/Location/get-Locations',
      query: {'City': city, 'PageSize': 50},
    );
    return JsonReader.list(data).map(LocationModel.fromJson).toList();
  }

  /// POST /Location/add-Location — JSON { city, state, zipCode, country }
  Future<void> addLocation(LocationModel location) => _api.post(
    '/Location/add-Location',
    body: {
      'city': location.city,
      'state': location.state,
      'zipCode': location.zipCode,
      'country': location.country,
    },
  );

  // Location: get-Location-by-id, update-Location, delete-Location — агар лозим шавад, ҳамин ҷо илова кунед.
}
