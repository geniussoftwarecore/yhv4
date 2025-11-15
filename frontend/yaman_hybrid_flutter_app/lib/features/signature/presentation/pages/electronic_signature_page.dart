import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart' as sig;
import 'dart:typed_data';
import 'dart:convert';

import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../core/utils/snackbar_utils.dart';

import '../providers/signature_provider.dart';
import '../../data/models/signature_model.dart';

class ElectronicSignaturePage extends StatefulWidget {
  final String documentType;
  final int documentId;
  final String documentTitle;
  final Map<String, dynamic>? documentData;

  const ElectronicSignaturePage({
    super.key,
    required this.documentType,
    required this.documentId,
    required this.documentTitle,
    this.documentData,
  });

  @override
  State<ElectronicSignaturePage> createState() =>
      _ElectronicSignaturePageState();
}

class _ElectronicSignaturePageState extends State<ElectronicSignaturePage> {
  late sig.SignatureController _signatureController;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _verificationCodeController = TextEditingController();

  bool _isLoading = false;
  bool _hasAgreed = false;
  bool _showVerificationCode = false;
  String? _generatedCode;

  @override
  void initState() {
    super.initState();
    _signatureController = sig.SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
    _generateVerificationCode();
  }

  @override
  void dispose() {
    _signatureController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _verificationCodeController.dispose();
    super.dispose();
  }

  void _generateVerificationCode() {
    _generatedCode = (DateTime.now().millisecondsSinceEpoch % 100000)
        .toString();
    setState(() {
      _showVerificationCode = true;
    });
  }

  Future<void> _clearSignature() async {
    _signatureController.clear();
  }

