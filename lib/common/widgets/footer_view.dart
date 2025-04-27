import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/common/models/config_model.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/hover/text_hover.dart';
import 'package:url_launcher/url_launcher_string.dart';

class FooterView extends StatefulWidget {
  final Widget child;
  final double minHeight;
  final bool visibility;
  // const FooterView({super.key, required this.child, this.minHeight = 0.65, this.visibility = true});
  const FooterView(
      {super.key,
        required this.child,
        this.minHeight = 0,
        this.visibility = true});
  @override
  State<FooterView> createState() => _FooterViewState();
}

class _FooterViewState extends State<FooterView> {
  final TextEditingController _newsLetterController = TextEditingController();
  final ConfigModel? _config = Get.find<SplashController>().configModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (widget.visibility && ResponsiveHelper.isDesktop(context))
                ? MediaQuery.of(context).size.height * widget.minHeight
                : MediaQuery.of(context).size.height * widget.minHeight,
          ),
          child: widget.child,
        ),

        if (widget.visibility && ResponsiveHelper.isDesktop(context))
          Container(
            color: Theme.of(context).primaryColor.withOpacity(0.05),
            width: context.width,
            margin: const EdgeInsets.only(top: Dimensions.paddingSizeLarge),
            child: Column(
              children: [
                // Main Footer Content
                Container(
                  width: Dimensions.webMaxWidth,
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtremeLarge),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo, Newsletter, and Social Media Section
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(Images.logo, width: 150, height: 50),
                            const SizedBox(height: Dimensions.paddingSizeLarge),

                            Text(
                              'subscribe_to_out_new_channel_to_get_latest_updates'.tr,
                              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                            ),
                            const SizedBox(height: Dimensions.paddingSizeLarge),

                            // Newsletter Input
                            Container(
                              width: 320,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(50),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: TextField(
                                      controller: _newsLetterController,
                                      style: robotoMedium.copyWith(
                                        color: Colors.black,
                                        fontSize: Dimensions.fontSizeSmall,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'your_email_address'.tr,
                                        hintStyle: robotoRegular.copyWith(
                                          color: Colors.grey,
                                          fontSize: Dimensions.fontSizeSmall,
                                        ),
                                        border: InputBorder.none,
                                        isCollapsed: true,
                                      ),
                                      maxLines: 1,
                                    ),
                                  ),
                                  GetBuilder<SplashController>(
                                    builder: (splashController) {
                                      return Padding(
                                        padding: const EdgeInsets.all(5),
                                        child: InkWell(
                                          onTap: () {
                                            String email = _newsLetterController.text.trim();
                                            if (email.isEmpty) {
                                              showCustomSnackBar('enter_email_address'.tr);
                                            } else if (!GetUtils.isEmail(email)) {
                                              showCustomSnackBar('enter_a_valid_email_address'.tr);
                                            } else {
                                              Get.find<SplashController>().subscribeMail(email).then((value) {
                                                if (value) {
                                                  _newsLetterController.clear();
                                                }
                                              });
                                            }
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).primaryColor,
                                              borderRadius: BorderRadius.circular(50),
                                            ),
                                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                            child: !splashController.isLoading
                                                ? Text(
                                              'subscribe'.tr,
                                              style: robotoMedium.copyWith(color: Colors.white),
                                            )
                                                : const SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: Dimensions.paddingSizeLarge),

                            // Social Media Icons
                            GetBuilder<SplashController>(
                              builder: (splashController) {
                                return Wrap(
                                  spacing: 15,
                                  children: List.generate(
                                    splashController.configModel!.socialMedia!.length,
                                        (index) {
                                      String? name = splashController.configModel!.socialMedia![index].name;
                                      late String icon;
                                      if (name == 'facebook') {
                                        icon = Images.facebook;
                                      } else if (name == 'linkedin') {
                                        icon = Images.linkedin;
                                      } else if (name == 'youtube') {
                                        icon = Images.youtube;
                                      } else if (name == 'twitter') {
                                        icon = Images.twitter;
                                      } else if (name == 'instagram') {
                                        icon = Images.instagram;
                                      } else if (name == 'pinterest') {
                                        icon = Images.pinterest;
                                      }
                                      return InkWell(
                                        onTap: () async {
                                          String url = splashController.configModel!.socialMedia![index].link!;
                                          if (!url.startsWith('https://')) {
                                            url = 'https://$url';
                                          }
                                          url = url.replaceFirst('www.', '');
                                          if (await canLaunchUrlString(url)) {
                                            _launchURL(url);
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Theme.of(context).cardColor,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.05),
                                                blurRadius: 5,
                                                spreadRadius: 1,
                                              ),
                                            ],
                                          ),
                                          child: Image.asset(
                                            icon,
                                            height: 20,
                                            width: 20,
                                            fit: BoxFit.contain,
                                            color: Theme.of(context).primaryColor,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: Dimensions.paddingSizeLarge),

                            // App Store Links
                            Row(
                              children: [
                                if (_config!.landingPageLinks!.appUrlAndroidStatus == '1')
                                  InkWell(
                                    onTap: () => _launchURL(_config.landingPageLinks!.appUrlAndroid ?? ''),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: Theme.of(context).cardColor,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 5,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      child: Image.asset(
                                        Images.landingGooglePlay,
                                        height: 40,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                if (_config.landingPageLinks!.appUrlAndroidStatus == '1' &&
                                    _config.landingPageLinks!.appUrlIosStatus == '1')
                                  const SizedBox(width: Dimensions.paddingSizeSmall),
                                if (_config.landingPageLinks!.appUrlIosStatus == '1')
                                  InkWell(
                                    onTap: () => _launchURL(_config.landingPageLinks!.appUrlIos ?? ''),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: Theme.of(context).cardColor,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 5,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      child: Image.asset(
                                        Images.landingAppStore,
                                        height: 40,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: Dimensions.paddingSizeExtraLarge),

                      // Quick Links
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'quick_links'.tr,
                              style: robotoBold.copyWith(
                                fontSize: Dimensions.fontSizeLarge,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            const SizedBox(height: Dimensions.paddingSizeLarge),

                            FooterButton(
                              title: 'become_a_store_owner'.tr,
                              route: RouteHelper.getRestaurantRegistrationRoute(),
                            ),
                            const SizedBox(height: Dimensions.paddingSizeDefault),

                            FooterButton(
                              title: 'become_a_delivery_man'.tr,
                              route: RouteHelper.getDeliverymanRegistrationRoute(),
                            ),
                            const SizedBox(height: Dimensions.paddingSizeDefault),

                            FooterButton(
                                title: 'about_us'.tr,
                                route: RouteHelper.getHtmlRoute(
                                    'about-us')),
                            const SizedBox(
                                height:
                                Dimensions.paddingSizeDefault),

                            FooterButton(
                              title: 'help_support'.tr,
                              route: RouteHelper.getSupportRoute(),
                            ),
                            const SizedBox(height: Dimensions.paddingSizeDefault),

                            FooterButton(
                              title: 'privacy_policy'.tr,
                              route: RouteHelper.getHtmlRoute('privacy-policy'),
                            ),
                            const SizedBox(height: Dimensions.paddingSizeDefault),

                            FooterButton(
                              title: 'terms_and_condition'.tr,
                              route: RouteHelper.getHtmlRoute('terms-and-condition'),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: Dimensions.paddingSizeExtraLarge),

                      // Contact Information
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'contact_us'.tr,
                              style: robotoBold.copyWith(
                                fontSize: Dimensions.fontSizeLarge,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            const SizedBox(height: Dimensions.paddingSizeLarge),

                            // Email
                            Container(
                              margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
                              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Image.asset(
                                      Images.sendUsMail,
                                      width: 20,
                                      height: 20,
                                    ),
                                  ),
                                  const SizedBox(width: Dimensions.paddingSizeDefault),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'send_us_mail'.tr,
                                          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall),
                                        ),
                                        const SizedBox(height: 5),
                                        InkWell(
                                          onTap: () async {
                                            String url = 'mailto:${_config.email ?? ''}';
                                            if (await canLaunchUrlString(url)) {
                                              _launchURL(url);
                                            }
                                          },
                                          child: Text(
                                            _config.email ?? '',
                                            style: robotoMedium.copyWith(
                                              fontSize: Dimensions.fontSizeSmall,
                                              color: Theme.of(context).primaryColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Phone
                            Container(
                              margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
                              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Image.asset(
                                      Images.contactUs,
                                      width: 20,
                                      height: 20,
                                    ),
                                  ),
                                  const SizedBox(width: Dimensions.paddingSizeDefault),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'contact_us'.tr,
                                          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          _config.phone ?? '',
                                          style: robotoMedium.copyWith(
                                            fontSize: Dimensions.fontSizeSmall,
                                            color: Theme.of(context).primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Address
                            Container(
                              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Image.asset(
                                      Images.findUsHere,
                                      width: 20,
                                      height: 20,
                                    ),
                                  ),
                                  const SizedBox(width: Dimensions.paddingSizeDefault),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'find_us_here'.tr,
                                          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          _config.address ?? '',
                                          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Copyright Section
                Container(
                  width: context.width,
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                  color: Theme.of(context).primaryColor,
                  child: Center(
                    child: SizedBox(
                      width: Dimensions.webMaxWidth,
                      child: Text(
                        '© ${_config.footerText ?? ''}',
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  _launchURL(String url) async {
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }
}

class FooterButton extends StatelessWidget {
  final String title;
  final String route;
  final bool url;
  const FooterButton({super.key, required this.title, required this.route, this.url = false});

  @override
  Widget build(BuildContext context) {
    return TextHover(
      builder: (hovered) {
        return InkWell(
          hoverColor: Colors.transparent,
          onTap: route.isNotEmpty
              ? () async {
            if (url) {
              if (await canLaunchUrlString(route)) {
                launchUrlString(route, mode: LaunchMode.externalApplication);
              }
            } else {
              Get.toNamed(route);
            }
          }
              : null,
          child: Row(
            children: [
              Icon(
                Icons.arrow_forward_ios,
                size: 12,
                color: hovered ? Theme.of(context).primaryColor : Colors.grey,
              ),
              const SizedBox(width: 5),
              Text(
                title,
                style: hovered
                    ? robotoMedium.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontSize: Dimensions.fontSizeSmall,
                )
                    : robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
              ),
            ],
          ),
        );
      },
    );
  }
}