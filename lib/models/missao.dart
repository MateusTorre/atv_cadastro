import 'package:cloud_firestore/cloud_firestore.dart';

class Missao {
  final String id;
  final String titulo;
  final int grau;
  final bool concluida;
  final String usuarioId;

  const Missao({
    required this.id,
    required this.titulo,
    required this.grau,
    required this.concluida,
    required this.usuarioId,
  });

  factory Missao.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Missao(
      id: doc.id,
      titulo: (data['titulo'] ?? '') as String,
      grau: (data['grau'] ?? 4) as int,
      concluida: (data['concluida'] ?? false) as bool,
      usuarioId: (data['usuarioId'] ?? '') as String,
    );
  }
}