  Future<void> _submitSignature() async {
    if (_nameController.text.trim().isEmpty) {
      if (mounted) {
        SnackBarUtils.showError(context, 'يرجى إدخال الاسم الكامل');
      }
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      if (mounted) {
        SnackBarUtils.showError(context, 'يرجى إدخال البريد الإلكتروني');
      }
      return;
    }

    if (!_hasAgreed) {
      if (mounted) {
        SnackBarUtils.showError(context, 'يرجى الموافقة على الشروط والأحكام');
      }
      return;
    }

    if (_verificationCodeController.text.trim() != _generatedCode) {
      if (mounted) {
        SnackBarUtils.showError(context, 'رمز التحقق غير صحيح');
      }
      return;
    }

    if (_signatureController.isEmpty) {
      if (mounted) {
        SnackBarUtils.showError(context, 'يرجى إضافة التوقيع');
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // تحويل التوقيع إلى صورة
      final Uint8List? signatureBytes = await _signatureController.toPngBytes();
      if (signatureBytes == null) {
        throw Exception('فشل في تحويل التوقيع');
      }

      // تحويل إلى Base64
      final String signatureBase64 = base64Encode(signatureBytes);

      // إنشاء نموذج التوقيع
      final signatureData = SignatureCreateModel(
        documentType: widget.documentType,
        documentId: widget.documentId,
        signerName: _nameController.text.trim(),
        signerEmail: _emailController.text.trim(),
        signatureData: signatureBase64,
        verificationCode: _verificationCodeController.text.trim(),
        signatureMethod: 'canvas',
      );

      // إرسال التوقيع - Capture context-dependent objects before async gap
      final signatureProvider = Provider.of<SignatureProvider>(
        // ignore: use_build_context_synchronously
        context,
        listen: false,
      );
      // ignore: use_build_context_synchronously
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      // ignore: use_build_context_synchronously
      final navigator = Navigator.of(context);

      final result = await signatureProvider.submitSignature(signatureData);

      if (!mounted) return;

      if (result != null) {
        if (mounted) {
          scaffoldMessenger.showSnackBar(
            const SnackBar(content: Text('تم حفظ التوقيع بنجاح')),
          );
          navigator.pop(result);
        }
      }
    } catch (e) {
      if (mounted) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ في حفظ التوقيع: $e')));
      }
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
      appBar: CustomAppBar(
        title: 'التوقيع الإلكتروني',
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // معلومات الوثيقة
            _buildDocumentInfo(),
            const SizedBox(height: 24),

            // معلومات الموقع
            _buildSignerInfo(),
            const SizedBox(height: 24),

            // منطقة التوقيع
            _buildSignatureArea(),
            const SizedBox(height: 24),

            // رمز التحقق
            if (_showVerificationCode) ...[
              _buildVerificationSection(),
              const SizedBox(height: 24),
            ],

            // الشروط والأحكام
            _buildTermsSection(),
            const SizedBox(height: 32),

            // أزرار الحفظ
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'معلومات الوثيقة',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildInfoRow(
              'نوع الوثيقة',
              _getDocumentTypeLabel(widget.documentType),
            ),
            _buildInfoRow('عنوان الوثيقة', widget.documentTitle),
            _buildInfoRow('رقم المرجع', '#\${widget.documentId}'),
            _buildInfoRow('تاريخ الإنشاء', _formatDate(DateTime.now())),
          ],
        ),
      ),
    );
  }

  Widget _buildSignerInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'معلومات الموقع',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'الاسم الكامل *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'يرجى إدخال الاسم الكامل';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'يرجى إدخال البريد الإلكتروني';
                }
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                  return 'يرجى إدخال بريد إلكتروني صحيح';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignatureArea() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.draw, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'منطقة التوقيع',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: _clearSignature,
                  icon: const Icon(Icons.clear),
                  label: const Text('مسح'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 2),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: sig.Signature(
                controller: _signatureController,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              'يرجى التوقيع في المنطقة أعلاه باستخدام الإصبع أو القلم',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.security, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'التحقق الأمني',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'رمز التحقق: \$_generatedCode',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _verificationCodeController,
              decoration: const InputDecoration(
                labelText: 'أدخل رمز التحقق *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.verified_user),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'يرجى إدخال رمز التحقق';
                }
                if (value.trim() != _generatedCode) {
                  return 'رمز التحقق غير صحيح';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.gavel, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'الشروط والأحكام',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              height: 120,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade50,
              ),
              child: const SingleChildScrollView(
                child: Text(
                  '''بتوقيعي على هذه الوثيقة، أؤكد ما يلي:

1. أنني قد قرأت وفهمت محتويات هذه الوثيقة بالكامل.
2. أوافق على جميع الشروط والأحكام المذكورة في الوثيقة.
3. أؤكد أن التوقيع الإلكتروني المقدم صحيح ومعتمد مني شخصياً.
4. أتحمل المسؤولية الكاملة عن هذا التوقيع وما يترتب عليه.
5. أوافق على استخدام هذا التوقيع كدليل قانوني معتمد.

هذا التوقيع الإلكتروني له نفس القوة القانونية للتوقيع اليدوي وفقاً للقوانين المعمول بها.''',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            CheckboxListTile(
              value: _hasAgreed,
              onChanged: (value) {
                setState(() {
                  _hasAgreed = value ?? false;
                });
              },
              title: const Text(
                'أوافق على الشروط والأحكام المذكورة أعلاه',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: Theme.of(context).primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            text: 'إلغاء',
            onPressed: () => Navigator.of(context).pop(),
            variant: ButtonVariant.outlined,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: CustomButton(
            text: 'توقيع وحفظ',
            onPressed: _isLoading ? null : _submitSignature,
            isLoading: _isLoading,
            icon: Icons.check,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  String _getDocumentTypeLabel(String type) {
    switch (type) {
      case 'quote':
        return 'عرض سعر';
      case 'work_order':
        return 'أمر عمل';
      case 'invoice':
        return 'فاتورة';
      case 'warranty':
        return 'ضمان';
      default:
        return 'وثيقة';
    }
  }

  String _formatDate(DateTime date) {
    return '\${date.day}/\${date.month}/\${date.year}';
  }
}
