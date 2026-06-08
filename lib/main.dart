import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:ui';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Enable Full Screen
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  // Enable Wake Lock
  WakelockPlus.enable();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const GeminiWrapperApp());
}

class GeminiWrapperApp extends StatelessWidget {
  const GeminiWrapperApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini Private Wrapper',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF1A73E8),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF131314),
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    // Request all possible permissions for full access
    await [
      Permission.camera,
      Permission.microphone,
      Permission.location,
      Permission.photos,
      Permission.videos,
      Permission.audio,
      Permission.storage,
      Permission.manageExternalStorage,
      Permission.mediaLibrary,
      Permission.accessMediaLocation,
      Permission.notification,
    ].request();

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

    await Future.delayed(const Duration(seconds: 1));

    if (isLoggedIn) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const GeminiWebView()),
      );
    } else {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_awesome, size: 100, color: Colors.blueAccent),
            SizedBox(height: 20),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscured = true;

  Future<void> _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString('saved_username');
    final savedPass = prefs.getString('saved_password');

    if (savedUser == null) {
      await prefs.setString('saved_username', username);
      await prefs.setString('saved_password', password);
      await prefs.setBool('is_logged_in', true);
      _goToWeb();
    } else {
      if (username == savedUser && password == savedPass) {
        await prefs.setBool('is_logged_in', true);
        _goToWeb();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid credentials')),
        );
      }
    }
  }

  void _goToWeb() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const GeminiWebView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.security, size: 80, color: Colors.blueAccent),
            const SizedBox(height: 10),
            const Text(
              'Gemini Private Login',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: 'Username',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              obscureText: _isObscured,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(_isObscured ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _isObscured = !_isObscured),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Access Gemini', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'First time? The credentials you enter will become your permanent login.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class GeminiWebView extends StatefulWidget {
  const GeminiWebView({Key? key}) : super(key: key);

  @override
  State<GeminiWebView> createState() => _GeminiWebViewState();
}

class _GeminiWebViewState extends State<GeminiWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _canGoBack = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent("Mozilla/5.0 (Linux; Android 13; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Mobile Safari/537.36")
      ..setBackgroundColor(const Color(0xFF131314))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) => setState(() => _isLoading = true),
          onPageFinished: (String url) async {
            final canGoBack = await _controller.canGoBack();
            setState(() {
              _isLoading = false;
              _canGoBack = canGoBack;
            });
          },
          onNavigationRequest: (NavigationRequest request) async {
            final url = request.url;
            debugPrint('Navigating to: $url');
            
            // Allow gemini and google auth URLs
            if (url.startsWith('https://gemini.google.com') || 
                url.contains('accounts.google.com') ||
                url.contains('google-analytics.com') ||
                url.contains('googletagmanager.com')) {
              return NavigationDecision.navigate;
            }
            
            // Redirect other links to external browser
            try {
              final Uri uri = Uri.parse(url);
              // Always try to launch external if it's not a google/gemini link
              await launchUrl(uri, mode: LaunchMode.externalApplication);
              return NavigationDecision.prevent;
            } catch (e) {
              debugPrint('Could not launch $url: $e');
              // Fallback to in-app if external fails
              return NavigationDecision.navigate;
            }
          },
        ),
      );

    if (_controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      final androidController = _controller.platform as AndroidWebViewController;
      
      // Allow file access from file URLs
      // Note: Some of these might be deprecated but good for compatibility
      
      androidController.setGeolocationPermissionsPromptCallbacks(
        onShowPrompt: (request) async {
          return const GeolocationPermissionsResponse(allow: true, retain: true);
        },
      );

      // Robust fix for file attachments with fallback
      androidController.setOnShowFileSelector((params) async {
        try {
          debugPrint('File selector requested. Mode: ${params.mode}, Types: ${params.acceptTypes}');
          
          // Use FilePicker as the primary tool for everything
          final result = await FilePicker.platform.pickFiles(
            allowMultiple: params.mode == FileSelectorMode.openMultiple,
            type: FileType.any,
            allowCompression: true,
          );

          if (result == null || result.files.isEmpty) {
            debugPrint('No files selected');
            return [];
          }

          final uris = result.files
              .where((file) => file.path != null)
              .map((file) => Uri.file(file.path!).toString())
              .toList();
          
          debugPrint('Selected files: $uris');
          return uris;
        } catch (e) {
          debugPrint('File selection error: $e');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('File selection failed: $e')),
            );
          }
          return [];
        }
      });
    }

    _controller.loadRequest(Uri.parse('https://gemini.google.com/app'));
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final displayFeatures = mediaQuery.displayFeatures;
    
    // Detect foldable/large screen
    bool isWide = size.width > 600;
    bool hasHinge = displayFeatures.any((e) => e.type == DisplayFeatureType.hinge || e.type == DisplayFeatureType.fold);
    
    // Position controls based on screen type
    double topPadding = mediaQuery.padding.top + 10;
    
    return PopScope(
      canPop: !_canGoBack,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (_canGoBack) {
          await _controller.goBack();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_isLoading)
                const Center(child: CircularProgressIndicator()),
              
              // Enhanced Fold-aware Floating Controls
              Positioned(
                top: topPadding,
                left: isWide ? 20 : 0,
                right: isWide ? null : 0,
                child: isWide 
                  ? _buildFloatingPanel(hasHinge, isWide)
                  : Center(child: _buildFloatingPanel(hasHinge, isWide)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingPanel(bool hasHinge, bool isWide) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white12, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_canGoBack)
            _circleButton(
              icon: Icons.arrow_back,
              onPressed: () async {
                if (await _controller.canGoBack()) {
                  _controller.goBack();
                }
              },
            ),
          if (_canGoBack) const SizedBox(width: 12),
          _circleButton(
            icon: Icons.refresh,
            onPressed: () => _controller.reload(),
          ),
          const SizedBox(width: 12),
          _circleButton(
            icon: Icons.logout_rounded,
            onPressed: _logout,
          ),
          if (hasHinge || isWide) ...[
            const SizedBox(width: 12),
            Container(
              width: 1,
              height: 20,
              color: Colors.white24,
            ),
            const SizedBox(width: 12),
            Icon(
              isWide ? Icons.laptop : Icons.stay_current_portrait, 
              color: Colors.blueAccent, 
              size: 18
            ),
          ],
        ],
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
