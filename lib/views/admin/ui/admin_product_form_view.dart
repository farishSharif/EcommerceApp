import 'dart:io';
import 'package:e_commerce_app_supabase/core/components/custom_derlight_bar.dart';
import 'package:e_commerce_app_supabase/core/functions/app_colors.dart';
import 'package:e_commerce_app_supabase/core/models/product_model/product_model.dart';
import 'package:e_commerce_app_supabase/views/admin/logic/cubit/admin_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class AdminProductFormView extends StatefulWidget {
  final ProductModel? product;
  const AdminProductFormView({super.key, this.product});

  @override
  State<AdminProductFormView> createState() => _AdminProductFormViewState();
}

class _AdminProductFormViewState extends State<AdminProductFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _oldSaleController = TextEditingController();
  final _saleController = TextEditingController();
  final _descriptionController = TextEditingController();

  File? _selectedImage;
  String _currentImageUrl = '';
  String _selectedCategory = 'Men';

  final List<String> _categories = ['Men', 'Women', 'Kids', 'Accessories'];

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _nameController.text = widget.product!.productName ?? '';
      _priceController.text = widget.product!.price ?? '';
      _oldSaleController.text = widget.product!.oldSale ?? '';
      _saleController.text = widget.product!.sale ?? '';
      _descriptionController.text = widget.product!.description ?? '';
      _currentImageUrl = widget.product!.imageUrl ?? '';
      if (_categories.contains(widget.product!.category)) {
        _selectedCategory = widget.product!.category!;
      }
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<AdminCubit>();
    String finalImageUrl = _currentImageUrl;

    if (_selectedImage != null) {
      final uploadedUrl = await cubit.uploadProductImage(_selectedImage!);
      if (uploadedUrl != null) finalImageUrl = uploadedUrl;
    }

    final data = {
      'product_name': _nameController.text,
      'price': _priceController.text,
      'old_sale': _oldSaleController.text,
      'sale': _saleController.text,
      'description': _descriptionController.text,
      'category': _selectedCategory,
      'image_url': finalImageUrl,
    };

    if (isEditing) {
      cubit.updateProduct(widget.product!.productId!, data);
    } else {
      cubit.createProduct(data);
    }
  }

  Widget _buildField(String label, TextEditingController controller, {bool required = false, TextInputType keyboard = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          validator: required ? (v) => (v == null || v.isEmpty) ? '\$label is required' : null : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.thirdColor,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? "Edit Product" : "New Product", style: const TextStyle(fontWeight: FontWeight.bold))),
      body: BlocListener<AdminCubit, AdminState>(
        listener: (context, state) {
          if (state is ProductSaved) {
            showCustomDelightToastBar(context, "Saved Successfully!", const Icon(Icons.check, color: Colors.green));
            Navigator.pop(context);
          }
          if (state is ProductsError) {
            showCustomDelightToastBar(context, state.message, const Icon(Icons.error, color: Colors.red));
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildField("Product Name", _nameController, required: true),
                const SizedBox(height: 16),
                _buildField("Price", _priceController, required: true, keyboard: TextInputType.number),
                const SizedBox(height: 16),
                _buildField("Old Sale Price", _oldSaleController, keyboard: TextInputType.number),
                const SizedBox(height: 16),
                _buildField("Sale %", _saleController, keyboard: TextInputType.number),
                const SizedBox(height: 16),
                const Text("Category", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: InputDecoration(filled: true, fillColor: AppColors.thirdColor, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)),
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val!),
                ),
                const SizedBox(height: 16),
                const Text("Product Image", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 150, width: double.infinity,
                    decoration: BoxDecoration(color: AppColors.thirdColor, borderRadius: BorderRadius.circular(10)),
                    child: _selectedImage != null
                        ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(_selectedImage!, fit: BoxFit.cover))
                        : _currentImageUrl.isNotEmpty
                            ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(_currentImageUrl, fit: BoxFit.cover))
                            : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey), SizedBox(height: 8), Text("Tap to select image", style: TextStyle(color: Colors.grey))]),
                  ),
                ),
                const SizedBox(height: 16),
                _buildField("Description", _descriptionController),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryColor, padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: Text(isEditing ? "Update Product" : "Create Product", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
