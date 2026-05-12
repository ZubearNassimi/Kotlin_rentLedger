import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tenant Billing App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Tenant> tenants = [];

  @override
  void initState() {
    super.initState();
    _loadTenants();
  }

  Future<void> _loadTenants() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? storedTenants = prefs.getStringList('tenants');

    if (storedTenants != null) {
      setState(() {
        tenants =
            storedTenants.map((e) => Tenant.fromJson(json.decode(e))).toList();
      });
    }
  }

  Future<void> _saveTenants() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> tenantsJson =
    tenants.map((e) => json.encode(e.toJson())).toList();
    await prefs.setStringList('tenants', tenantsJson);
  }

  void _addTenant(Tenant tenant) {
    setState(() {
      tenants.add(tenant);
    });
    _saveTenants();
  }

  void _deleteTenant(Tenant tenant) {
    setState(() {
      tenants.remove(tenant);
    });
    _saveTenants();
  }

  void _addBill(Tenant tenant, Bill bill) {
    setState(() {
      tenant.bills.add(bill);
    });
    _saveTenants();
  }

  void _deleteBill(Tenant tenant, Bill bill) {
    setState(() {
      tenant.bills.remove(bill);
    });
    _saveTenants();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tenant Billing App'),
      ),
      body: ListView.builder(
        itemCount: tenants.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(tenants[index].tenantName),
            subtitle: Text(tenants[index].propertyAddress),
            leading: tenants[index].bills.isEmpty
                ? Icon(
              Icons.check_circle,
              color: Colors.green,
            )
                : Icon(
              Icons.error,
              color: Colors.red,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TenantInfoPage(
                    tenant: tenants[index],
                    deleteTenant: _deleteTenant,
                    addBill: _addBill,
                    deleteBill: _deleteBill,
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddTenantPage(_addTenant),
            ),
          );
        },
        tooltip: 'Add Tenant',
        child: Icon(Icons.add),
      ),
    );
  }
}

class AddTenantPage extends StatefulWidget {
  final Function(Tenant) addTenant;

  AddTenantPage(this.addTenant);

  @override
  _AddTenantPageState createState() => _AddTenantPageState();
}

