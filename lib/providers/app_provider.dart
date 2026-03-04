import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rutic_app/theme/app_theme.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:convert';
import 'dart:async';

import 'package:flutter_dotenv/flutter_dotenv.dart';

// Modelo de mensaje para persistencia
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.text, required this.isUser, required this.timestamp});

  Map<String, dynamic> toJson() => {
    'text': text,
    'isUser': isUser,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    text: json['text'],
    isUser: json['isUser'],
    timestamp: DateTime.parse(json['timestamp']),
  );
}

class AppProvider with ChangeNotifier {
  // Constantes
  static const String _themeKey = 'selected_theme';
  static const String _darkModeKey = 'is_dark_mode';
  static const String _langKey = 'selected_lang';
  static const String _chatKey = 'chat_history';
  static const String _userNameKey = 'user_name';
  static const String _hasActiveChatKey = 'has_active_chat';
  
  // Tu API KEY de Gemini
  // static const String _apiKey = 'AIzaSyCSGSpzv6vdsQpHy75D-P8_lN1CtmsyGsQ'; 
  
  // Estado
  String _currentThemeName = AnxietyReliefTheme.calmBlue;

  bool _isDarkMode = false;
  String _language = 'es'; // 'es' or 'en'
  String? _userName;
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _hasActiveChat = false;
  bool _isConnected = true;
  
  // Connectivity
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  // Gemini
  late GenerativeModel _model;
  ChatSession? _chatSession;

  // Getters
  String get currentThemeName => _currentThemeName;
  bool get isDarkMode => _isDarkMode;
  ThemeData get currentTheme => AnxietyReliefTheme.getThemes(_isDarkMode)[_currentThemeName] ?? AnxietyReliefTheme.getThemes(_isDarkMode)[AnxietyReliefTheme.calmBlue]!;
  String get language => _language;
  String? get userName => _userName;
  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get hasActiveChat => _hasActiveChat;
  bool get isConnected => _isConnected;

  // Constructor: Cargar preferencias
  AppProvider() {
    _loadPreferences();
    _initModel();
    _initConnectivity();
  }

  void _initConnectivity() {
    // Check initial status
    Connectivity().checkConnectivity().then((result) {
      _updateConnectionStatus(result);
    });

    // Listen to changes
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(_updateConnectionStatus);
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    // If any of the results is not none, we are connected
    bool hasConnection = result.any((r) => r != ConnectivityResult.none);
    if (_isConnected != hasConnection) {
      _isConnected = hasConnection;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  void _initModel() {
    // Configuración similar a tu bot.py

    final safetySettings = [
      SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
      SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium),
      SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.medium),
      SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.medium),
    ];

