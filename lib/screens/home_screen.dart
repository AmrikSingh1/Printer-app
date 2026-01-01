import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import 'preview_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static Future<void> _handleCardTap(BuildContext context, int index) async {
    final cardTitle = _homeCards[index].title;

    try {
      switch (cardTitle) {
        case 'Files':
          final result = await FilePicker.platform.pickFiles(
            type: FileType.custom,
            allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
          );
          if (result != null && context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PreviewScreen(
                  filePath: result.files.single.path!,
                  fileName: result.files.single.name,
                  fileType: 'pdf',
                ),
              ),
            );
          }
          break;

        case 'Photos':
          final picker = ImagePicker();
          final image = await picker.pickImage(source: ImageSource.gallery);
          if (image != null && context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PreviewScreen(
                  filePath: image.path,
                  fileName: image.name,
                  fileType: 'image',
                ),
              ),
            );
          }
          break;

        case 'Email':
        case 'AI Text Import':
        case 'Contacts':
        case 'Scanner':
        case 'Google Drive':
        case 'Notes':
        case 'Web':
        case 'Printables':
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$cardTitle feature coming soon!'),
              backgroundColor: const Color(0xFF5874FF),
            ),
          );
          break;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      'Printer',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ActionIcon(path: 'assets/images/home_icon_help.png'),
                          const SizedBox(width: 12),
                          _ActionIcon(path: 'assets/images/home_icon_bolt.png'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(height: 1, color: const Color(0xFFD2D2D2)),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const double crossSpacing = 14;
                    const double mainSpacing = 20;
                    const double cardHeight = 152;
                    final isWide = constraints.maxWidth > 500;
                    final crossAxisCount = isWide ? 3 : 2;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: mainSpacing,
                        crossAxisSpacing: crossSpacing,
                        mainAxisExtent: cardHeight,
                      ),
                      itemCount: _homeCards.length,
                      itemBuilder: (context, index) => HomeFeatureCard(
                        data: _homeCards[index],
                        onTap: () => _handleCardTap(context, index),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Center(
        child: Image.asset(path, width: 24, height: 24, fit: BoxFit.contain),
      ),
    );
  }
}

class HomeCardData {
  const HomeCardData({
    required this.title,
    required this.description,
    required this.iconAsset,
    required this.gradientColors,
    required this.borderColor,
    required this.iconBackgroundColor,
    this.showBadge = false,
  });

  final String title;
  final String description;
  final String iconAsset;
  final List<Color> gradientColors;
  final Color borderColor;
  final Color iconBackgroundColor;
  final bool showBadge;
}

