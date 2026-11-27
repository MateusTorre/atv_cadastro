import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/missao.dart';

class MissaoService {
  final CollectionReference<Map<String, dynamic>> _colecao =
      FirebaseFirestore.instance.collection('missoes');

  /// Somente as missões do usuário autenticado (filtro por usuarioId).
  Stream<List<Missao>> listar() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _colecao.where('usuarioId', isEqualTo: uid).snapshots().map((snap) {
      final missoes = snap.docs.map(Missao.fromDoc).toList();
      // Ordena no cliente para não exigir índice composto no Firestore.
      missoes.sort((a, b) {
        if (a.concluida != b.concluida) return a.concluida ? 1 : -1;
        return a.grau.compareTo(b.grau); // grau 0 (mais perigoso) primeiro
      });
      return missoes;
    });
  }

  Future<void> cadastrar({required String titulo, required int grau}) {
    return _colecao.add({
      'titulo': titulo,
      'grau': grau,
      'concluida': false,
      'usuarioId': FirebaseAuth.instance.currentUser!.uid,
    });
  }

  Future<void> alterarConclusao(String id, bool concluida) {
    return _colecao.doc(id).update({'concluida': concluida});
  }

  Future<void> excluir(String id) {
    return _colecao.doc(id).delete();
  }
}
