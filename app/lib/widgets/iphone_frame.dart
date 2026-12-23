import 'package:flutter/material.dart';

class IphoneFrame extends StatefulWidget {
  final Widget child;

  const IphoneFrame({super.key, required this.child});

  @override
  State<IphoneFrame> createState() => _IphoneFrameState();
}

class _IphoneFrameState extends State<IphoneFrame> {
  static const double _screenWidth = 393;
  static const double _screenHeight = 852;
  static const double _bezel = 12;
  static const double _sideButtonAllowance = 4;

  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    final baseMedia = MediaQuery.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideViewport = constraints.maxWidth >= 520;
        if (!isWideViewport || !_enabled) {
          return Stack(
            children: [
              widget.child,
              if (isWideViewport)
                Positioned(
                  right: 16,
                  top: 16,
                  child: _buildToggleButton(),
                ),
            ],
          );
        }

        const double outerBodyWidth = _screenWidth + (_bezel * 2);
        const double outerBodyHeight = _screenHeight + (_bezel * 2);
        const double canvasWidth = outerBodyWidth + (_sideButtonAllowance * 2);

        final phoneMedia = baseMedia.copyWith(
          size: const Size(_screenWidth, _screenHeight),
          padding: const EdgeInsets.only(top: 54, bottom: 24),
          viewPadding: const EdgeInsets.only(top: 54, bottom: 24),
          viewInsets: EdgeInsets.zero,
        );

        return Material(
          color: const Color(0xFF141518),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.15),
                    radius: 1.0,
                    colors: [
                      Color(0xFF26282E),
                      Color(0xFF111214),
                    ],
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: canvasWidth,
                      height: outerBodyHeight,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            left: 0,
                            top: 150,
                            child: _buildSideButton(height: 28),
                          ),
                          Positioned(
                            left: 0,
                            top: 204,
                            child: _buildSideButton(height: 54),
                          ),
                          Positioned(
                            left: 0,
                            top: 270,
                            child: _buildSideButton(height: 54),
                          ),
                          Positioned(
                            right: 0,
                            top: 218,
                            child: _buildSideButton(height: 82),
                          ),
                          Container(
                            width: outerBodyWidth,
                            height: outerBodyHeight,
                            padding: const EdgeInsets.all(_bezel),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A0A0C),
                              borderRadius: BorderRadius.circular(58),
                              border: Border.all(
                                color: const Color(0xFF6B6F76),
                                width: 2.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color.fromRGBO(0, 0, 0, 0.58),
                                  blurRadius: 42,
                                  offset: Offset(0, 20),
                                ),
                                BoxShadow(
                                  color: Color.fromRGBO(255, 255, 255, 0.08),
                                  blurRadius: 2,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(46),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: MediaQuery(
                                      data: phoneMedia,
                                      child: ScaffoldMessenger(
                                        child: SizedBox(
                                          width: _screenWidth,
                                          height: _screenHeight,
                                          child: widget.child,
                                        ),
                                      ),
                                    ),
                                  ),
                                  IgnorePointer(
                                    child: SizedBox(
                                      height: 52,
                                      width: _screenWidth,
                                      child: Stack(
                                        alignment: Alignment.topCenter,
                                        children: [
                                          const Positioned(
                                            left: 28,
                                            top: 16,
                                            child: Text(
                                              '9:41',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.black,
                                                letterSpacing: -0.2,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 11,
                                            child: Container(
                                              width: 118,
                                              height: 33,
                                              decoration: BoxDecoration(
                                                color: Colors.black,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              alignment: Alignment.centerRight,
                                              padding: const EdgeInsets.only(
                                                right: 11,
                                              ),
                                              child: Container(
                                                width: 11,
                                                height: 11,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color:
                                                      const Color(0xFF171C28),
                                                  border: Border.all(
                                                    color:
                                                        const Color(0xFF283044),
                                                    width: 1.5,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            right: 22,
                                            top: 17,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .signal_cellular_alt_rounded,
                                                  size: 16,
                                                  color: Colors.black,
                                                ),
                                                const SizedBox(width: 4),
                                                const Icon(
                                                  Icons.wifi_rounded,
                                                  size: 16,
                                                  color: Colors.black,
                                                ),
                                                const SizedBox(width: 5),
                                                _buildBatteryIcon(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IgnorePointer(
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        width: 132,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: const Color.fromRGBO(
                                            0,
                                            0,
                                            0,
                                            0.78,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(3),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 16,
                top: 16,
                child: _buildToggleButton(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSideButton({required double height}) {
    return Container(
      width: 4,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF555961),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildBatteryIcon() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 11.5,
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 1.2),
            borderRadius: BorderRadius.circular(3.2),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
        ),
        const SizedBox(width: 1),
        Container(
          width: 2,
          height: 4.5,
          decoration: const BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.horizontal(right: Radius.circular(1)),
          ),
        ),
      ],
    );
  }

  Widget _buildToggleButton() {
    return Material(
      color: const Color.fromRGBO(40, 42, 48, 0.85),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          setState(() {
            _enabled = !_enabled;
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _enabled ? Icons.fullscreen_rounded : Icons.smartphone_rounded,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                _enabled ? 'Tam Ekran' : 'iPhone Çerçeve',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