class _AddTenantPageState extends State<AddTenantPage> {
  final _formKey = GlobalKey<FormState>();
  String _tenantName = '';
  String _propertyAddress = '';
  String _phoneNumber = '';
  String _emailAddress = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Tenant'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Tenant Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
                onSaved: (value) => _tenantName = value!,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Property Address'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an address';
                  }
                  return null;
                },
                onSaved: (value) => _propertyAddress = value!,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Phone Number'),
                keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a phone number';
                    }
                    final phoneRegex = r'^\d{10}$'; // Matches 10 digits
                    if (!RegExp(phoneRegex).hasMatch(value)) {
                      return 'Please enter a valid phone number';
                    }
                    return null;
                  },
                onSaved: (value) => _phoneNumber = value!,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Email Address'),
                keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an email address';
                    }
                    final emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'; // Matches common email address patterns
                    if (!RegExp(emailRegex).hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                onSaved: (value) => _emailAddress = value!,
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    widget.addTenant(Tenant(
                      tenantName: _tenantName,
                      propertyAddress: _propertyAddress,
                      phoneNumber: _phoneNumber,
                      emailAddress: _emailAddress,
                      bills: [],
                    ));
                    Navigator.pop(context);
                  }
                },
                child: Text('Add Tenant'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TenantInfoPage extends StatefulWidget {
  final Tenant tenant;
  final Function(Tenant) deleteTenant;
  final Function(Tenant, Bill) addBill;
  final Function(Tenant, Bill) deleteBill;

  TenantInfoPage({
    required this.tenant,
    required this.deleteTenant,
    required this.addBill,
    required this.deleteBill,
  });

  @override
  _TenantInfoPageState createState() => _TenantInfoPageState();
}

class _TenantInfoPageState extends State<TenantInfoPage> {
  double _totalAmount() {
    return widget.tenant.bills
        .fold<double>(0, (sum, bill) => sum + bill.amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            '${widget.tenant.tenantName} - ${widget.tenant.propertyAddress}'),
        actions: [
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () {
              widget.deleteTenant(widget.tenant);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
              title: Text('Phone: ${widget.tenant.phoneNumber}'),
              tileColor: Colors.grey,
              textColor: Colors.white),
          ListTile(
              title: Text('Email: ${widget.tenant.emailAddress}'),
              tileColor: Colors.grey,
              textColor: Colors.white),
          Expanded(
            child: ListView.builder(
              itemCount: widget.tenant.bills.length,
              itemBuilder: (context, index) {
                Bill bill = widget.tenant.bills[index];
                return ListTile(
                  title: Text(bill.description),
                  subtitle: Text('\$${bill.amount.toStringAsFixed(2)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ViewBillPage(
                                bill: bill,
                                onImageChanged: (newPath) {
                                  setState(() {
                                    bill.imagePath = newPath;
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        child: Text('View Bill'),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddBillPage(
                                tenant: widget.tenant,
                                bill: bill,
                                addBill: widget.addBill,
                                deleteBill: widget.deleteBill,
                                isEditMode: true,
                                onBillChanged: () {
                                  setState(() {});
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () {
                          widget.deleteBill(widget.tenant, bill);
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          ListTile(
            title: Text(
              'Total Amount Owed: \$${_totalAmount().toStringAsFixed(2)}',
            ),
            tileColor: Colors.lightBlueAccent,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddBillPage(
                tenant: widget.tenant,
                addBill: widget.addBill,
                deleteBill: widget.deleteBill,
                isEditMode: false,
                onBillChanged: () {setState(() {});
                },
              ),
            ),
          );
        },
        tooltip: 'Add Bill',
        child: Icon(Icons.add),
      ),
    );
  }
}






class AddBillPage extends StatefulWidget {
  final Tenant tenant;
  final Function(Tenant, Bill) addBill;
  final Function(Tenant, Bill) deleteBill;
  final bool isEditMode;
  final Bill? bill;
  final Function() onBillChanged;

  AddBillPage({
    required this.tenant,
    required this.addBill,
    required this.deleteBill,
    required this.isEditMode,
    required this.onBillChanged,
    this.bill,
  });

  @override
  _AddBillPageState createState() => _AddBillPageState();
}

class _AddBillPageState extends State<AddBillPage> {
  final _formKey = GlobalKey<FormState>();
  String _description = '';
  double _amount = 0;

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.bill != null) {
      _description = widget.bill!.description;
      _amount = widget.bill!.amount;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Edit Bill' : 'Add Bill'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                initialValue: _description,
                decoration: InputDecoration(labelText: 'Description'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
                onSaved: (value) => _description = value!,
              ),
              TextFormField(
                initialValue: _amount.toString(),
                decoration: InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  return null;
                },
                onSaved: (value) => _amount = double.parse(value!),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    if (widget.isEditMode && widget.bill != null) {
                      widget.deleteBill(widget.tenant, widget.bill!);
                    }
                    widget.addBill(
                      widget.tenant,
                      Bill(
                        imagePath: '',
                        description: _description,
                        amount: _amount,
                      ),
                    );
                    widget.onBillChanged();
                    Navigator.pop(context);
                  }
                },
                child: Text(widget.isEditMode ? 'Save Changes' : 'Add Bill'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ViewBillPage extends StatefulWidget {
  final Bill bill;
  final Function(String) onImageChanged;

  ViewBillPage({required this.bill, required this.onImageChanged});

  @override
  _ViewBillPageState createState() => _ViewBillPageState();
}

class _ViewBillPageState extends State<ViewBillPage> {
  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String newPath = '${appDocDir.path}/$fileName';

      final File newImage = await File(image.path).copy(newPath);
      setState(() {
        widget.bill.imagePath = newPath;
      });
      widget.onImageChanged(newPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('View Bill'),
      ),
      body: Center(
        child: widget.bill.imagePath.isNotEmpty
            ? Image.file(
          File(widget.bill.imagePath),
          fit: BoxFit.cover,
        )
            : Text('No image available'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickImage,
        tooltip: 'Add Image',
        child: Icon(Icons.add_a_photo),
      ),
    );
  }
}

class Tenant {
  String tenantName;
  String propertyAddress;
  String phoneNumber;
  String emailAddress;
  List<Bill> bills;

  Tenant({
    required this.tenantName,
    required this.propertyAddress,
    required this.phoneNumber,
    required this.emailAddress,
    required this.bills,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      tenantName: json['tenantName'],
      propertyAddress: json['propertyAddress'],
      phoneNumber: json['phoneNumber'],
      emailAddress: json['emailAddress'],
      bills: (json['bills'] as List).map((e) => Bill.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tenantName': tenantName,
      'propertyAddress': propertyAddress,
      'phoneNumber': phoneNumber,
      'emailAddress': emailAddress,
      'bills': bills.map((e) => e.toJson()).toList(),
    };
  }
}

class Bill {
  String imagePath;
  String description;
  double amount;

  Bill({
    required this.imagePath,
    required this.description,
    required this.amount,
  });

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      imagePath: json['imagePath'],
      description: json['description'],
      amount: json['amount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imagePath': imagePath,
      'description': description,
      'amount': amount,
    };
  }
}