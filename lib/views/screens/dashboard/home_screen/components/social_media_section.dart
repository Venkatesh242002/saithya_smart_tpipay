import 'package:flutter/material.dart';
import 'package:lekra/services/constants.dart';
import 'package:lekra/services/lanch_helper.dart';
import 'package:lekra/views/base/custom_image.dart';

class SocialMediaSection extends StatelessWidget {
  const SocialMediaSection({super.key});

  // Replace these with your actual social media URLs.
  static const String instagram = 'https://www.instagram.com/YOUR_USERNAME/';
  static const String youtube = 'https://www.youtube.com/@YOUR_CHANNEL';
  static const String facebook = 'https://www.facebook.com/YOUR_PAGE';
  static const String linkedIn = 'https://www.linkedin.com/company/YOUR_PAGE/';

  @override
  Widget build(BuildContext context) {
    final socialItems = [
      _SocialItem(
        title: 'WhatsApp',
        image: Assets.imagesWhatsapp,
        onTap: () => LaunchHelper.launchWhatsApp(
            phone: "9876543210",
            message:
                "Hello Sathiya Pay Support, I need assistance with my account."),
      ),
      _SocialItem(
        title: 'Instagram',
        image: Assets.imagesInstagram,
        onTap: () => LaunchHelper.launchInBrowser(
          Uri.parse(instagram),
        ),
      ),
      _SocialItem(
        title: 'YouTube',
        image: Assets.imagesYoutube,
        onTap: () => LaunchHelper.launchInBrowser(
          Uri.parse(youtube),
        ),
      ),
      _SocialItem(
        title: 'Facebook',
        image: Assets.imagesFacebook,
        onTap: () => LaunchHelper.launchInBrowser(
          Uri.parse(facebook),
        ),
      ),
      _SocialItem(
        title: 'LinkedIn',
        image: Assets.imagesLinkedin,
        onTap: () => LaunchHelper.launchInBrowser(
          Uri.parse(linkedIn),
        ),
      ),
    ];

    return Container(
      width: double.infinity,
      // padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          // color: Colors.white,
          // borderRadius: BorderRadius.circular(14),
          // border: Border.all(
          //   color: Colors.grey.shade200,
          // ),
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Follow Us',
            style: Helper(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 24,
                ),
          ),
          const SizedBox(height: 5),
          Text(
            'Stay connected with us on social media',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 85,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: socialItems.map((item) {
                  return SizedBox(
                    width: 75,
                    child: InkWell(
                      onTap: item.onTap,
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: CustomImage(
                              path: item.image,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialItem {
  final String title;
  final String image;
  final VoidCallback onTap;

  const _SocialItem({
    required this.title,
    required this.image,
    required this.onTap,
  });
}
