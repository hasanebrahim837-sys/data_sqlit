import 'package:flutter/material.dart';

// [2] Model definition
class UserModel {
  int? id;
  String nama;
  int umur;

  UserModel({
    this.id,
    required this.nama,
    required this.umur,
  });
}

void main() {
  runApp(const MaterialApp(
    home: ListUserDataPage(),
  ));
}

class ListUserDataPage extends StatefulWidget {
  const ListUserDataPage({super.key});

  @override
  State<ListUserDataPage> createState() => _ListUserDataPageState();
}

class _ListUserDataPageState extends State<ListUserDataPage> {
  // [2, 3] Initial data list
  List<UserModel> userList = [
    UserModel(id: 1, nama: "User 1", umur: 10),
    UserModel(id: 2, nama: "User 2", umur: 20),
    UserModel(id: 3, nama: "User 3", umur: 30),
    UserModel(id: 4, nama: "User 4", umur: 40),
  ];

  // [4, 5] Controllers
  final nameController = TextEditingController();
  final umurController = TextEditingController();

  // [5-7] Save function (add / update)
  void _handleSave(int? id) {
    String name = nameController.text;
    int age = int.tryParse(umurController.text) ?? 0;

    setState(() {
      if (id == null || id == 0) {
        // Add new user
        int nextId = userList.length + 1;
        userList.add(
          UserModel(id: nextId, nama: name, umur: age),
        );
      } else {
        // Update existing user
        var user =
            userList.firstWhere((element) => element.id == id);
        user.nama = name;
        user.umur = age;
      }
    });

    Navigator.pop(context);
  }

  // [9-11] Delete function
  void _delete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Confirmation"),
        content: const Text("Are you sure you want to delete this data?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                userList.removeWhere(
                    (element) => element.id == id);
              });
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  // [12-14] Show form (add / edit)
  void _showForm(int? id) {
    if (id != null && id != 0) {
      // Fill data for editing
      var user =
          userList.firstWhere((element) => element.id == id);
      nameController.text = user.nama;
      umurController.text = user.umur.toString();
    } else {
      // Clear fields for adding
      nameController.clear();
      umurController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom:
              MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration:
                  const InputDecoration(hintText: "Name"),
            ),
            TextField(
              controller: umurController,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(hintText: "Age"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _handleSave(id),
              child: Text(
                id == null || id == 0
                    ? "Add"
                    : "Update",
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User List"),
      ),
      body: ListView.builder(
        itemCount: userList.length,
        itemBuilder: (context, index) {
          final user = userList[index];

          return ListTile(
            title: Text(user.nama),
            subtitle: Text("${user.umur} years"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showForm(user.id),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _delete(user.id!),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}