    _model = GenerativeModel(
      model: 'gemini-3.1-flash-lite-preview', // or your desired model name
      apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
      safetySettings: safetySettings,
    );
  }

  // Carga inicial
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Tema
    _currentThemeName = prefs.getString(_themeKey) ?? AnxietyReliefTheme.calmBlue;
    _isDarkMode = prefs.getBool(_darkModeKey) ?? false;
    
    // Idioma
    _language = prefs.getString(_langKey) ?? 'es';
    
    // Usuario
    _userName = prefs.getString(_userNameKey);
    
    // Si hay chat activo
    _hasActiveChat = prefs.getBool(_hasActiveChatKey) ?? false;
    
    if (_hasActiveChat) {
      final List<String>? historyJson = prefs.getStringList(_chatKey);
      if (historyJson != null) {
        _messages = historyJson.map((e) => ChatMessage.fromJson(jsonDecode(e))).toList();
        // NOTA: El SDK de Dart no permite "restaurar" una sesión de chat _chatSession con historial arbitrario fácilmente
        // sin volver a enviar todo.
        // Simularemos la restauración creando una nueva sesión con el historial convertido.
        _restoreGeminiSession();
      }
    }
    
    notifyListeners();
  }

  void _restoreGeminiSession() {

    List<Content> history = [];
    
    // Agregamos la instrucción del sistema como primer turno
    history.add(Content.text(_getSystemInstruction()));
    history.add(Content.model([TextPart("Entendido, estoy listo para ayudar.")]));

    for (var msg in _messages) {
      if (msg.isUser) {
        history.add(Content.text(msg.text));
      } else {
        history.add(Content.model([TextPart(msg.text)]));
      }
    }
    _chatSession = _model.startChat(history: history);
  }

  // -------------------------------------------------------------
  // Lógica de Configuración (Tema/Idioma)
  // -------------------------------------------------------------
  
  void setTheme(String themeName) async {
    _currentThemeName = themeName;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, themeName);
  }toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, _isDarkMode);
  }

  void setLanguage(String langCode) async {
    _language = langCode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, langCode);
  }

  // -------------------------------------------------------------
  // Lógica del Chat
  // -------------------------------------------------------------

  String _getSystemInstruction() {
    if (_language == 'en') {
      return """
      You are a compassionate, empathetic, and calming AI companion designed to help users manage anxiety. 
      Your goals are:
      1. Validate the user's feelings without judgment.
      2. Use grounding techniques (e.g., "5-4-3-2-1 technique", deep breathing) when the user seems panicked.
      3. Keep responses concise, warm, and supportive.
      4. Remember the context of the conversation to build trust.
      """;
    } else {
      return """
      Eres un compañero de IA compasivo, empático y tranquilizador diseñado para ayudar a los usuarios a manejar la ansiedad.
      Tus objetivos son:
      1. Validar los sentimientos del usuario sin juzgar.
      2. Usar técnicas de conexión a tierra (por ejemplo, técnica "5-4-3-2-1", respiración profunda) cuando el usuario parezca en pánico.
      3. Mantener respuestas concisas, cálidas y de apoyo.
      4. Recordar el contexto de la conversación.
      """;
    }
  }

  // Iniciar nuevo chat (Botón Iniciar en Home)
  Future<void> startNewChat() async {
    // Limpiar variables
    _messages = [];
    _userName = null;
    _hasActiveChat = true; // Activo aunque no tengamos nombre aún
    notifyListeners();

    // 1. Iniciar sesión Gemini con instrucción de sistema
    // El SDK de Dart a veces prefiere enviar System Instruction en config, pero para simular bot.py
    // lo haremos como el primer mensaje del historial.
    final systemInstruction = _getSystemInstruction();
    
    _chatSession = _model.startChat(history: [
      Content.text(systemInstruction),
      Content.model([TextPart("Entendido/Understood. Ready to help.")]),
    ]);

    // 2. El Bot envía el PRIMER mensaje automáticamente
    _isLoading = true;
    notifyListeners();
    
    try {
      // Pedimos al modelo que nos salude según el idioma
      final prompt = _language == 'es' 
        ? "Salúdame cálidamente y pregúntame cómo me llamo para comenzar."
        : "Greet me warmly and ask for my name to start.";
      
      final response = await _chatSession!.sendMessage(Content.text(prompt));
      final text = response.text ?? "";
      
      _messages.add(ChatMessage(text: text, isUser: false, timestamp: DateTime.now()));
      _saveChatHistory();
    } catch (e) {
      _messages.add(ChatMessage(text: "Error: ${e.toString()}", isUser: false, timestamp: DateTime.now()));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setUserName(String name) async {
    _userName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
    notifyListeners();

    // Enviar nombre al bot como si el usuario lo hubiera escrito
    // Pero en la UI quizás ya se mostró en un diálogo.
    // Lo agregamos al historial visible para coherencia
    await sendMessage("Me llamo $name", hidden: true); 
    
    // Pedirle al bot que responda al nombre
    /* 
       NOTA: sendMessage agrega al historial del modelo.
       Si "hidden" es true, no lo mostramos en la lista _messages UI,
       pero sí se envía a Gemini para que sepa el nombre.
    */
  }

  Future<void> sendMessage(String text, {bool hidden = false}) async {
    if (text.trim().isEmpty) return;

    if (!hidden) {
      _messages.add(ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));
      notifyListeners();
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await _chatSession!.sendMessage(Content.text(text));
      final reply = response.text ?? "";
      
      _messages.add(ChatMessage(text: reply, isUser: false, timestamp: DateTime.now()));
      _saveChatHistory();
      
    } catch (e) {
       _messages.add(ChatMessage(text: "Error de conexión. Intenta de nuevo.", isUser: false, timestamp: DateTime.now()));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Guardar lista de mensajes
    List<String> list = _messages.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_chatKey, list);
    
    // Marcar que hay chat activo
    await prefs.setBool(_hasActiveChatKey, true);
  }

  Future<void> clearChat() async {
    _messages = [];
    _hasActiveChat = false;
    _userName = null;
    _chatSession = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chatKey);
    await prefs.remove(_hasActiveChatKey);
    await prefs.remove(_userNameKey);
    
    notifyListeners();
  }
}
