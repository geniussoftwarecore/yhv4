import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../data/models/quote_model.dart';
import '../providers/quote_provider.dart';
import '../../../../core/utils/snackbar_utils.dart';

class QuoteCreatePage extends StatefulWidget {
  final Quote? initialQuote; // For editing existing quotes

  const QuoteCreatePage({super.key, this.initialQuote});

  @override
  State<QuoteCreatePage> createState() => _QuoteCreatePageState();
}

class _QuoteCreatePageState extends State<QuoteCreatePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _quoteNumberController;
  late TextEditingController _descriptionController;
  late TextEditingController _customerNameController;
  late TextEditingController _customerEmailController;
  late TextEditingController _totalAmountController;

  DateTime? _selectedExpiryDate;
  String _selectedStatus = 'draft';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  /// Initialize controllers (Fixed: Added proper initialization)
  void _initializeControllers() {
    _quoteNumberController = TextEditingController(
      text: widget.initialQuote?.quoteNumber ?? _generateQuoteNumber(),
    );
    _descriptionController = TextEditingController(
      text: widget.initialQuote?.description ?? '',
    );
    _customerNameController = TextEditingController(
      text: widget.initialQuote?.customerName ?? '',
    );
    _customerEmailController = TextEditingController(
      text: widget.initialQuote?.customerEmail ?? '',
    );
    _totalAmountController = TextEditingController(
      text: widget.initialQuote?.totalAmount.toStringAsFixed(2) ?? '',
    );
    _selectedExpiryDate = widget.initialQuote?.expiryDate;
    _selectedStatus = widget.initialQuote?.status ?? 'draft';
  }

  /// Generate unique quote number (Fixed: Added unique ID generation)
  String _generateQuoteNumber() {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch;
    return 'QT-${now.year}${now.month.toString().padLeft(2, '0')}${timestamp.toString().substring(timestamp.toString().length - 4)}';
  }

  @override
  void dispose() {
    _quoteNumberController.dispose();
    _descriptionController.dispose();
    _customerNameController.dispose();
    _customerEmailController.dispose();
    _totalAmountController.dispose();
    super.dispose();
  }

  /// Pick expiry date (Fixed: Added date picker)
  Future<void> _selectExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedExpiryDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _selectedExpiryDate = picked;
      });
    }
  }

  /// Validate form data (Fixed: Added comprehensive validation)
  bool _validateForm() {
    if (!_formKey.currentState!.validate()) {
      return false;
    }

    if (_customerNameController.text.trim().isEmpty) {
      SnackBarUtils.showError(context, 'يرجى إدخال اسم العميل');
      return false;
    }

    if (_descriptionController.text.trim().isEmpty) {
      SnackBarUtils.showError(context, 'يرجى إدخال وصف العرض');
      return false;
    }

    try {
      double.parse(_totalAmountController.text);
    } catch (e) {
      SnackBarUtils.showError(context, 'يرجى إدخال مبلغ صحيح');
      return false;
    }

    return true;
  }

  /// Save quote (Fixed: Added proper save logic)
  Future<void> _saveQuote() async {
    if (!_validateForm()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final totalAmount = double.parse(_totalAmountController.text);

      if (widget.initialQuote != null) {
        // Editing existing quote
        final updatedQuote = widget.initialQuote!.copyWith(
          quoteNumber: _quoteNumberController.text.trim(),
          description: _descriptionController.text.trim(),
          customerName: _customerNameController.text.trim(),
          customerEmail: _customerEmailController.text.trim().isEmpty
              ? null
              : _customerEmailController.text.trim(),
          totalAmount: totalAmount,
          status: _selectedStatus,
          expiryDate: _selectedExpiryDate,
          updatedAt: DateTime.now(),
        );

        await Provider.of<QuoteProvider>(
          context,
          listen: false,
        ).updateQuote(updatedQuote);

        if (mounted) {
          SnackBarUtils.showSuccess(context, 'تم تحديث العرض بنجاح');
          Navigator.of(context).pop(true);
        }
      } else {
        // Creating new quote
        final newQuote = Quote(
          id: DateTime.now().millisecondsSinceEpoch,
          customerId: 0, // Will be set by backend
          quoteNumber: _quoteNumberController.text.trim(),
          description: _descriptionController.text.trim(),
          customerName: _customerNameController.text.trim(),
          customerEmail: _customerEmailController.text.trim().isEmpty
              ? null
              : _customerEmailController.text.trim(),
          totalAmount: totalAmount,
          status: _selectedStatus,
          expiryDate: _selectedExpiryDate,
          createdAt: DateTime.now(),
          items: [],
        );

        // Validate status
        if (!newQuote.isValidStatus()) {
          throw ArgumentError('Invalid status selected');
        }

        await Provider.of<QuoteProvider>(
          context,
          listen: false,
        ).createQuote(newQuote);

        if (mounted) {
          SnackBarUtils.showSuccess(context, 'تم إنشاء العرض بنجاح');
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      if (mounted) {
        SnackBarUtils.showError(context, 'خطأ: $e');
      }
      debugPrint('Error saving quote: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialQuote != null ? 'تعديل العرض' : 'إنشاء عرض جديد',
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section: Basic Information
              Text(
                'البيانات الأساسية',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Quote Number
              TextFormField(
                controller: _quoteNumberController,
                decoration: InputDecoration(
                  labelText: 'رقم العرض',
                  hintText: 'QT-20250001',
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                readOnly: true, // Generated automatically
              ),
              const SizedBox(height: 12),

              // Customer Name
              TextFormField(
                controller: _customerNameController,
                decoration: InputDecoration(
                  labelText: 'اسم العميل',
                  hintText: 'أحمد محمد',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال اسم العميل';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Customer Email
              TextFormField(
                controller: _customerEmailController,
                decoration: InputDecoration(
                  labelText: 'بريد العميل (اختياري)',
                  hintText: 'ahmed@example.com',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final emailRegex = RegExp(
                      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                    );
                    if (!emailRegex.hasMatch(value)) {
                      return 'يرجى إدخال بريد إلكتروني صحيح';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'وصف العرض',
                  hintText: 'صيانة محرك السيارة',
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال وصف العرض';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Section: Financial Information
              Text(
                'البيانات المالية',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Total Amount
              TextFormField(
                controller: _totalAmountController,
                decoration: InputDecoration(
                  labelText: 'المبلغ الإجمالي',
                  hintText: '0.00',
                  prefixIcon: const Icon(Icons.monetization_on),
                  suffixText: 'ر.س',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال المبلغ';
                  }
                  try {
                    final amount = double.parse(value);
                    if (amount < 0) {
                      return 'المبلغ لا يمكن أن يكون سالباً';
                    }
                  } catch (e) {
                    return 'يرجى إدخال رقم صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Section: Status and Dates
              Text(
                'الحالة والتواريخ',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Status Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                decoration: InputDecoration(
                  labelText: 'الحالة',
                  prefixIcon: const Icon(Icons.label),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'draft', child: Text('مسودة')),
                  DropdownMenuItem(value: 'sent', child: Text('مرسل')),
                  DropdownMenuItem(value: 'approved', child: Text('معتمد')),
                  DropdownMenuItem(value: 'rejected', child: Text('مرفوض')),
                  DropdownMenuItem(
                    value: 'expired',
                    child: Text('منتهي الصلاحية'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedStatus = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),

              // Expiry Date Picker
              InkWell(
                onTap: _selectExpiryDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'تاريخ انتهاء الصلاحية (اختياري)',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedExpiryDate != null
                            ? DateFormat(
                                'dd/MM/yyyy',
                                'ar_SA',
                              ).format(_selectedExpiryDate!)
                            : 'اختر التاريخ',
                        style: TextStyle(
                          color: _selectedExpiryDate != null
                              ? Colors.black87
                              : Colors.grey[600],
                        ),
                      ),
                      if (_selectedExpiryDate != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            setState(() {
                              _selectedExpiryDate = null;
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _saveQuote,
                      icon: const Icon(Icons.save),
                      label: const Text('حفظ العرض'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.cancel),
                      label: const Text('إلغاء'),
                    ),
                  ),
                ],
              ),
              if (_isLoading) ...[
                const SizedBox(height: 12),
                const Center(child: CircularProgressIndicator()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
