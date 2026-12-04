import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

// 공개 값만 둔다. client secret이나 토큰은 넣지 않는다.
const String googleClientId =
    '927038913601-q6m5tt66t0v02u7mvtupu71hg4ql6tlt.apps.googleusercontent.com';
const String driveScope = 'https://www.googleapis.com/auth/drive.file';

/// Google Identity Services 토큰 팝업을 띄워 액세스 토큰을 받는다.
/// 버튼 클릭 같은 사용자 동작 안에서 호출해야 팝업이 막히지 않는다.
Future<String> requestAccessToken() {
  final completer = Completer<String>();

  final google = globalContext['google'] as JSObject?;
  final oauth2 = (google?['accounts'] as JSObject?)?['oauth2'] as JSObject?;
  if (oauth2 == null) {
    return Future.error('Google 로그인 스크립트를 아직 불러오지 못했습니다. 잠시 후 다시 눌러 주세요.');
  }

  final config = JSObject();
  config['client_id'] = googleClientId.toJS;
  config['scope'] = driveScope.toJS;
  config['callback'] = ((JSObject response) {
    final error = response['error'] as JSString?;
    if (error != null) {
      completer.completeError('로그인 실패: ${error.toDart}');
      return;
    }
    final token = response['access_token'] as JSString?;
    if (token == null) {
      completer.completeError('로그인 응답에 토큰이 없습니다.');
      return;
    }
    completer.complete(token.toDart);
  }).toJS;
  config['error_callback'] = ((JSObject error) {
    final type = error['type'] as JSString?;
    completer.completeError('로그인 창 오류: ${type?.toDart ?? '알 수 없음'}');
  }).toJS;

  final client = oauth2.callMethod<JSObject>('initTokenClient'.toJS, config);
  client.callMethod<JSAny?>('requestAccessToken'.toJS);
  return completer.future;
}
