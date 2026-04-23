// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Restaurant _$RestaurantFromJson(Map<String, dynamic> json) => Restaurant(
      id: json['id'] as String,
      name: json['name'] as String,
      logoUrl: json['logoUrl'] as String?,
      cuisines:
          (json['cuisines'] as List<dynamic>).map((e) => e as String).toList(),
      rating: (json['rating'] as num).toDouble(),
      deliveryFeeKobo: (json['deliveryFeeKobo'] as num).toInt(),
      estimatedMinutes: (json['estimatedMinutes'] as num).toInt(),
      isOpen: json['isOpen'] as bool,
    );

Map<String, dynamic> _$RestaurantToJson(Restaurant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'logoUrl': instance.logoUrl,
      'cuisines': instance.cuisines,
      'rating': instance.rating,
      'deliveryFeeKobo': instance.deliveryFeeKobo,
      'estimatedMinutes': instance.estimatedMinutes,
      'isOpen': instance.isOpen,
    };

RestaurantListResponse _$RestaurantListResponseFromJson(
        Map<String, dynamic> json) =>
    RestaurantListResponse(
      data: (json['data'] as List<dynamic>)
          .map((e) => Restaurant.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: Pagination.fromJson(json['meta'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RestaurantListResponseToJson(
        RestaurantListResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
      'meta': instance.meta,
    };

MenuCategory _$MenuCategoryFromJson(Map<String, dynamic> json) => MenuCategory(
      id: json['id'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$MenuCategoryToJson(MenuCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
    };

FoodMenuItem _$FoodMenuItemFromJson(Map<String, dynamic> json) => FoodMenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      priceKobo: (json['priceKobo'] as num).toInt(),
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String?,
      isAvailable: json['isAvailable'] as bool,
    );

Map<String, dynamic> _$FoodMenuItemToJson(FoodMenuItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'priceKobo': instance.priceKobo,
      'imageUrl': instance.imageUrl,
      'category': instance.category,
      'isAvailable': instance.isAvailable,
    };

MenuItemListResponse _$MenuItemListResponseFromJson(
        Map<String, dynamic> json) =>
    MenuItemListResponse(
      items: (json['items'] as List<dynamic>)
          .map((e) => FoodMenuItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MenuItemListResponseToJson(
        MenuItemListResponse instance) =>
    <String, dynamic>{
      'items': instance.items,
    };

RestaurantDetailResponse _$RestaurantDetailResponseFromJson(
        Map<String, dynamic> json) =>
    RestaurantDetailResponse(
      restaurant:
          Restaurant.fromJson(json['restaurant'] as Map<String, dynamic>),
      categories: (json['categories'] as List<dynamic>)
          .map((e) => MenuCategory.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RestaurantDetailResponseToJson(
        RestaurantDetailResponse instance) =>
    <String, dynamic>{
      'restaurant': instance.restaurant,
      'categories': instance.categories,
    };

Review _$ReviewFromJson(Map<String, dynamic> json) => Review(
      id: json['id'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      createdAt: json['createdAt'] as String,
    );

Map<String, dynamic> _$ReviewToJson(Review instance) => <String, dynamic>{
      'id': instance.id,
      'rating': instance.rating,
      'comment': instance.comment,
      'createdAt': instance.createdAt,
    };

ReviewsResponse _$ReviewsResponseFromJson(Map<String, dynamic> json) =>
    ReviewsResponse(
      data: (json['data'] as List<dynamic>)
          .map((e) => Review.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: Pagination.fromJson(json['meta'] as Map<String, dynamic>),
      averageRating: (json['averageRating'] as num).toDouble(),
    );

Map<String, dynamic> _$ReviewsResponseToJson(ReviewsResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
      'meta': instance.meta,
      'averageRating': instance.averageRating,
    };

FoodSearchResponse _$FoodSearchResponseFromJson(Map<String, dynamic> json) =>
    FoodSearchResponse(
      restaurants: (json['restaurants'] as List<dynamic>)
          .map((e) => Restaurant.fromJson(e as Map<String, dynamic>))
          .toList(),
      items: (json['items'] as List<dynamic>)
          .map((e) => FoodMenuItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FoodSearchResponseToJson(FoodSearchResponse instance) =>
    <String, dynamic>{
      'restaurants': instance.restaurants,
      'items': instance.items,
    };
