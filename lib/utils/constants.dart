// lib/utils/constants.dart
import 'package:flutter/material.dart';

/// API host
/// - For Android emulator: use 10.0.2.2 (maps to host PC localhost)
///   e.g. 'http://10.0.2.2:85/iphone_api_store/api'
/// - For a real device on same Wi-Fi, use your PC LAN IP:
///   e.g. 'http://192.168.1.100:85/iphone_api_store/api'
const String kApiHost = 'http://10.0.2.2:85/iphone_api_store/api';

/// Color palette (you provided these; change if you want a different look)
const Color kPrimaryColor = Color(0xFFEFBF6B); // accent (yellow-ish)
const Color kAccentColor = Color(0xFFFF6B8A);  // pink accent
const Color kCardColor = Color(0xFFFFFFFF);
const Color kBackgroundColor = Color(0xFFF7F6FB);
const Color kMutedText = Color(0xFF8A8A9B);

/// Text styles
const TextStyle kTitleStyle = TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.black87);
const TextStyle kSubtitleStyle = TextStyle(fontSize: 14, color: kMutedText);
const TextStyle kPriceStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kPrimaryColor);

/// Small helper
const double kCardRadius = 14.0;
