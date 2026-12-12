import 'package:flutter_test/flutter_test.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/helpers/json_reader.dart';

void main() {
  test('avatar: калиди холӣ калидҳои дигарро намепӯшонад', () {
    expect(
      JsonReader.avatar({'userImage': '', 'userAvatar': 'a.jpg'}),
      'a.jpg',
    );
    expect(JsonReader.avatar({'userImage': null, 'userPhoto': 'p.png'}), 'p.png');
    expect(JsonReader.avatar({'UserImage': 'u.jpg'}), 'u.jpg');
  });

  test('avatar: номи дигар ва объекти дохилӣ', () {
    expect(JsonReader.avatar({'ownerImage': 'o.jpg'}), 'o.jpg');
    expect(
      JsonReader.avatar({
        'user': {'userPhoto': 'n.jpg'},
      }),
      'n.jpg',
    );
    expect(JsonReader.avatar({'userName': 'x', 'images': ['m.jpg']}), '');
    expect(JsonReader.avatar({'userImage': 'null'}), '');
  });

  test('суроғаи расм: бо папка ва бо backslash', () {
    final urls = ApiConfig.mediaCandidates(r'images\a.jpg');
    expect(urls.first, '${ApiConfig.baseUrl}/images/a.jpg');
    expect(ApiConfig.mediaCandidates('b.jpg').first, contains('/b.jpg'));
  });
}
