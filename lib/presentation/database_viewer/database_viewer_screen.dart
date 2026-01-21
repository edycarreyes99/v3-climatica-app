import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
 
class DatabaseViewerScreen extends StatefulWidget {
  const DatabaseViewerScreen({super.key});
 
  @override
  State<DatabaseViewerScreen> createState() => _DatabaseViewerScreenState();
}
 
class _DatabaseViewerScreenState extends State<DatabaseViewerScreen> {
  Database? _db;
  Map<String, List<Map<String, dynamic>>> _tablesData = {};
  bool _loading = true;
 
  @override
  void initState() {
    super.initState();
    _loadDatabase();
  }
 
  Future<void> _loadDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'app_database.db'); // <-- name of your database file
    final db = await openDatabase(path);
 
    // get all table names
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';",
    );
 
    Map<String, List<Map<String, dynamic>>> data = {};
    for (var table in tables) {
      final name = table['name'] as String;
      final rows = await db.query(name); // get all rows from the table
      data[name] = rows;
    }
 
    setState(() {
      _db = db;
      _tablesData = data;
      _loading = false;
    });
  }
 
  @override
  void dispose() {
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
 
    return Scaffold(
      appBar: AppBar(title: const Text('Database Viewer')),
      body: ListView.builder(
        itemCount: _tablesData.length,
        itemBuilder: (context, index) {
          final tableName = _tablesData.keys.elementAt(index);
          final rows = _tablesData[tableName] ?? [];
 
          return ExpansionTile(
            title: Text('$tableName (${rows.length} registros)'),
            children: [
              rows.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('We no data available in this table.'),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: rows.first.keys
                            .map((col) => DataColumn(label: Text(col)))
                            .toList(),
                        rows: rows
                            .map(
                              (row) => DataRow(
                                cells: row.values
                                    .map((val) => DataCell(Text('$val')))
                                    .toList(),
                              ),
                            )
                            .toList(),
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }
}
