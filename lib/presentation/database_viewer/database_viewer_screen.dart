import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';

class DatabaseViewerScreen extends StatefulWidget {
  const DatabaseViewerScreen({super.key});

  @override
  State<DatabaseViewerScreen> createState() => _DatabaseViewerScreenState();
}

class _DatabaseViewerScreenState extends State<DatabaseViewerScreen> {
  Map<String, List<Map<String, dynamic>>> _tablesData = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDatabase();
  }

  Future<void> _loadDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'app_database.db');

    final db = await openDatabase(path);

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master "
      "WHERE type='table' AND name NOT LIKE 'sqlite_%';",
    );

    Map<String, List<Map<String, dynamic>>> data = {};

    for (var table in tables) {
      final name = table['name'] as String;
      final rows = await db.query(name);
      data[name] = rows;
    }

    if (!mounted) return;

    setState(() {
      _tablesData = data;
      _loading = false;
    });
  }

  void _safePop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppPageWidget(
      showAppBar: true,
      appBarTitle: "Database Viewer",
      scroll: false,
      appBarActions: [
        IconButton(
          onPressed: () {
            _safePop();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              Navigator.of(context).pushNamedAndRemoveUntil('/sync', (route) => false);
            });
          },
          icon: Icon(Icons.sync),
        ),
      ],
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _tablesData.length,
              itemBuilder: (context, index) {
                final tableName = _tablesData.keys.elementAt(index);
                final rows = _tablesData[tableName] ?? [];

                return ExpansionTile(
                  title: Text(
                    "$tableName (${rows.length} registros)",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: [
                    if (rows.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text("No hay datos en esta tabla."),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: rows.first.keys
                              .map((col) => DataColumn(label: Text(col.toString())))
                              .toList(),
                          rows: rows
                              .map(
                                (row) => DataRow(
                                  cells: row.values
                                      .map((val) => DataCell(Text(val.toString())))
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
