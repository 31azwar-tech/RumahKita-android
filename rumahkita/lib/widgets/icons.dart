import 'package:flutter/material.dart';

/// Memetakan nama ikon dari data (mis. 'restaurant', 'cart') ke IconData.
/// Nama-nama ini berasal dari kategori & modul di sumber asli.
IconData rkIcon(String name) {
  switch (name) {
    case 'home':
      return Icons.home_outlined;
    case 'wallet':
      return Icons.account_balance_wallet_outlined;
    case 'calendar':
      return Icons.calendar_today_outlined;
    case 'grid':
      return Icons.grid_view_outlined;
    case 'settings':
      return Icons.settings_outlined;
    case 'check':
      return Icons.check;
    case 'plus':
      return Icons.add;
    case 'bell':
      return Icons.notifications_outlined;
    case 'build':
      return Icons.build_outlined;
    case 'heart':
      return Icons.favorite_outline;
    case 'book':
      return Icons.menu_book_outlined;
    case 'edit':
      return Icons.edit_outlined;
    case 'trending':
      return Icons.trending_up;
    case 'savings':
      return Icons.savings_outlined;
    case 'sparkle':
      return Icons.auto_awesome_outlined;
    case 'restaurant':
      return Icons.restaurant_outlined;
    case 'cart':
      return Icons.shopping_cart_outlined;
    case 'movie':
      return Icons.movie_outlined;
    case 'car':
      return Icons.directions_car_outlined;
    case 'bolt':
      return Icons.bolt_outlined;
    case 'bag':
      return Icons.shopping_bag_outlined;
    case 'gift':
      return Icons.card_giftcard_outlined;
    case 'location':
      return Icons.location_on_outlined;
    case 'sun':
      return Icons.wb_sunny_outlined;
    case 'cloud':
      return Icons.cloud_outlined;
    case 'rain':
      return Icons.grain_outlined;
    case 'camera':
      return Icons.photo_camera_outlined;
    case 'inbox':
      return Icons.inbox_outlined;
    case 'dice':
      return Icons.casino_outlined;
    case 'chat':
      return Icons.chat_bubble_outline;
    case 'users':
      return Icons.group_outlined;
    case 'user':
      return Icons.person_outline;
    case 'eye':
      return Icons.visibility_outlined;
    case 'eyeoff':
      return Icons.visibility_off_outlined;
    case 'logout':
      return Icons.logout;
    case 'moon':
      return Icons.dark_mode_outlined;
    case 'trash':
      return Icons.delete_outline;
    case 'clock':
      return Icons.schedule_outlined;
    case 'repeat':
      return Icons.repeat;
    case 'hourglass':
      return Icons.hourglass_empty;
    case 'plane':
      return Icons.flight_outlined;
    case 'walk':
      return Icons.directions_walk_outlined;
    default:
      return Icons.circle_outlined;
  }
}

/// Ikon transport untuk segmen trip.
IconData transportIcon(String t) {
  switch (t) {
    case 'pesawat':
      return Icons.flight_outlined;
    case 'jalan':
      return Icons.directions_walk_outlined;
    case 'motor':
      return Icons.two_wheeler_outlined;
    default:
      return Icons.directions_car_outlined;
  }
}
