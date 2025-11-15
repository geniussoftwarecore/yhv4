import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import '../../../../core/utils/snackbar_utils.dart';

import '../../data/models/inspection_model.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/vehicle_model.dart';
import '../../data/models/service_model.dart';
import '../providers/inspection_provider.dart';
import '../providers/customer_provider.dart';
import '../providers/vehicle_provider.dart';
import '../providers/service_provider.dart';

class InspectionCreatePage extends StatefulWidget {
  const InspectionCreatePage({super.key});

  @override
  State<InspectionCreatePage> createState() => _InspectionCreatePageState();
}

class _InspectionCreatePageState extends State<InspectionCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _findingsController = TextEditingController();
  final _recommendationsController = TextEditingController();
  final _notesController = TextEditingController();

  Customer? _selectedCustomer;
  Vehicle? _selectedVehicle;
  String _inspectionType = 'standard';
  int _priorityLevel = 1;
  final List<Service> _selectedServices = [];
  final List<File> _attachedFiles = [];
  final List<XFile> _attachedImages = [];

  bool _isLoading = false;
  bool _isLoadingCustomers = false;
  bool _isLoadingVehicles = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _findingsController.dispose();
    _recommendationsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;

    setState(() {
      _isLoadingCustomers = true;
    });

    try {
      await Future.wait([
        Provider.of<CustomerProvider>(context, listen: false).loadCustomers(),
        Provider.of<ServiceProvider>(context, listen: false).loadServices(),
      ]);
    } catch (e) {
      debugPrint('خطأ في تحميل البيانات: $e');
      if (mounted) {
        SnackBarUtils.showError(context, 'خطأ في تحميل البيانات: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCustomers = false;
        });
      }
    }
  }

  Future<void> _loadCustomerVehicles(int customerId) async {
    if (!mounted) return;

    setState(() {
      _isLoadingVehicles = true;
      _selectedVehicle = null;
    });

    try {
      final vehicleProvider = Provider.of<VehicleProvider>(
        context,
        listen: false,
      );
      vehicleProvider.loadCustomerVehicles(customerId);
    } catch (e) {
      debugPrint('خطأ في تحميل المركبات: $e');
      if (mounted) {
        SnackBarUtils.showError(context, 'خطأ في تحميل المركبات: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingVehicles = false;
        });
      }
    }
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();

    try {
      if (_inspectionType == 'standard') {
        // فحص عادي - صورة واحدة فقط
        final XFile? image = await picker.pickImage(source: ImageSource.camera);
        if (image != null && mounted) {
          setState(() {
            _attachedImages.clear();
            _attachedImages.add(image);
          });
        }
      } else {
        // فحص مخصص - عدة صور
        final List<XFile> images = await picker.pickMultiImage();
        if (images.isNotEmpty && mounted) {
          setState(() {
            _attachedImages.addAll(images);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        SnackBarUtils.showError(context, 'خطأ في اختيار الصور: $e');
      }
    }
  }

  Future<void> _pickFiles() async {
    if (_inspectionType == 'standard') {
      SnackBarUtils.showInfo(context, 'الفحص العادي يدعم الصور فقط');
      return;
    }

    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
      );

      if (result != null && mounted) {
        setState(() {
          final files = result.paths
              .whereType<String>()
              .map((path) => File(path))
              .toList();
          _attachedFiles.addAll(files);
        });
      }
    } catch (e) {
      if (mounted) {
        SnackBarUtils.showError(context, 'خطأ في اختيار الملفات: $e');
      }
    }
  }

  Future<void> _submitInspection() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCustomer == null) {
      SnackBarUtils.showError(context, 'يرجى اختيار العميل');
      return;
    }

    if (_selectedVehicle == null) {
      SnackBarUtils.showError(context, 'يرجى اختيار المركبة');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final inspection = Inspection(
        customerId: _selectedCustomer?.id ?? 0,
        vehicleId: _selectedVehicle?.id ?? 0,
        inspectionType: _inspectionType,
        findings: _findingsController.text,
        recommendations: _recommendationsController.text,
        notes: _notesController.text,
        status: 'pending',
        priorityLevel: _priorityLevel,
        serviceIds: _selectedServices.map((s) => s.id ?? 0).toList(),
      );

      if (!mounted) return;

      await Provider.of<InspectionProvider>(
        context,
        listen: false,
      ).createInspection(inspection);

      if (mounted) {
        SnackBarUtils.showSuccess(context, 'تم إنشاء الفحص بنجاح');
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('خطأ في إنشاء الفحص: $e');
      if (mounted) {
        SnackBarUtils.showError(context, 'خطأ في إنشاء الفحص: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      if (index < _attachedImages.length) {
        _attachedImages.removeAt(index);
      }
    });
  }

  // ignore: unused_element
  void _removeFile(int index) {
    setState(() {
      if (index < _attachedFiles.length) {
        _attachedFiles.removeAt(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء فحص جديد'), elevation: 0),
      body: _isLoadingCustomers
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Selection
                    const Text(
                      'اختر العميل',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Consumer<CustomerProvider>(
                      builder: (context, customerProvider, _) {
                        return DropdownButtonFormField<Customer>(
                          initialValue: _selectedCustomer,
                          hint: const Text('اختر عميل'),
                          items: (customerProvider.customers).map((c) {
                            return DropdownMenuItem(
                              value: c,
                              child: Text(c.name),
                            );
                          }).toList(),
                          onChanged: (Customer? customer) {
                            setState(() {
                              _selectedCustomer = customer;
                              _selectedVehicle = null;
                            });
                            if (customer?.id != null) {
                              _loadCustomerVehicles(customer!.id!);
                            }
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'يرجى اختيار عميل';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Vehicle Selection
                    const Text(
                      'اختر المركبة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_isLoadingVehicles)
                      const Center(child: CircularProgressIndicator())
                    else
                      Consumer<VehicleProvider>(
                        builder: (context, vehicleProvider, _) {
                          final vehicles = vehicleProvider.customerVehicles;
                          return DropdownButtonFormField<Vehicle>(
                            initialValue: _selectedVehicle,
                            hint: const Text('اختر مركبة'),
                            items: vehicles.map((v) {
                              return DropdownMenuItem(
                                value: v,
                                child: Text(
                                  '${v.make} ${v.model} (${v.licensePlate})',
                                ),
                              );
                            }).toList(),
                            onChanged: (Vehicle? vehicle) {
                              setState(() {
                                _selectedVehicle = vehicle;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'يرجى اختيار مركبة';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 20),

                    // Inspection Type
                    const Text(
                      'نوع الفحص',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'standard', label: Text('عادي')),
                        ButtonSegment(value: 'custom', label: Text('مخصص')),
                      ],
                      selected: {_inspectionType},
                      onSelectionChanged: (Set<String> newSelection) {
                        setState(() {
                          _inspectionType = newSelection.first;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Priority Level
                    const Text(
                      'مستوى الأولوية',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: _priorityLevel.toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      label: _priorityLevel.toString(),
                      onChanged: (value) {
                        setState(() {
                          _priorityLevel = value.toInt();
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Findings
                    TextFormField(
                      controller: _findingsController,
                      decoration: InputDecoration(
                        labelText: 'النتائج',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'يرجى إدخال النتائج';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Recommendations
                    TextFormField(
                      controller: _recommendationsController,
                      decoration: InputDecoration(
                        labelText: 'التوصيات',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'يرجى إدخال التوصيات';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Notes
                    TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        labelText: 'ملاحظات إضافية',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),

                    // Services Selection
                    const Text(
                      'الخدمات المقترحة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Consumer<ServiceProvider>(
                      builder: (context, serviceProvider, _) {
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: (serviceProvider.services).map((s) {
                            return FilterChip(
                              label: Text(s.name),
                              selected: _selectedServices.any(
                                (service) => service.id == s.id,
                              ),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedServices.add(s);
                                  } else {
                                    _selectedServices.removeWhere(
                                      (service) => service.id == s.id,
                                    );
                                  }
                                });
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Images
                    if (_attachedImages.isNotEmpty) ...[
                      const Text(
                        'الصور المرفقة',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: List.generate(
                          _attachedImages.length,
                          (index) => Stack(
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Image.file(
                                  File(_attachedImages[index].path),
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Action Buttons
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _pickImages,
                            icon: const Icon(Icons.image),
                            label: const Text('صور'),
                          ),
                        ),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _pickFiles,
                            icon: const Icon(Icons.attach_file),
                            label: const Text('ملفات'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitInspection,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'إنشاء الفحص',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}
