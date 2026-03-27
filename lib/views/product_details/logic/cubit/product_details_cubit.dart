import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:e_commerce_app_supabase/core/functions/api_services.dart';
import 'package:e_commerce_app_supabase/views/auth/login/logic/cubit/authentication_cubit.dart';
import 'package:e_commerce_app_supabase/views/product_details/logic/models/rate_models.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit() : super(ProductDetailsInitial());
  final ApiServices _apiServices = ApiServices();
  String userID = Supabase.instance.client.auth.currentUser!.id;
  List<RateModels> rates = [];
  int averageRate = 0;
  int userRate = 5;
  bool isFavorite = false; // Variable to store local favorite status

  // Check product's favorite status
  Future<void> checkFavoriteStatus({required String productId}) async {
    try {
      // 🔹 Query database to check
      Response response = await _apiServices.getData(
        "favorite_products?select=*&for_user=eq.$userID&for_product=eq.$productId",
      );
      // If response.data is not empty → Product is favorited
      isFavorite = (response.data as List).isNotEmpty;

      emit(FavoriteStatusChanged(isFavorite)); // Update UI
    } catch (e) {
      log("Error checking favorite status: $e");
    }
  }

  // Add to favorites
  Future<void> addToFavorite(String productId) async {
    emit(AddToFavoriteLoading());
    try {
      await _apiServices.postData("favorite_products", {
        "is_favorite": true,
        "for_user": userID,
        "for_product": productId,
      });
      isFavorite = true;
      emit(AddToFavoriteSuccess());
    } catch (e) {
      log(e.toString());
      emit(AddToFavoriteFailure());
    }
  }

  // Remove from favorites
  Future<void> removeFromFavorite(String productId) async {
    emit(RemoveFromFavoriteLoading());
    try {
      await _apiServices.deleteData(
        "favorite_products?for_user=eq.$userID&for_product=eq.$productId",
      );
      isFavorite = false;
      emit(RemoveFromFavoriteSuccess());
    } catch (e) {
      log(e.toString());
      emit(RemoveFromFavoriteFailure());
    }
  }

  Future<void> getRates({required String productId}) async {
    emit(GetRateLoading());
    try {
      // Send GET request to "rates_table" in Supabase
      // Get all records with "for_product" matching current productId
      Response response = await _apiServices.getData(
        "rates_table?select=*&for_product=eq.$productId",
      );

      // Iterate through each rating in response and convert to RateModels
      for (var rate in response.data) {
        rates.add(RateModels.fromJson(rate));
      }
      // Call function to calculate average star rating of all reviews
      _getAverageRate();
      // Filter list of ratings for the current user (by Supabase userId)
      _getUserRate();

      // 🔹 Check favorite status after loading ratings
      await checkFavoriteStatus(productId: productId);

      emit(GetRateSuccess()); // Success → UI can be displayed
    } catch (e) {
      // If error → emit error state
      emit(GetRateFailure());
    }
  }

  _getUserRate() {
    List<RateModels> userRates = rates.where((rate) {
      return rate.forUser == userID;
    }).toList();
    // If current user has rated before => get the stars they gave
    if (userRates.isNotEmpty) {
      userRate = userRates[0].rate!;
      //   userRate is the "rate" of the currentUser only,
      //   while averageRate is the average "rate" of everyone.
    }
    return userRates;
  }

  // Average star rating (averageRate)
  void _getAverageRate() {
    for (var userRate in rates) {
      if (userRate.rate != null) {
        averageRate += userRate.rate!;
      }
    }
    if (rates.isNotEmpty) {
      averageRate = averageRate ~/ rates.length;
    }
  }

  bool _isUserRateExist({required String productId}) {
    for (var rate in rates) {
      if (rate.forUser == userID && rate.forProduct == productId) {
        return true;
      }
    }
    return false;
  }

  // add or update user rate
  Future<void> addOrUpdateUserRate({
    required String productId,
    required Map<String, dynamic> data,
  }) async {
    //user rate exist ==> update for user rate
    //user doesn't exits ==> add rate
    String path = "rates_table?for_user=eq.$userID&for_product=eq.$productId";
    emit(AddOrUpdateRateLoading());
    try {
      if (_isUserRateExist(productId: productId)) {
        //patch rate
        await _apiServices.patchData(path, data);
      } else {
        // post Rate(),
        await _apiServices.postData(path, data);
      }
      emit(AddOrUpdateRateSuccess());
    } catch (e) {
      log(e.toString());
      emit(AddOrUpdateRateFailure());
    }
  }

  // add Comment
  Future<void> addComment({required Map<String, dynamic> data}) async {
    emit(AddCommentLoading());
    try {
      await _apiServices.postData("comments_table", data);
      emit(AddCommentSuccess());
    } catch (e) {
      log(e.toString());
      emit(AddCommentFailure());
    }
  }
}