const _homeCards = [
  HomeCardData(
    title: 'Files',
    description: 'Print any document from your files, folders and iCloud',
    iconAsset: 'assets/images/card_files_icon.png',
    gradientColors: [Color.fromRGBO(155, 182, 255, 0.7), Color(0xFFE3EAFD)],
    borderColor: Color(0xFF8196FF),
    iconBackgroundColor: Color.fromRGBO(87, 114, 246, 0.17),
  ),
  HomeCardData(
    title: 'Photos',
    description: 'Print any images from your gallery',
    iconAsset: 'assets/images/card_photos_icon.png',
    gradientColors: [Color.fromRGBO(255, 197, 155, 0.7), Color(0xFFFFF7F2)],
    borderColor: Color(0xFFFBCFAF),
    iconBackgroundColor: Color.fromRGBO(253, 104, 58, 0.17),
  ),
  HomeCardData(
    title: 'Email',
    description: 'Print files from any email client',
    iconAsset: 'assets/images/card_email_icon.png',
    gradientColors: [Color.fromRGBO(249, 255, 254, 0.7), Colors.white],
    borderColor: Color(0xFFE5E5E5),
    iconBackgroundColor: Color.fromRGBO(89, 199, 95, 0.17),
  ),
  HomeCardData(
    title: 'AI Text Import',
    description: 'Recognize text from image',
    iconAsset: 'assets/images/card_ai_text_icon.png',
    gradientColors: [Color.fromRGBO(249, 255, 254, 0.7), Colors.white],
    borderColor: Color(0xFFE5E5E5),
    iconBackgroundColor: Color.fromRGBO(151, 65, 255, 0.17),
    showBadge: true,
  ),
  HomeCardData(
    title: 'Contacts',
    description: 'Print any contact pages',
    iconAsset: 'assets/images/card_contacts_icon.png',
    gradientColors: [Color.fromRGBO(249, 255, 254, 0.7), Colors.white],
    borderColor: Color(0xFFE5E5E5),
    iconBackgroundColor: Color.fromRGBO(243, 133, 100, 0.17),
  ),
  HomeCardData(
    title: 'Scanner',
    description: 'Scan any document inside the application',
    iconAsset: 'assets/images/card_scanner_icon.png',
    gradientColors: [Color.fromRGBO(249, 255, 254, 0.7), Colors.white],
    borderColor: Color(0xFFE5E5E5),
    iconBackgroundColor: Color.fromRGBO(29, 188, 175, 0.17),
  ),
  HomeCardData(
    title: 'Google Drive',
    description: 'Print files from google drive account',
    iconAsset: 'assets/images/card_drive_icon.png',
    gradientColors: [Color.fromRGBO(249, 255, 254, 0.7), Colors.white],
    borderColor: Color(0xFFE5E5E5),
    iconBackgroundColor: Color.fromRGBO(35, 177, 41, 0.17),
    showBadge: true,
  ),
  HomeCardData(
    title: 'Notes',
    description: 'Paste or type any text to print',
    iconAsset: 'assets/images/card_notes_icon.png',
    gradientColors: [Color.fromRGBO(249, 255, 254, 0.7), Colors.white],
    borderColor: Color(0xFFE5E5E5),
    iconBackgroundColor: Color.fromRGBO(58, 82, 201, 0.17),
  ),
  HomeCardData(
    title: 'Web',
    description: 'Print any website in full size',
    iconAsset: 'assets/images/card_web_icon.png',
    gradientColors: [Color.fromRGBO(249, 255, 254, 0.7), Colors.white],
    borderColor: Color(0xFFE5E5E5),
    iconBackgroundColor: Color.fromRGBO(88, 116, 255, 0.17),
  ),
  HomeCardData(
    title: 'Printables',
    description: 'Print gift cards, planners, calendars',
    iconAsset: 'assets/images/card_printables_icon.png',
    gradientColors: [Color.fromRGBO(249, 255, 254, 0.7), Colors.white],
    borderColor: Color(0xFFE5E5E5),
    iconBackgroundColor: Color.fromRGBO(35, 147, 121, 0.17),
  ),
];

class HomeFeatureCard extends StatelessWidget {
  const HomeFeatureCard({super.key, required this.data, required this.onTap});

  final HomeCardData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: data.gradientColors),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: data.borderColor),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.04),
                  blurRadius: 4,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: data.iconBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset(
                    data.iconAsset,
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                  ),
                ),
                const Spacer(),
                Text(
                  data.title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  data.description,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF676565),
                    height: 1.36,
                  ),
                ),
              ],
            ),
          ),
          if (data.showBadge)
            Positioned(top: -6, right: 12, child: const _NewBadge()),
        ],
      ),
    );
  }
}

class _NewBadge extends StatelessWidget {
  const _NewBadge();

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _FlagClipper(),
      child: Container(
        width: 24,
        height: 36,
        color: const Color(0xFF5874FF),
        alignment: Alignment.topCenter,
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          'New',
          style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _FlagClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const radius = 6.0;
    final path = Path()
      ..moveTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..lineTo(size.width - radius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, radius)
      ..lineTo(size.width, size.height - 6)
      ..lineTo(size.width / 2 + 3, size.height - 2)
      ..quadraticBezierTo(
        size.width / 2,
        size.height,
        size.width / 2 - 3,
        size.height - 2,
      )
      ..lineTo(0, size.height - 6)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
