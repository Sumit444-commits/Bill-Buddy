import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/groups_provider.dart';
import '../models/group.dart';
import '../models/member.dart';
import '../utils/validators.dart';

class AddGroupScreen extends StatefulWidget {
  const AddGroupScreen({super.key});

  @override
  State<AddGroupScreen> createState() => _AddGroupScreenState();
}

class _AddGroupScreenState extends State<AddGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _memberNameController = TextEditingController();
  final _memberContactController = TextEditingController();

  final List<Map<String, String>> _members = [];

  void _addMember() {
    if (_memberNameController.text.trim().isEmpty) return;

    setState(() {
      _members.add({
        'name': _memberNameController.text.trim(),
        'contact': _memberContactController.text.trim(),
      });
      _memberNameController.clear();
      _memberContactController.clear();
    });
  }

  void _removeMember(int index) {
    setState(() {
      _members.removeAt(index);
    });
  }

  Future<void> _saveGroup() async {
    if (!_formKey.currentState!.validate()) return;
    if (_members.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least 2 members')),
      );
      return;
    }

    final groupsProvider = Provider.of<GroupsProvider>(context, listen: false);
    const uuid = Uuid();

    try {
      // Create group
      final group = Group(
        id: uuid.v4(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        memberIds: [],
        expenseIds: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create members
      final members = _members.map((memberData) {
        return Member(
          id: uuid.v4(),
          groupId: group.id,
          name: memberData['name']!,
          contact: memberData['contact']!.isEmpty ? null : memberData['contact'],
        );
      }).toList();

      // Add group and members
      await groupsProvider.createGroup(group);
      for (final member in members) {
        await groupsProvider.addMember(member);
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating group: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Group'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveGroup,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Group Name *',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.validateNotEmpty,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              const Text(
                'Members *',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Add at least 2 members to split expenses'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _memberNameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _memberContactController,
                      decoration: const InputDecoration(
                        labelText: 'Contact (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addMember,
                    style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ..._members.asMap().entries.map((entry) {
                final index = entry.key;
                final member = entry.value;
                return ListTile(
                  leading: CircleAvatar(
                    child: Text(member['name']![0].toUpperCase()),
                  ),
                  title: Text(member['name']!),
                  subtitle: member['contact']!.isEmpty 
                      ? null 
                      : Text(member['contact']!),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove, color: Colors.red),
                    onPressed: () => _removeMember(index),
                  ),
                );
              }),
              if (_members.length < 2) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Please add at least 2 members to create a group',
                    style: TextStyle(color: Colors.amber),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _memberNameController.dispose();
    _memberContactController.dispose();
    super.dispose();
  }
}