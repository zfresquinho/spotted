import 'package:flutter/material.dart';

/// Cores e tema da app. Ajustar aos valores finais do guia de estilo (Figma).
class Tema {
  static const Color fundo = Color(0xFF0E0B1A);
  static const Color superficie = Color(0xFF1B1630);
  static const Color destaque = Color(0xFFB57BFF); // cor da marca
  static const Color seguranca = Color(0xFFFF9F43); // avisos de consumo
  static const Color rosa = Color(0xFFFF3392);
  static const Color campo = Color(0xFF1A1727); // fundo dos inputs
  static const Color borda = Color(0xFF2C2840); // contorno dos inputs
  static const Color textoSecundario = Color(0xFFA7A2B8);

  static ThemeData get escuro => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: fundo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: destaque,
          brightness: Brightness.dark,
          surface: superficie,
        ),
        // Campos de texto: fundo escuro, cantos redondos, borda subtil
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: campo,
          hintStyle: const TextStyle(color: textoSecundario, fontSize: 16),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: borda),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: rosa, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
          ),
        ),

// Checkbox: rosa quando marcada, só contorno quando não
        checkboxTheme: CheckboxThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          side: const BorderSide(color: borda, width: 1.5),
          fillColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? rosa
                : Colors.transparent,
          ),
          checkColor: WidgetStateProperty.all(Colors.white),
        ),

// Botão principal: rosa, largura total, cantos redondos
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: rosa,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(56),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        // Calendário (data de nascimento) com o aspeto da Spotted em vez do
        // Material genérico: fundo escuro, dia escolhido em rosa, cantos redondos.
        datePickerTheme: DatePickerThemeData(
          backgroundColor: superficie,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: borda),
          ),
          headerBackgroundColor: fundo,
          headerForegroundColor: Colors.white,
          headerHelpStyle: const TextStyle(
              color: textoSecundario, letterSpacing: 1.2, fontSize: 12),
          headerHeadlineStyle:
              const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          weekdayStyle: const TextStyle(color: textoSecundario),
          dayForegroundColor: WidgetStateProperty.resolveWith(
              (estados) => estados.contains(WidgetState.selected)
                  ? Colors.white
                  : estados.contains(WidgetState.disabled)
                      ? borda
                      : Colors.white),
          dayBackgroundColor: WidgetStateProperty.resolveWith((estados) =>
              estados.contains(WidgetState.selected) ? rosa : null),
          todayForegroundColor: WidgetStateProperty.resolveWith((estados) =>
              estados.contains(WidgetState.selected) ? Colors.white : rosa),
          todayBackgroundColor: WidgetStateProperty.resolveWith((estados) =>
              estados.contains(WidgetState.selected) ? rosa : null),
          todayBorder: const BorderSide(color: rosa),
          yearForegroundColor: WidgetStateProperty.resolveWith((estados) =>
              estados.contains(WidgetState.selected)
                  ? Colors.white
                  : Colors.white70),
          yearBackgroundColor: WidgetStateProperty.resolveWith((estados) =>
              estados.contains(WidgetState.selected) ? rosa : null),
          dividerColor: borda,
          cancelButtonStyle:
              TextButton.styleFrom(foregroundColor: textoSecundario),
          confirmButtonStyle: TextButton.styleFrom(
              foregroundColor: rosa,
              textStyle: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        // Diálogos: cartão escuro, cantos redondos, borda subtil (como os cartões da app)
        dialogTheme: DialogThemeData(
          backgroundColor: superficie,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: borda),
          ),
          titleTextStyle: const TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          contentTextStyle:
              const TextStyle(color: textoSecundario, fontSize: 15),
        ),
        // Botões de texto (Cancelar, Guardar, Publicar…): cor da marca, a negrito
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: destaque,
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
}
