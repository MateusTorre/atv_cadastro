import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Retorna null se o usuário cancelar o login.
  Future<UserCredential?> entrarComGoogle() async {
    if (kIsWeb) {
      return _auth.signInWithPopup(GoogleAuthProvider());
    }

    final conta = await _googleSignIn.signIn();
    if (conta == null) return null;

    final autenticacao = await conta.authentication;
    final credencial = GoogleAuthProvider.credential(
      accessToken: autenticacao.accessToken,
      idToken: autenticacao.idToken,
    );
    return _auth.signInWithCredential(credencial);
  }

  Future<void> sair() async {
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
    await _auth.signOut();
  }
}
