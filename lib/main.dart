import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

void main() {
  runApp(MyApp());
}


class DatabaseHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  static Future<Database> initDb() async {
    String path = join(await getDatabasesPath(), 'users.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          age INTEGER
        )
        ''');
      },
    );
  }

  static Future<int> insertData(Map<String, dynamic> data) async {
    final dbClient = await db;
    return await dbClient.insert('users', data);
  }

  static Future<List<Map<String, dynamic>>> getData() async {
    final dbClient = await db;
    return await dbClient.query('users');
  }

  static Future<int> updateData(int id, Map<String, dynamic> data) async {
    final dbClient = await db;
    return await dbClient.update(
      'users',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> deleteData(int id) async {
    final dbClient = await db;
    return await dbClient.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}


class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}


class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> data = [];

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reloadData();
  }

  void _reloadData() async {
    final result = await DatabaseHelper.getData();
    setState(() {
      data = result;
    });
  }

  void _save(int? id) async {
    final newData = {
      "name": _nameCtrl.text,
      "age": int.parse(_ageCtrl.text),
    };

    if (id == null) {
      await DatabaseHelper.insertData(newData);
    } else {
      await DatabaseHelper.updateData(id, newData);
    }

    _reloadData();
  }

  void _showForm(BuildContext context, {int? id}) {
    if (id != null) {
      final existing = data.firstWhere((e) => e["id"] == id);
      _nameCtrl.text = existing["name"];
      _ageCtrl.text = existing["age"].toString();
    } else {
      _nameCtrl.clear();
      _ageCtrl.clear();
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(id == null ? "Add" : "Edit"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: _ageCtrl,
                decoration: InputDecoration(labelText: "Age"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                _save(id);

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _delete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Delete"),
          content: Text("Are you sure?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                await DatabaseHelper.deleteData(id);

                if (context.mounted) {
                  Navigator.pop(context);
                }

                _reloadData();
              },
              child: Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("SQLite App")),
      body: ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          final item = data[index];

          return ListTile(
            title: Text(item["name"]),
            subtitle: Text("Age: ${item["age"]}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => _showForm(context, id: item["id"]),
                ),
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () => _delete(context, item["id"]),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        child: Icon(Icons.add),
      ),
    );
  }
}