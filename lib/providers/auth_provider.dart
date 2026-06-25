import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/user_model.dart';
import '../data/services/auth_service.dart';

// 1. Membuat Blueprint/State untuk Status Autentikasi
class AuthState {
  final bool isLoading;
  final String? errorMessage;
  final UserModel? user; // Menyimpan data user & token jika sukses login
  final bool isRegisterSuccess; // Menandai jika registrasi berhasil

  AuthState({
    this.isLoading = false,
    this.errorMessage,
    this.user,
    this.isRegisterSuccess = false,
  });

  // Fungsi pembantu untuk memperbarui status state tanpa merusak data lainnya
  AuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    UserModel? user,
    bool? isRegisterSuccess,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage, // Jika diisi null, maka error akan hilang
      user: user ?? this.user,
      isRegisterSuccess: isRegisterSuccess ?? this.isRegisterSuccess,
    );
  }
}

// 2. Membuat Notifier untuk mengontrol Logika Bisnis Auth (Login & Register)
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(AuthState());

  // Logika Aksi Login
  Future<void> loginUser(String identifier, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final userModel = await _authService.login(identifier, password);
      if (userModel != null) {
        state = AuthState(user: userModel);
      }
    } catch (error) {
      state = AuthState(errorMessage: error.toString());
    }
  }

  // Logika Aksi Register
  Future<void> registerUser({
    required String
        name, // kita sekalian ubah ke 'name' agar sinkron ke backend
    required String email,
    required String password,
    required String gender,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final success =
          await _authService.register(name, email, password, gender);
      if (success) {
        state = AuthState(isRegisterSuccess: true);
      }
    } catch (error) {
      state = AuthState(errorMessage: error.toString());
    }
  }

  // Reset status registrasi atau error agar tidak memicu snackbar berulang kali di UI
  void resetState() {
    state = state.copyWith(isRegisterSuccess: false, errorMessage: null);
  }

  // Logika Logout
  void logout() {
    state = AuthState(); // Mengembalikan ke state kosong awal
  }
}

// 3. Membuat Provider Global agar bisa di-read/watch oleh halaman UI kamu
final authServiceProvider = Provider((ref) => AuthService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});
