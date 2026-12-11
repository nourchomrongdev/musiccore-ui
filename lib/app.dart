//package
export 'package:flutter/material.dart' hide RepeatMode;
export 'package:flutter/services.dart';
export 'package:flutter_svg/flutter_svg.dart';
export 'package:provider/provider.dart';
export 'dart:async';
export 'dart:convert';
export 'package:shared_preferences/shared_preferences.dart';
// routes
export 'package:frontend/routes/app_routes.dart';
export 'package:frontend/routes/route_generator.dart';

// core UI config
export 'package:frontend/core/constants/app_assets.dart';
export 'package:frontend/core/constants/app_colors.dart';
export 'package:frontend/core/constants/app_strings.dart';
export 'package:frontend/core/constants/app_translations.dart';
export 'package:frontend/controller/theme/theme_controller.dart';
export 'package:frontend/controller/language/language_controller.dart';
export 'package:frontend/controller/connectivity/connectivity_controller.dart';
export 'package:frontend/controller/auth/auth_controller.dart';
export 'package:frontend/controller/auth/login_controller.dart';
export 'package:frontend/controller/auth/social_auth_controller.dart';
export 'package:frontend/controller/auth/register_controller.dart';
export 'package:frontend/controller/auth/password_controller.dart';
export 'package:frontend/controller/home/home_controller.dart';
export 'package:frontend/controller/about/about_controller.dart';
export 'package:frontend/controller/upload/upload_controller.dart';
export 'package:frontend/controller/playback/playback_controller.dart';
export 'package:frontend/controller/search/search_controller.dart';

// screens
export 'package:frontend/screens/splash/splash_screen.dart';
export 'package:frontend/screens/auth/login_screen.dart';
export 'package:frontend/screens/auth/username_screen.dart';
export 'package:frontend/screens/auth/forget_password_screen.dart';
export 'package:frontend/screens/auth/verify_code_screen.dart';
export 'package:frontend/screens/auth/reset_password_screen.dart';
export 'package:frontend/screens/auth/register_screen.dart';
export 'package:frontend/screens/home/home_screen.dart';
export 'package:frontend/screens/upload/upload_screen.dart';
export 'package:frontend/screens/upload/upload_form_screen.dart';
export 'package:frontend/screens/upload/show_all_screen.dart';
export 'package:frontend/screens/album/album_screen.dart';
export 'package:frontend/screens/album/album_form_screen.dart';
export 'package:frontend/screens/album/album_details_screen.dart';
export 'package:frontend/screens/home/player_screen.dart';
export 'package:frontend/screens/home/shared_track_screen.dart';
export 'package:frontend/screens/home/station_details_screen.dart';
export 'package:frontend/screens/home/artist_details_screen.dart';
export 'package:frontend/screens/home/discovery_screen.dart';
export 'package:frontend/screens/home/genres_screen.dart';
export 'package:frontend/screens/home/recent_screen.dart';
export 'package:frontend/screens/profile/profile_screen.dart';
export 'package:frontend/screens/profile/about_us_screen.dart';
export 'package:frontend/screens/profile/edit_profile_screen.dart';
export 'package:frontend/screens/profile/settings_screen.dart';
export 'package:frontend/screens/profile/security_screen.dart';
export 'package:frontend/screens/profile/update_password_screen.dart';
export 'package:frontend/screens/profile/connected_socials_screen.dart';
export 'package:frontend/screens/profile/account_security_screen.dart';
export 'package:frontend/screens/search/search_screen.dart';

// widgets
export 'package:frontend/widgets/navigation/bottom_nav.dart';
export 'package:frontend/widgets/navigation/adaptive_scaffold.dart';
export 'package:frontend/widgets/home/home_top_chips.dart';
export 'package:frontend/widgets/home/mini_player.dart';
export 'package:frontend/widgets/home/music_card.dart';
export 'package:frontend/widgets/home/radio_card.dart';
export 'package:frontend/widgets/home/station_card.dart';
export 'package:frontend/widgets/navigation/app_drawer.dart';
export 'package:frontend/widgets/common/top_notification.dart';
export 'package:frontend/widgets/common/sliding_text.dart';
export 'package:frontend/widgets/common/app_network_image.dart';
export 'package:frontend/widgets/common/login_required_widget.dart';
export 'package:frontend/widgets/common/music_core_logo.dart';
export 'package:frontend/widgets/common/responsive_container.dart';
export 'package:frontend/widgets/common/responsive_layout.dart';
export 'package:frontend/widgets/common/glass_container.dart';

export 'package:frontend/widgets/upload/upload_banner.dart';
export 'package:frontend/widgets/upload/upload_cover_card.dart';
export 'package:frontend/widgets/upload/upload_audio_card.dart';
export 'package:frontend/widgets/upload/track_info_form.dart';
export 'package:frontend/widgets/upload/submit_button.dart';
export 'package:frontend/widgets/upload/create_menu_sheet.dart';
export 'package:frontend/widgets/album/my_albums_list.dart';
export 'package:frontend/widgets/skeletons/media_item_skeleton.dart';
export 'package:frontend/widgets/skeletons/album_detail_skeleton.dart';
export 'package:frontend/widgets/home/station_skeleton.dart';
export 'package:frontend/widgets/skeletons/app_skeleton.dart';

// services
export 'package:frontend/services/home_service.dart';
export 'package:frontend/services/search_service.dart';
export 'package:frontend/services/api_service.dart';
export 'package:frontend/services/about_service.dart';
export 'package:frontend/services/auth_service.dart';
export 'package:frontend/services/audio_handler.dart';

// config (OK)
export 'package:frontend/config/api_config.dart';

//utils
export 'package:frontend/utils/api_client.dart';
export 'package:frontend/utils/logger.dart';
export 'package:frontend/utils/helpers.dart';
export 'package:frontend/utils/music_color_helper.dart';
