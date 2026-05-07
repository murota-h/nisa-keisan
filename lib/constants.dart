import 'package:flutter/material.dart';

class AppColors {
  static const bg       = Color(0xFF04081A);
  static const panel    = Color(0x0FFFFFFF);
  static const border   = Color(0x24FFFFFF);
  static const green    = Color(0xFF2DD4BF);
  static const blue     = Color(0xFF60A5FA);
  static const pink     = Color(0xFFF472B6);
  static const gold     = Color(0xFFFBBF24);
  static const purple   = Color(0xFFC4B5FD);
  static const red      = Color(0xFFF87171);
  static const textPrim = Color(0xFFFFFFFF);
  static const textSub  = Color(0xFFCBD5E1);
  static const textMute = Color(0xFF94A3B8);
  static const textDim  = Color(0xFF64748B);
}

const int nisaLimit      = 6000000;
const int nisaMonthlyMax = 100000;
const double taxRate     = 0.20315;
const double defaultRate = 7.0;

const List<int> monthlyPresets = [1000, 3000, 5000, 10000, 30000, 50000, 100000];
const List<int> yearOptions    = [10, 20, 30, 40];
