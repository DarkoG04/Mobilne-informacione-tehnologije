import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../controllers/book_controller.dart';
import '../../controllers/category_controller.dart';
import '../../models/book.dart';
import '../../models/category.dart';
import '../../theme.dart';

class AddBookScreen extends StatefulWidget {
  static const String routeName = "/add_book";

  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();

  String title = '';
  String author = '';
  String description = '';
  double? rating;
  String? selectedCategoryId;
  bool isAvailable = true;

  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;
  Uint8List? _pickedImageBytes;
  bool _isUploadingImage = false;

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppTheme.primary,
      ),
    );
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (file == null) return;

    final bytes = await file.readAsBytes();
    setState(() {
      _pickedImage = file;
      _pickedImageBytes = bytes;
    });
  }

  Future<String?> _uploadImage() async {
    if (_pickedImageBytes == null) return null;

    final fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";
    final ref =
    FirebaseStorage.instance.ref().child("book_images/$fileName");

    await ref.putData(
      _pickedImageBytes!,
      SettableMetadata(contentType: "image/jpeg"),
    );

    return await ref.getDownloadURL();
  }

  @override
  Widget build(BuildContext context) {
    final bookController = Provider.of<BookController>(context, listen: false);
    final categoryController = Provider.of<CategoryController>(context);
    final categories = categoryController.categories;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Add New Book"),
        backgroundColor: AppTheme.primary,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _buildFormCard(categories, bookController),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _submit(bookController),
              child: _isUploadingImage
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                "Add Book",
                style:
                TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard(
      List<Category> categories, BookController controller) {
    return Card(
      color: AppTheme.surface,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Basic Information"),
              const SizedBox(height: 12),
              _textField("Title", _required("Enter title"),
                      (v) => title = v!.trim()),
              const SizedBox(height: 16),
              _textField("Author", _required("Enter author"),
                      (v) => author = v!.trim()),

              const SizedBox(height: 25),
              _sectionTitle("Details"),
              const SizedBox(height: 12),
              _textField("Description", _required("Enter description"),
                      (v) => description = v!.trim(),
                  maxLines: 4),
              const SizedBox(height: 16),
              _textField("Rating (0–5)", (v) {
                final d = double.tryParse(v ?? '');
                if (d == null || d < 0 || d > 5) return "0–5 only";
                return null;
              }, (v) => rating = double.tryParse(v!),
                  inputType: TextInputType.number),

              const SizedBox(height: 25),
              _sectionTitle("Category & Availability"),
              const SizedBox(height: 12),
              _categoryDropdown(categories),
              const SizedBox(height: 20),
              _availabilitySwitch(),

              const SizedBox(height: 25),
              _sectionTitle("Image"),
              const SizedBox(height: 10),

              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text("Select Image"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),

              const SizedBox(height: 12),
              if (_pickedImageBytes != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    _pickedImageBytes!,
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textField(String label, FormFieldValidator<String> validator,
      FormFieldSetter<String> onSaved,
      {int maxLines = 1, TextInputType inputType = TextInputType.text}) {
    return TextFormField(
      validator: validator,
      onSaved: onSaved,
      maxLines: maxLines,
      keyboardType: inputType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _categoryDropdown(List<Category> categories) {
    return DropdownButtonFormField<String>(
      value: selectedCategoryId,
      items: categories
          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
          .toList(),
      onChanged: (v) => setState(() => selectedCategoryId = v),
      validator: (v) => v == null ? "Choose category" : null,
    );
  }

  Widget _availabilitySwitch() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Available",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Switch(
          value: isAvailable,
          onChanged: (v) => setState(() => isAvailable = v),
        ),
      ],
    );
  }

  FormFieldValidator<String> _required(String message) {
    return (v) => (v == null || v.isEmpty) ? message : null;
  }

  VoidCallback _submit(BookController controller) {
    return () async {
      if (!_formKey.currentState!.validate()) return;
      _formKey.currentState!.save();

      setState(() => _isUploadingImage = true);

      final imageUrl = await _uploadImage();

      controller.addBook(
        Book(
          id: '',
          title: title,
          author: author,
          description: description,
          categoryId: selectedCategoryId!,
          rating: rating,
          image: imageUrl ?? '',
          isAvailable: isAvailable,
          price: 0.0,
        ),
      );

      setState(() => _isUploadingImage = false);
      Navigator.pop(context);
    };
  }
}
