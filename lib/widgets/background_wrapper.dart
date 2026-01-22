import 'package:flutter/material.dart';
import 'package:animated_background/animated_background.dart';

class BackgroundWrapper extends StatelessWidget {
  final Widget child;
  final bool isChat;

  const BackgroundWrapper({
    super.key,
    required this.child,
    this.isChat = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          Positioned.fill(
            child: AnimatedBackground(
              behaviour: RandomParticleBehaviour(
                options: ParticleOptions(
                  baseColor: isChat
                      ? const Color.fromARGB(255, 58, 183, 110)
                      : Colors.blue,
                  spawnOpacity: 0.4,
                  opacityChangeRate: 0.25,
                  minOpacity: 0.1,
                  maxOpacity: 0.5,
                  particleCount: 40,
                  spawnMaxRadius: isChat ? 40.0 : 20.0,
                  spawnMinSpeed: 20.0,
                  spawnMaxSpeed: 70.0,
                ),
              ),
              vsync: Navigator.of(context),
              child: const SizedBox.expand(),
            ),
          ),

          // Foreground Content
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}
