import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthController extends GetxController{
  final _api = Get.find<ApiService>();
  final box = GetStorage();

  final Rx<User?> user = Rx<User?>(null);

  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  bool get isLoggedIn => user.value != null;

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String username,
  }) async{
    isLoading.value =true;
    error.value = '';

    try{
      final res = await _api.register(email: email, password: password, name: name, username: username,);
      isLoading.value = false;

      if(res.statusCode == 201){
        return true;
      }else{
        error.value = res.body['detail'] ?? res.body['message'] ?? '회원가입 실패';
        return false;
      }
    }catch(e){
      isLoading.value = false;
      error.value = '네트워크 오류';
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async{
    isLoading.value = true;
    error.value = '';

    try{
      final userMap = await _api.login(email: email, password: password);

      isLoading.value = false; 

      if (userMap != null) {
        user.value = User.fromJson(userMap);
        return true;
      } else{
        error.value = "유저 정보가 없습니다.";
        return false;
      }
    } catch (e, s) {
      isLoading.value = false;
      print('LOGIN ERROR: $e');
      print(s);
      error.value = e.toString(); // 일단 진짜 원인 보이게
      return false;
    }
  }

  void logout(){
    box.remove('token');
    user.value = null;
    _api.clearToken();
    Get.offAllNamed('/ogin');
  }

  // 서버에서 최신 프로필 정보 가져오기
  Future<void> loadProfile() async {
  try {
    final data = await _api.getMyProfile();
    if (data != null) {
      user.value = User.fromJson(data);
    }
  } catch (e) {
    Get.snackbar('오류', '프로필을 불러올 수 없습니다');
  }
  }
}