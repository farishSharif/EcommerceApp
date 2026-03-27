import 'package:supabase/supabase.dart';
import 'dart:io';

const String supabaseUrl = 'https://kwaxsahnzxivduvmdlnx.supabase.co';
const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt3YXhzYWhuenhpdmR1dm1kbG54Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM2MjQ5NjgsImV4cCI6MjA4OTIwMDk2OH0.z_g6bJI99_EALFNLbEOorZg_hXdYvNBZRlaGBRWjwXA';

void main() async {
  print('Initializing Supabase client...');
  final client = SupabaseClient(supabaseUrl, anonKey);

  print('Testing: AdminCubit.loadProducts (using user auth)...');
  try {
    // Just test public fetch first
    final responseAdmin = await client.from('products_table').select('*').order('created_at', ascending: false);
    print('Products fetched for AdminCubit: ' + (responseAdmin as List).length.toString());
    if ((responseAdmin as List).isNotEmpty) {
      print('First product: ' + responseAdmin.first.toString());
    }
  } catch (e) {
    print('AdminCubit fetch error: ' + e.toString());
  }

  print('Testing: AdminCubit.createProduct ...');
  try {
    // Attempt to create a dummy product without auth (should fail if RLS works, but let's test)
    print('Inserting dummy product...');
    final insertRes = await client.from('products_table').insert({
      'product_name': 'Test Product',
      'price': '100',
      'description': 'Test Description',
      'category': 'Men',
      'image_url': 'http://example.com/image.png'
    }).select();
    print('Inserted product: ' + insertRes.toString());
  } catch (e) {
    print('Insert error: ' + e.toString());
  }

  print('Testing: HomeCubit.getProducts (with joins)...');
  try {
    final responseHome = await client.from('products_table').select('*,favorite_products(*),purchase_table(*)');
    print('Products fetched for HomeCubit: ' + (responseHome as List).length.toString());
  } catch (e) {
    print('HomeCubit fetch error: ' + e.toString());
  }

  print('Finished testing.');
  exit(0);
}
