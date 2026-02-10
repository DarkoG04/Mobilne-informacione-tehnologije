import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:library_app/constants.dart';
import 'package:library_app/views/home/home_screen.dart';
import 'package:library_app/views/guest/guest_profile_screen.dart';

const Color inActiveIconColor = Color(0xFFB6B6B6);

class GuestInitScreen extends StatefulWidget {
  const GuestInitScreen({super.key});
  static const routeName = "/guest";

  @override
  State<GuestInitScreen> createState() => _GuestInitScreenState();
}

class _GuestInitScreenState extends State<GuestInitScreen> {
  int currentSelectedIndex = 0;

  void updateCurrentIndex(int index) {
    setState(() => currentSelectedIndex = index);
  }

  List<Widget> get pages => const [
    HomeScreen(),
    // umesto favorites/cart za guest, držimo samo Home + Profile (najjednostavnije)
    GuestProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentSelectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        onTap: updateCurrentIndex,
        currentIndex: currentSelectedIndex,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/icons/Shop Icon.svg",
              colorFilter:
              const ColorFilter.mode(inActiveIconColor, BlendMode.srcIn),
            ),
            activeIcon: SvgPicture.asset(
              "assets/icons/Shop Icon.svg",
              colorFilter:
              const ColorFilter.mode(kPrimaryColor, BlendMode.srcIn),
            ),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/icons/User Icon.svg",
              colorFilter:
              const ColorFilter.mode(inActiveIconColor, BlendMode.srcIn),
            ),
            activeIcon: SvgPicture.asset(
              "assets/icons/User Icon.svg",
              colorFilter:
              const ColorFilter.mode(kPrimaryColor, BlendMode.srcIn),
            ),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
