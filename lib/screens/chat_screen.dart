import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rutic_app/providers/app_provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _askedName = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkNameStatus();
      _checkConnectivity();
    });
  }

  void _checkConnectivity() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    if (!provider.isConnected) {
      _showNoInternetDialog(provider.language);
    }
  }

  void _showNoInternetDialog(String lang) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Icon(Icons.wifi_off_rounded, color: Colors.orangeAccent, size: 30),
        content: Text(
          lang == 'es' 
          ? 'Rutic necesita internet para conversar.'
          : 'Rutic needs internet connection to chat.'
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }

  void _checkNameStatus() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    if (appProvider.userName == null && !_askedName) {
      _showNameDialog();
    }
  }

  void _showNameDialog() {
    if (!mounted) return;
    setState(() => _askedName = true);

    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (context) {
        String enteredName = '';
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            'Comencemos',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Para poder ayudarte mejor, ¿cómo te gustaría que te llame?'),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                onChanged: (val) => enteredName = val,
                decoration: InputDecoration(
                  hintText: 'Tu nombre o apodo',
                  filled: true,
                  fillColor: isDark ? const Color(0xFF3A4050) : Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  )
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (enteredName.trim().isNotEmpty) {
                  Provider.of<AppProvider>(context, listen: false).setUserName(enteredName);
                  Navigator.pop(context);
                }
              },
              child: const Text('Continuar', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _handleSend() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    
    // Check internet before sending
    if (!provider.isConnected) {
      _showNoInternetDialog(provider.language);
      return;
    }

    final text = _textController.text.trim();
    if (text.isEmpty) return;
    
    _textController.clear();
    provider.sendMessage(text);
    _scrollToBottom();
  }
  
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      // Delay slightly to let the list rebuild with new item
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
           _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), 
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final messages = appProvider.messages;
    final theme = Theme.of(context);
    final isDark = appProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appProvider.userName != null ? 'Hola, ${appProvider.userName}' : 'Chat',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: messages.length + (appProvider.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == messages.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                
                final msg = messages[index];
                return _MessageBubble(message: msg);
              },
            ),
          ),
          
          // Input Area
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, -2),
                    blurRadius: 10,
                  )
                ]
              ),
              child: Row(
                children: [
                   Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C3040) : Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          )
                        ]
                      ),
                      child: TextField(
                        controller: _textController,
                        decoration: InputDecoration(
                          hintText: appProvider.language == 'es' 
                            ? 'Escribe aquí...' 
                            : 'Type here...',
                          hintStyle: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          fillColor: Colors.transparent, 
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _handleSend(),
                        keyboardType: TextInputType.multiline,
                        maxLines: null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _handleSend,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.primaryColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                             color: theme.primaryColor.withOpacity(0.4),
                             blurRadius: 8,
                             offset: const Offset(0, 4)
                          )
                        ]
                      ),
                      child: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final theme = Theme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Si es un mensaje del bot, queremos mostrar el avatar a la izquierda
    // y el mensaje al lado.
    if (!isUser) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
             // Avatar de la Mascota
             CircleAvatar(
               backgroundColor: Colors.white,
               radius: 20,
               backgroundImage: const AssetImage('assets/images/rutic_mascot.png'),
               onBackgroundImageError: (_, __) {
                 // Fallback si no carga la imagen
               },
               child: const SizedBox(), 
             ),
             const SizedBox(width: 8),
             
             // Burbuja de mensaje
             Flexible(
               child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2C3040) : Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                      bottomLeft: Radius.circular(4),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       MarkdownBody(
                        data: message.text, 
                        styleSheet: MarkdownStyleSheet(
                          p: GoogleFonts.poppins(
                             color: theme.textTheme.bodyMedium?.color,
                             fontSize: 15,
                             height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('HH:mm').format(message.timestamp),
                        style: TextStyle(
                          fontSize: 10,
                          color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
               ),
             ),
             // Espacio a la derecha para que no ocupe todo el ancho
             const SizedBox(width: 40),
          ],
        ),
      );
    }

    // Mensaje del Usuario (Derecha)
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: theme.primaryColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(4),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('HH:mm').format(message.timestamp),
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
