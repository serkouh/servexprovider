import 'package:flutter/material.dart';
import 'package:servicexprovider/locale/base_language.dart';

extension ContextExt on BuildContext {
  Languages get translate => Languages.of(this);
}
