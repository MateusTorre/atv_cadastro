import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/missao.dart';
import '../services/auth_service.dart';
import '../services/missao_service.dart';

class CentralJujutsuScreen extends StatefulWidget {
  const CentralJujutsuScreen({super.key});

  @override
  State<CentralJujutsuScreen> createState() => _CentralJujutsuScreenState();
}

class _CentralJujutsuScreenState extends State<CentralJujutsuScreen> {
  final _missoes = MissaoService();
  final _auth = AuthService();

  Future<void> _executar(Future<void> Function() acao) async {
    try {
      await acao();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e')),
      );
    }
  }

  Future<void> _novaMissao() async {
    final resultado = await showDialog<({String titulo, int grau})>(
      context: context,
      builder: (_) => const _NovaMissaoDialog(),
    );
    if (resultado == null) return;
    await _executar(
      () => _missoes.cadastrar(titulo: resultado.titulo, grau: resultado.grau),
    );
  }

  Future<void> _confirmarExclusao(Missao m) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir missão'),
        content: Text('Deseja excluir "${m.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou == true) {
      await _executar(() => _missoes.excluir(m.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Central Jujutsu'),
        actions: [
          IconButton(
            tooltip: 'Sair da conta',
            icon: const Icon(Icons.logout),
            onPressed: () => _executar(_auth.sair),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _novaMissao,
        icon: const Icon(Icons.add),
        label: const Text('Nova missão'),
      ),
      body: Column(
        children: [
          _CabecalhoUsuario(user: user),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<List<Missao>>(
              stream: _missoes.listar(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Erro ao carregar missões:\n${snapshot.error}'),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final lista = snapshot.data!;
                if (lista.isEmpty) {
                  return const Center(child: Text('Nenhuma missão cadastrada.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: lista.length,
                  itemBuilder: (_, i) => _MissaoTile(
                    missao: lista[i],
                    onAlternar: (v) => _executar(
                      () => _missoes.alterarConclusao(lista[i].id, v),
                    ),
                    onExcluir: () => _confirmarExclusao(lista[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CabecalhoUsuario extends StatelessWidget {
  final User user;
  const _CabecalhoUsuario({required this.user});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundImage:
                user.photoURL != null ? NetworkImage(user.photoURL!) : null,
            child: user.photoURL == null
                ? const Icon(Icons.person, size: 44)
                : null,
          ),
          const SizedBox(height: 12),
          const Text('Bem-vindo,'),
          Text(
            user.displayName ?? 'Feiticeiro',
            style: tema.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(user.email ?? '', style: tema.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _MissaoTile extends StatelessWidget {
  final Missao missao;
  final ValueChanged<bool> onAlternar;
  final VoidCallback onExcluir;

  const _MissaoTile({
    required this.missao,
    required this.onAlternar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(
        value: missao.concluida,
        onChanged: (v) => onAlternar(v ?? false),
      ),
      title: Text(
        missao.titulo,
        style: TextStyle(
          decoration: missao.concluida ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(
        'Grau ${missao.grau} • ${missao.concluida ? "Concluída" : "Pendente"}',
      ),
      trailing: IconButton(
        tooltip: 'Excluir',
        icon: const Icon(Icons.delete_outline),
        onPressed: onExcluir,
      ),
    );
  }
}

class _NovaMissaoDialog extends StatefulWidget {
  const _NovaMissaoDialog();

  @override
  State<_NovaMissaoDialog> createState() => _NovaMissaoDialogState();
}

class _NovaMissaoDialogState extends State<_NovaMissaoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  int _grau = 4;

  @override
  void dispose() {
    _tituloCtrl.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (titulo: _tituloCtrl.text.trim(), grau: _grau));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova missão'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _tituloCtrl,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Título'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o título' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _grau, // ignore: deprecated_member_use
              decoration: const InputDecoration(labelText: 'Grau'),
              items: [
                for (final g in [0, 1, 2, 3, 4])
                  DropdownMenuItem(value: g, child: Text('Grau $g')),
              ],
              onChanged: (v) => setState(() => _grau = v ?? _grau),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _salvar, child: const Text('Cadastrar')),
      ],
    );
  }
}
