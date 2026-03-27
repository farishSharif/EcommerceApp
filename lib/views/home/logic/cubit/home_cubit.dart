import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:e_commerce_app_supabase/core/functions/api_services.dart';
import 'package:e_commerce_app_supabase/core/models/product_model/favorite_product.dart';
import 'package:e_commerce_app_supabase/core/models/product_model/product_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeCubitInitial());

  final ApiServices _apiServices = ApiServices();
  final String userId = Supabase.instance.client.auth.currentUser!.id;

  List<ProductModel> products = [];

  /// 🧩 Get list of all products
  Future<void> getProducts() async {
    emit(GetDataLoading());
    try {
      final response = await _apiServices.getData(
        "products_table?select=*,favorite_products(*),purchase_table(*)",
      );

      products = (response.data as List)
          .map((product) => ProductModel.fromJson(product))
          .toList();

      // 🩶 After getting product data, update the favorites list
      favoriteProducts.clear();
      favoriteProductList.clear();
      getFavoriteProducts();

      emit(GetDataSuccess(products));
    } catch (e) {
      // log("❌ Error fetching products: $e");
      emit(GetDataFailure(e.toString()));
    }
  }

  /// 🔍 Search by keyword
  void searchProducts(String query) {
    emit(SearchLoading());

    if (query.trim().isEmpty) {
      emit(SearchSuccess([]));
      return;
    }

    final lowerQuery = query.toLowerCase();
    final results = products.where((p) {
      final name = (p.productName ?? '').toLowerCase();
      return name.contains(lowerQuery);
    }).toList();

    emit(SearchSuccess(results));
  }

  /// ❌ Clear search results
  void clearSearch() {
    emit(SearchCleared());
  }

  /// 🏷️ Filter products by category
  void searchByCategory(String category) {
    emit(CategoryFilterLoading());

    if (category.trim().isEmpty) {
      emit(CategoryFilterSuccess(products));
      return;
    }

    final lowerCategory = category.trim().toLowerCase();
    final filtered = products.where((p) {
      final productCategory = (p.category ?? '').trim().toLowerCase();
      return productCategory == lowerCategory;
    }).toList();

    emit(CategoryFilterSuccess(filtered));
  }

  /// ❤️ Add product to favorites list
  Map<String, bool> favoriteProducts = {};
  // "product_id" : true
  // add To Favorite
  Future<void> addToFavorite(String productId) async {
    emit(addToFavoriteLoading());
    try {
      await _apiServices.postData("favorite_products", {
        "is_favorite": true,
        "for_user": userId,
        "for_product": productId,
      });
      favoriteProducts.addAll({productId: true});

      // Update favoriteProductList
      final product = products.firstWhere(
        (p) => p.productId == productId,
        orElse: () => products.first,
      );
      if (!favoriteProductList.contains(product)) {
        favoriteProductList.add(product);
      }

      emit(addToFavoriteSuccess());
    } catch (e) {
      log(e.toString());
      emit(addToFavoriteFailure());
    }
  }

  /// 🧠 Check if a product is favorited
  bool checkIsFavorite(String productId) {
    return favoriteProducts.containsKey(productId);
  }

  /// remove From Favorite
  Future<void> removeFromFavorite(String productId) async {
    emit(removeFromFavoriteLoading());
    try {
      await _apiServices.deleteData(
        "favorite_products?for_user=eq.$userId&for_product=eq.$productId",
      );
      favoriteProducts.removeWhere((key, value) => key == productId);

      // Update favoriteProductList
      favoriteProductList.removeWhere((p) => p.productId == productId);

      emit(removeFromFavoriteSuccess());
    } catch (e) {
      log(e.toString());
      emit(removeFromFavoriteFailure());
    }
  }

  // get favorite products
  List<ProductModel> favoriteProductList = [];
  Future<void> getFavoriteProducts() async {
    emit(GetDataLoading());
    favoriteProductList.clear();
    favoriteProducts.clear();

    try {
      // 🔄 Re-fetch data from Supabase (don't use old products list)
      final response = await _apiServices.getData(
        "favorite_products?select=for_product(*),*&for_user=eq.$userId",
      );

      for (var favorite in response.data as List) {
        if (favorite['for_product'] != null) {
          final product = ProductModel.fromJson(favorite['for_product']);
          favoriteProductList.add(product);
          favoriteProducts[product.productId!] = true;
        }
      }

      emit(GetDataSuccess(favoriteProductList));
    } catch (e) {
      log("❌ Error fetching favorites: $e");
      emit(GetDataFailure(e.toString()));
    }
  }
}
