import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/data_provider.dart';

class ManageUsersScreen extends StatelessWidget {
  const ManageUsersScreen({Key? key}) : super(key: key);

  void _showUserForm(BuildContext context, {User? existingUser}) {
    showDialog(
      context: context,
      builder: (ctx) => _UserFormDialog(existingUser: existingUser),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerenciar Usuários'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showUserForm(context),
            tooltip: 'Adicionar Usuário',
          ),
        ],
      ),
      body: Consumer<DataProvider>(
        builder: (context, dataProvider, child) {
          final users = dataProvider.users;
          if (users.isEmpty) {
            return const Center(child: Text("Nenhum usuário cadastrado."));
          }
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                child: ListTile(
                  title: Text(user.email, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    "Tipo: ${user.userType} - Turma: ${user.turma.isEmpty ? 'N/A' : user.turma}", 
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue.shade700),
                        onPressed: () => _showUserForm(context, existingUser: user),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Confirmar Exclusão'),
                                  content: Text('Deseja realmente excluir o usuário ${user.email}?'),
                                  actions: [
                                    TextButton(child: const Text('Cancelar'), onPressed: () => Navigator.of(ctx).pop(false)),
                                    TextButton(
                                      child: const Text('Excluir', style: TextStyle(color: Colors.red)),
                                      onPressed: () => Navigator.of(ctx).pop(true),
                                    ),
                                  ],
                                ),
                              ) ?? false;
                          if (confirm) await Provider.of<DataProvider>(context, listen: false).deleteUser(user.email);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _UserFormDialog extends StatefulWidget {
  final User? existingUser;
  const _UserFormDialog({this.existingUser});

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _email;
  late String _password;
  late String _turma;
  String _userType = 'common';
  bool get _isEditing => widget.existingUser != null;

  @override
  void initState() {
    super.initState();
    _email = widget.existingUser?.email ?? '';
    _password = widget.existingUser?.password ?? '';
    _turma = widget.existingUser?.turma ?? '';
    _userType = widget.existingUser?.userType ?? 'common';
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    
    _formKey.currentState!.save();
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    final newUser = User(
      email: _email, 
      password: _password, 
      userType: _userType, 
      turma: _userType == 'admin' ? '' : _turma
    );

    bool success = true;
    if (_isEditing) {
      await dataProvider.updateUser(widget.existingUser!.email, newUser);
    } else {
      success = await dataProvider.addUser(newUser);
    }
    
    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Este e-mail já está cadastrado.'), backgroundColor: Colors.red));
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Editar Usuário' : 'Adicionar Usuário'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _email,
                decoration: const InputDecoration(labelText: 'E-mail'),
                keyboardType: TextInputType.emailAddress,
                enabled: !_isEditing,
                validator: (value) => (value == null || !value.contains('@')) ? 'E-mail inválido' : null,
                onSaved: (value) => _email = value!,
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _password,
                decoration: const InputDecoration(labelText: 'Senha'),
                obscureText: true,
                validator: (value) => (value == null || value.length < 4) ? 'Senha muito curta' : null,
                onSaved: (value) => _password = value!,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _userType,
                decoration: const InputDecoration(labelText: 'Tipo de Usuário'),
                items: const [
                  DropdownMenuItem(value: 'common', child: Text('Comum')),
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                ],
                onChanged: (value) => setState(() => _userType = value!),
              ),
              if (_userType == 'common') ...[
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _turma,
                  decoration: const InputDecoration(labelText: 'Turma'),
                  validator: (value) => (_userType == 'common' && (value == null || value.isEmpty)) ? 'Turma é obrigatória' : null,
                  onSaved: (value) => _turma = value ?? '',
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        ElevatedButton(onPressed: _saveForm, child: Text(_isEditing ? 'Atualizar' : 'Salvar')),
      ],
    );
  }
}