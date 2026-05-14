import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/supabase_image_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Tab state
  String _currentTab = 'dashboard'; // 'dashboard' or 'products'

  // Product management state
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  Uint8List? pickedImageBytes;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _logout() async {
    await _auth.signOut();
    Navigator.of(context).pushReplacementNamed('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14171C),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 220,
            height: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF181C23),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
            ),
            child: Column(
              children: [
                const SizedBox(height: 32),
                Row(
                  children: [
                    const SizedBox(width: 18),
                    Image.asset(
                      'assets/banners/techhubnexus.png',
                      width: 36,
                      height: 36,
                      errorBuilder:
                          (_, __, ___) =>
                              Icon(Icons.dashboard, color: Color(0xFF00D1FF)),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'TechHub Admin',
                      style: TextStyle(
                        color: Color(0xFF00D1FF),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                _adminNavItem(Icons.dashboard, 'Dashboard', selected: _currentTab == 'dashboard', onTap: () => setState(() => _currentTab = 'dashboard')),
                _adminNavItem(Icons.people, 'Users', badge: 12),
                _adminNavItem(Icons.shopping_bag, 'Products', selected: _currentTab == 'products', onTap: () => setState(() => _currentTab = 'products')),
                _adminNavItem(Icons.notifications, 'Notifications', badge: 3),
                _adminNavItem(Icons.settings, 'Settings'),
                _adminNavItem(Icons.bar_chart, 'Logs & Reports'),
                // Add Product button (admin only, in sidebar)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.add, color: Color(0xFF00D1FF)),
                      label: const Text(
                        'Add Product',
                        style: TextStyle(
                          color: Color(0xFF00D1FF),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF232A34),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(color: Color(0xFF00D1FF)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => _AddProductDialog(),
                        );
                      },
                    ),
                  ),
                ),
                const Spacer(),
                _adminNavItem(Icons.logout, 'Logout', onTap: _logout),
                const SizedBox(height: 24),
              ],
            ),
          ),
          // Main content
          Expanded(
            child: Container(
              color: const Color(0xFF181C23),
              child: Column(
                children: [
                  // Top bar
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFF232A34),
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 4),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'Dashboard',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 320,
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search anything... ',
                              hintStyle: const TextStyle(
                                color: Color(0xFF6C7A89),
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Color(0xFF00D1FF),
                              ),
                              filled: true,
                              fillColor: const Color(0xFF181C23),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 0,
                                horizontal: 16,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Stack(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.notifications,
                                color: Color(0xFF00D1FF),
                              ),
                              onPressed: () {},
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.redAccent,
                                  shape: BoxShape.circle,
                                ),
                                child: const Text(
                                  '3',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(
                          backgroundColor: const Color(0xFF00D1FF),
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Admin',
                          style: TextStyle(color: Colors.white),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFF6C7A89),
                        ),
                      ],
                    ),
                  ),
                  // Dashboard or Products view
                  Expanded(
                    child: _currentTab == 'dashboard' ? _buildDashboard() : _buildProductsTab(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 32,
        mainAxisSpacing: 32,
        childAspectRatio: 2.2,
        children: [
          _dashboardCard(
            Icons.person,
            'Total Users',
            '12,845',
            '+12.5%',
            Colors.blue,
          ),
          _dashboardCard(
            Icons.people,
            'Active Users',
            '8,932',
            '+8.2%',
            Colors.green,
          ),
          _dashboardCard(
            Icons.shopping_bag,
            'Products',
            '1,234',
            '+23.1%',
            Colors.purple,
          ),
          _dashboardCard(
            Icons.attach_money,
            'Revenue',
            '₱1,200,000',
            '+5.7%',
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTab() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Manage Products',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                icon: const Icon(Icons.delete_forever),
                label: const Text('Delete All Products'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                onPressed: () => _showDeleteAllConfirm(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No products found',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                final products = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    try {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF232A34),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)],
                        ),
                        child: Row(
                          children: [
                            if (product.get('imageUrl') != null && (product.get('imageUrl') as String).isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  product.get('imageUrl'),
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 80,
                                    height: 80,
                                    color: Colors.grey[700],
                                    child: const Icon(Icons.image_not_supported),
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: Colors.grey[700],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.image_not_supported),
                              ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.get('name') ?? 'Unnamed',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product.get('brand') ?? 'No brand',
                                    style: const TextStyle(
                                      color: Color(0xFF6C7A89),
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '₱${product.get('price')?.toString() ?? '0'}',
                                    style: const TextStyle(
                                      color: Color(0xFF00D1FF),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => _showDeleteConfirm(product.id, (product.get('name') ?? 'Unnamed') as String),
                            ),
                          ],
                        ),
                      );
                    } catch (e) {
                      debugPrint('Error rendering product card: $e');
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF232A34),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.grey[700],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.error),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Product Load Error',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'ID: ${product.id}',
                                    style: const TextStyle(
                                      color: Color(0xFF6C7A89),
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    e.toString(),
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 12,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => _showDeleteConfirm(product.id, 'Product'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteConfirm(String productId, String productName) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "$productName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(context);
              
              // Show loading
              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const AlertDialog(
                  content: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              );
              
              try {
                final user = _auth.currentUser;
                if (user == null) {
                  throw Exception('Not signed in');
                }
                
                debugPrint('Current user: ${user.uid}');
                
                // Verify user is admin before attempting delete
                final userDoc = await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .get()
                    .timeout(const Duration(seconds: 5));
                
                final roleData = userDoc.data();
                debugPrint('User role data: $roleData');
                
                final isAdmin = (roleData?['role'] == 'admin') || (roleData?['isAdmin'] == true);
                debugPrint('Is admin: $isAdmin');
                
                if (!isAdmin) {
                  throw Exception('Only admins can delete products');
                }
                
                debugPrint('Attempting to delete product: $productId');
                
                // Try delete with short timeout
                await Future.any([
                  FirebaseFirestore.instance
                      .collection('products')
                      .doc(productId)
                      .delete(),
                  Future.delayed(const Duration(seconds: 5), () => throw TimeoutException('Delete took too long - check Firestore rules'))
                ]);
                
                debugPrint('Delete succeeded for product: $productId');
                
                if (!mounted) return;
                Navigator.pop(context); // close loading dialog
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Product deleted successfully')),
                  );
                }
              } on FirebaseException catch (e) {
                if (!mounted) return;
                Navigator.pop(context); // close loading dialog
                debugPrint('Firestore error deleting product: ${e.code} - ${e.message}');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Firestore error: ${e.code}\n${e.message}')),
                  );
                }
              } catch (e) {
                if (!mounted) return;
                Navigator.pop(context); // close loading dialog
                debugPrint('Error deleting product: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Delete failed: $e')),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteAllConfirm() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Products'),
        content: const Text('Are you sure you want to delete ALL products? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(context);
              
              // Show loading
              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const AlertDialog(
                  content: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              );
              
              try {
                final user = _auth.currentUser;
                if (user == null) {
                  throw Exception('Not signed in');
                }
                
                // Verify user is admin before attempting delete
                final userDoc = await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .get();
                final isAdmin = (userDoc.data()?['role'] == 'admin') || (userDoc.data()?['isAdmin'] == true);
                
                if (!isAdmin) {
                  throw Exception('Only admins can delete products');
                }
                
                debugPrint('Fetching all products for batch delete...');
                final snapshot = await FirebaseFirestore.instance
                    .collection('products')
                    .get()
                    .timeout(const Duration(seconds: 10));
                debugPrint('Found ${snapshot.docs.length} products to delete');
                
                final batch = FirebaseFirestore.instance.batch();
                for (final doc in snapshot.docs) {
                  batch.delete(doc.reference);
                }
                
                await batch.commit().timeout(const Duration(seconds: 15));
                debugPrint('Batch delete succeeded');
                
                if (!mounted) return;
                Navigator.pop(context); // close loading dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All products deleted successfully')),
                );
              } on FirebaseException catch (e) {
                if (!mounted) return;
                Navigator.pop(context); // close loading dialog
                debugPrint('Firestore error batch deleting: ${e.code} - ${e.message}');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Firebase error: ${e.code} - ${e.message}')),
                );
              } catch (e) {
                if (!mounted) return;
                Navigator.pop(context); // close loading dialog
                debugPrint('Error batch deleting products: $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to delete all products: $e')),
                );
              }
            },
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  Widget _adminNavItem(
    IconData icon,
    String label, {
    bool selected = false,
    int? badge,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF232A34) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? const Color(0xFF00D1FF) : Colors.white,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? const Color(0xFF00D1FF) : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$badge',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardCard(
    IconData icon,
    String label,
    String value,
    String change,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF232A34),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF6C7A89),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                change,
                style: const TextStyle(
                  color: Color(0xFF00D1FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddProductDialog extends StatefulWidget {
  @override
  __AddProductDialogState createState() => __AddProductDialogState();
}

class __AddProductDialogState extends State<_AddProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  File? _pickedImage;
  Uint8List? _pickedImageBytes;
  bool _isSubmitting = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    if (kIsWeb) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _pickedImageBytes = bytes;
        _pickedImage = null;
      });
    } else {
      setState(() {
        _pickedImage = File(pickedFile.path);
        _pickedImageBytes = null;
      });
    }
  }

  Future<void> _submitProduct() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(const SnackBar(content: Text('Adding product...')));

    setState(() {
      _isSubmitting = true;
    });

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw StateError('No signed-in user found. Please sign in again.');
      }

      // Create product first (without image). This guarantees a product exists
      // even if image upload fails.
      final data = {
        'name': _nameController.text.trim(),
        'description': _descController.text.trim(),
        'brand': _brandController.text.trim(),
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        'imageUrl': '',
        'isFeatured': true,
        'createdBy': currentUser.uid,
        'createdAt': FieldValue.serverTimestamp(),
      };

      final docRef = await FirebaseFirestore.instance
          .collection('products')
          .add(data)
          .timeout(const Duration(seconds: 20));

      String imageUrl = '';
      if (_pickedImage != null || _pickedImageBytes != null) {
        // Get bytes for upload
        Uint8List bytes;
        if (_pickedImageBytes != null) {
          bytes = _pickedImageBytes!;
        } else {
          bytes = await _pickedImage!.readAsBytes();
        }

        // Use Supabase to upload and get public URL. Use document ID as file name.
        try {
          imageUrl = await SupabaseImageService.instance.uploadProductImage(
            bytes: bytes,
            fileName: '${docRef.id}.jpg',
          );
          // update product with imageUrl
          await FirebaseFirestore.instance.collection('products').doc(docRef.id).update({'imageUrl': imageUrl});
        } catch (e) {
          debugPrint('Supabase upload failed: $e');
          // keep product without image but notify user
          if (mounted) {
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(SnackBar(content: Text('Product created but image upload failed: $e')));
          }
        }
      }

      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(const SnackBar(content: Text('Product added')));
      Navigator.pop(context, true);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text('Firebase ${e.code}: ${e.message ?? 'unknown error'}')),
      );
      debugPrint('Failed to add product (FirebaseException): ${e.code} ${e.message}');
    } on TimeoutException {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('Add product timed out. Check Firestore/Storage rules or network.')),
      );
      debugPrint('Failed to add product: timeout');
    } catch (e) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text('Failed to add product: $e')));
      debugPrint('Failed to add product: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Add Product', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Product Name'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter a product name' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _brandController,
                  decoration: const InputDecoration(labelText: 'Brand'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter a brand' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || value.isEmpty ? 'Please enter a price' : null,
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _pickedImage == null && _pickedImageBytes == null
                        ? const Center(child: Text('Upload Image', style: TextStyle(color: Colors.grey)))
                        : (kIsWeb && _pickedImageBytes != null
                            ? Image.memory(_pickedImageBytes!, fit: BoxFit.cover)
                            : Image.file(_pickedImage!, fit: BoxFit.cover)),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitProduct,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Add Product'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
