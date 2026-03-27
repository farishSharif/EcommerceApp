import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:e_commerce_app_supabase/core/models/user_models.dart';
import 'package:e_commerce_app_supabase/core/sensitive_data.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

part 'authentication_state.dart';

class AuthenticationCubit extends Cubit<AuthenticationState> {
  AuthenticationCubit() : super(AuthenticationInitial());

  // Get the global Supabase client initialized in Supabase.initialize()
  SupabaseClient client = Supabase.instance.client;

  //Login
  Future<void> login({required String email, required String password}) async {
    emit(LoginLoading());
    try {
      await client.auth.signInWithPassword(password: password, email: email);
      await getUserData();
      emit(LoginSuccess());
    } on AuthException catch (e) {
      log(e.toString());
      emit(LoginFailure(e.message));
    } catch (e) {
      log(e.toString());
      emit(LoginFailure(e.toString()));
    }
  }

  //Signup
  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    emit(SignUpLoading());
    try {
      await client.auth.signUp(password: password, email: email);
      await upsertUserData(firstName: firstName, email: email, lastName: lastName);
      await getUserData();
      emit(SignUpSuccess());
    } on AuthException catch (e) {
      log(e.toString());
      emit(SignUpFailure(e.message));
    } catch (e) {
      log(e.toString());
      emit(SignUpFailure(e.toString()));
    }
  }

  //login google
  GoogleSignInAccount? googleUser;
  Future<AuthResponse> googleSignIn() async {
    emit(GoogleSignInLoading());
    const webClientId = googleWebClientId;
    final GoogleSignIn googleSignIn = GoogleSignIn(serverClientId: webClientId);
    googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      return AuthResponse();
    }
    final googleAuth = await googleUser!.authentication;
    final accessToken = googleAuth.accessToken;
    final idToken = googleAuth.idToken;

    if (accessToken == null || idToken == null) {
      emit(GoogleSignInFailure('No Access Token and ID Token found.'));
      return AuthResponse();
    }

    AuthResponse response = await client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
    await upsertUserData(
      firstName: googleUser!.displayName ?? '',
      email: googleUser!.email,
      lastName: '',
    );
    await getUserData();
    emit(GoogleSignInSuccess());
    return response;
  }

  //logout
  Future<void> signOut() async {
    emit(LogoutLoading());
    try {
      await client.auth.signOut();
      emit(LogoutSuccess());
    } catch (e) {
      emit(LogoutFailure(e.toString()));
    }
  }

  //forgot password
  Future<void> resetPassword({required String email}) async {
    emit(PasswordResetLoading());
    try {
      await client.auth.resetPasswordForEmail(email);
      emit(PasswordResetSuccess());
    } catch (e) {
      //  log(e.toString());
      emit(PasswordResetFailure(e.toString()));
    }
  }

  //user data
  Future<void> upsertUserData({
    required String firstName,
    required String email,
    required String lastName,
  }) async {
    emit(UserDataLoading());
    try {
      await client.from('users').upsert({
        "id": client.auth.currentUser!.id,
        "firstName": firstName,
        "email": email,
        "lastName": lastName,
        "role": "user",
        "is_blocked": false,
      });
      emit(UserDataSuccess());
    } catch (e) {
      emit(UserDataFailure());
    }
  }

  //get User Data
  UserDataModel? userDataModel;
  Future<void> getUserData() async {
    emit(GetUserDataLoading());
    try {
      final data = await client
          .from('users')
          .select()
          .eq("id", client.auth.currentUser!.id);
      userDataModel = UserDataModel.fromJson(data[0]);
      emit(GetUserDataSuccess());
    } catch (e) {
      log(e.toString());
      emit(GetUserDataFailure());
    }
  }
}
