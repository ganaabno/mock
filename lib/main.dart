import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'pizza.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pizza CRUD',
      theme: ThemeData(primarySwatch: Colors.deepOrange),
      home: const PizzaHomePage(),
    );
  }
}

class PizzaHomePage extends StatefulWidget {
  const PizzaHomePage({super.key});

  @override
  State<PizzaHomePage> createState() => _PizzaHomePageState();
}

class _PizzaHomePageState extends State<PizzaHomePage> {
  List<Pizza> pizzas = [];
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String _selectedCategory = 'Уламжлалт';
  int? _editingId;

  final String baseUrl = "http://10.0.2.2:8080";

  final List<String> categories = ['Уламжлалт', 'Махтай', 'Ногооны', 'Далайн'];

  @override
  void initState() {
    super.initState();
    fetchPizzas();
  }

  Future<void> fetchPizzas() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/pizzas'));
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        setState(() {
          pizzas = jsonResponse.map((data) => Pizza.fromJson(data)).toList();
        });
      } else {
        debugPrint("GET error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Exception: $e");
    }
  }

  Future<void> addPizza() async {
    if (!_formKey.currentState!.validate()) return;

    final pizza = {
      "name": _nameCtrl.text,
      "description": _descCtrl.text,
      "price": double.parse(_priceCtrl.text),
      "category": _selectedCategory,
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/pizzas'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(pizza),
      );

      print("POST STATUS: ${response.statusCode}");
      print("POST RESPONSE: ${response.body}");

      clearForm();
      fetchPizzas();
    } catch (e) {
      print("POST ERROR: $e");
    }
  }

  Future<void> updatePizza() async {
    if (_editingId == null) return;

    final pizza = {
      "id": _editingId,
      "name": _nameCtrl.text,
      "description": _descCtrl.text,
      "price": double.parse(_priceCtrl.text),
      "category": _selectedCategory,
    };

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/pizzas/$_editingId'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(pizza),
      );

      print("PUT STATUS: ${response.statusCode}"); // ЭНД ХЭВЛЭЭД ҮЗЭЭРЭЙ!
      print("PUT RESPONSE: ${response.body}");

      clearForm();
      fetchPizzas();
    } catch (e) {
      print("PUT ERROR: $e");
    }
  }

  Future<void> deletePizza(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/pizzas/$id'));

      print("DELETE STATUS: ${response.statusCode}");
      print("DELETE RESPONSE BODY: ${response.body}"); 

      setState(() {
        pizzas.removeWhere((p) => p.id == id);
      });
    } catch (e) {
      print("DELETE ERROR: $e");
    }
  }

  void startEdit(Pizza p) {
    setState(() {
      _editingId = p.id;
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description;
      _priceCtrl.text = p.price.toString();
      _selectedCategory = p.category;
    });
  }

  void clearForm() {
    setState(() {
      _editingId = null;
      _nameCtrl.clear();
      _descCtrl.clear();
      _priceCtrl.clear();
      _selectedCategory = 'Уламжлалт';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pizza Manager'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: fetchPizzas),
        ],
      ),
      body: Column(
        children: [
          // Форм
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Пиццаны нэр',
                      ),
                      validator: (v) => v!.isEmpty ? 'Оруулна уу' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descCtrl,
                      decoration: const InputDecoration(labelText: 'Тайлбар'),
                      validator: (v) => v!.isEmpty ? 'Оруулна уу' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _priceCtrl, // ЗӨВ: зөвхөн нэг controller
                      keyboardType:
                          TextInputType.number, // ЗӨВ: keyboardType энд байна
                      decoration: const InputDecoration(labelText: 'Үнэ (₮)'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Оруулна уу???';
                        if (double.tryParse(v) == null) return 'Зөв тоо оруул';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      items: categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v!),
                      decoration: const InputDecoration(labelText: 'Ангилал'),
                      validator: (value) => value == null ? 'Сонгоно уу' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (_editingId != null) ...[
                          ElevatedButton(
                            onPressed: updatePizza,
                            child: const Text('Засах'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: clearForm,
                            child: const Text('Болих'),
                          ),
                        ] else
                          ElevatedButton(
                            onPressed: addPizza,
                            child: const Text('Нэмэх'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Жагсаалт
          Expanded(
            child: pizzas.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: pizzas.length,
                    itemBuilder: (ctx, i) {
                      final p = pizzas[i];
                      return Card(
                        child: ListTile(
                          title: Text(p.name),
                          subtitle: Text(
                            "${p.description} • ${p.price.toStringAsFixed(0)}₮ • ${p.category}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () => startEdit(p),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => deletePizza(p.id),
                              ),
                            ],
                          ),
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
