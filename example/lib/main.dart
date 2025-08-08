import 'package:flutter/material.dart';
import 'package:macos_dock/macos_dock.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MacOS Dock Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  double _scaleFactor = 0.5;
  double _crossTranslateFactor = -0.1;
  double _crossAxisPosition = 0;
  double _radiusFactor = 5;
  double _iconSpacing = 8.0;
  bool _enableReordering = false;
  Axis _direction = Axis.horizontal;
  Duration _animationDuration = const Duration(milliseconds: 200);
  // List to store dock items
  List<String> dockItems = [
    'assets/Finder.png',
    'assets/App_Store.png',
    'assets/Calendar.png',
    'assets/Apple_Music.png',
    'assets/Apple_TV.png',
    'assets/Brave.png',
    'assets/vscode.png',
    'assets/Spotify.png',
    'assets/discord.png',
    'assets/Control.png',
    'assets/blender.png',
  ];

  void _handleReorder(int oldIndex, int newIndex) {
    setState(() {
      final item = dockItems.removeAt(oldIndex);
      dockItems.insert(newIndex, item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          // Control panel
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenSize.width * 0.1,
              vertical: screenSize.height * 0.1,
            ),
            child: Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ListView(
                  children: [
                    SwitchListTile(
                      title: const Text('Enable Reordering'),
                      value: _enableReordering,
                      onChanged: (value) {
                        setState(() {
                          _enableReordering = value;
                        });
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Is Horizontal'),
                      value: _direction == Axis.horizontal,
                      onChanged: (value) {
                        setState(() {
                          _direction = value ? Axis.horizontal : Axis.vertical;
                        });
                      },
                    ),
                    _buildSlider(
                      "Cross Axis Position",
                      _crossAxisPosition,
                      (value) => setState(
                        () => _crossAxisPosition = value,
                      ),
                      min: 0,
                      max: 0.9,
                    ),
                    const Divider(),
                    _buildSlider(
                      "Scale Factor",
                      _scaleFactor,
                      (value) => setState(
                        () => _scaleFactor = value,
                      ),
                      max: 5,
                    ),
                    _buildSlider(
                      "Cross Axis Translate Factor",
                      _crossTranslateFactor,
                      (value) => setState(
                        () => _crossTranslateFactor = value,
                      ),
                      min: -5,
                      max: 5,
                    ),
                    _buildSlider(
                      "Radius Factor",
                      _radiusFactor,
                      (value) => setState(
                        () => _radiusFactor = value,
                      ),
                      max: 15,
                    ),
                    _buildSlider(
                      "Icon Spacing",
                      _iconSpacing,
                      (value) => setState(
                        () => _iconSpacing = value,
                      ),
                      max: 30,
                    ),
                    _buildSlider(
                      "Animation Duration (ms)",
                      _animationDuration.inMilliseconds.toDouble(),
                      (value) => setState(
                        () => _animationDuration =
                            Duration(milliseconds: value.round()),
                      ),
                      min: 0,
                      max: 900,
                      divisions: 90,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Dock
          Positioned(
            top: _direction == Axis.vertical
                ? 0
                : _crossTranslateFactor > 0
                    ? _crossAxisPosition * screenSize.height
                    : null,
            bottom: _direction == Axis.vertical
                ? 0
                : _crossTranslateFactor < 0
                    ? _crossAxisPosition * screenSize.height
                    : null,
            left: _direction == Axis.horizontal
                ? 0
                : _crossTranslateFactor > 0
                    ? _crossAxisPosition * screenSize.width
                    : null,
            right: _direction == Axis.horizontal
                ? 0
                : _crossTranslateFactor < 0
                    ? _crossAxisPosition * screenSize.width
                    : null,
            child: ColoredBox(
              color: Colors.blue.withAlpha(26),
              child: Center(
                child: MacosDock(
                  direction: _direction,
                  scaleFactor: _scaleFactor,
                  crossTranslateFactor: _crossTranslateFactor,
                  radiusFactor: _radiusFactor,
                  iconSpacing: _iconSpacing,
                  enableReordering: _enableReordering,
                  onReorder: _handleReorder,
                  animationDuration: _animationDuration,
                  children: (scale) => dockItems
                      .map(
                        (item) => Image.asset(item),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    ValueChanged<double> onChanged, {
    double min = 0.1,
    double max = 15.0,
    int? divisions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ${value.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: value,
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
