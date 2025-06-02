import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_dropdown.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/hover/text_hover.dart';
import 'package:sixam_mart/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart/features/auth/widgets/auth_dialog_widget.dart';
import 'package:sixam_mart/features/cart/controllers/cart_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/location/controllers/location_controller.dart';
import 'package:sixam_mart/common/controllers/theme_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class WebMenuBar extends StatelessWidget implements PreferredSizeWidget {
  const WebMenuBar({super.key});

  @override
  Widget build(BuildContext context) {
    bool isRapidResponse = Get.find<SplashController>().module!.moduleName == "Rapid Response";

    return Column(
      children: [
        // Top Bar - Location, Language, Theme Toggle
        Container(
          height: 50,
          width: double.infinity,
          color: Theme.of(context).primaryColor.withOpacity(0.03),
          child: Center(
            child: SizedBox(
              width: Dimensions.webMaxWidth,
              child: Row(
                children: [
                  // Location Section
                  Expanded(
                    flex: 2,
                    child: AddressHelper.getUserAddressFromSharedPref() != null
                        ? InkWell(
                      onTap: () => Get.find<LocationController>().navigateToLocationScreen('home'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                        child: GetBuilder<LocationController>(builder: (locationController) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  AuthHelper.isLoggedIn()
                                      ? AddressHelper.getUserAddressFromSharedPref()!.addressType == 'home'
                                      ? Icons.home_rounded
                                      : AddressHelper.getUserAddressFromSharedPref()!.addressType == 'office'
                                      ? Icons.work_rounded
                                      : Icons.location_on_rounded
                                      : Icons.location_on_rounded,
                                  size: 16,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              const SizedBox(width: Dimensions.paddingSizeSmall),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${AuthHelper.isLoggedIn() ? AddressHelper.getUserAddressFromSharedPref()!.addressType!.tr : 'your_location'.tr}',
                                      style: robotoMedium.copyWith(
                                        color: Theme.of(context).primaryColor,
                                        fontSize: Dimensions.fontSizeExtraSmall,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      AddressHelper.getUserAddressFromSharedPref()!.address!,
                                      style: robotoRegular.copyWith(
                                        color: Theme.of(context).textTheme.bodyLarge!.color,
                                        fontSize: Dimensions.fontSizeSmall,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.keyboard_arrow_down, size: 20),
                            ],
                          );
                        }),
                      ),
                    )
                        : const SizedBox(),
                  ),

                  const Spacer(flex: 2),

                  // Language Selector
                  GetBuilder<LocalizationController>(builder: (localizationController) {
                    List<DropdownItem<int>> languageList = [];
                    List<DropdownItem<int>> joinUsList = [];

                    for (int index = 0; index < AppConstants.languages.length; index++) {
                      languageList.add(DropdownItem<int>(
                          value: index,
                          child: Row(
                            children: [
                              SizedBox(height: 18, width: 18, child: Image.asset(AppConstants.languages[index].imageUrl!)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8),
                                child: Text(
                                  AppConstants.languages[index].languageName!,
                                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                                ),
                              ),
                            ],
                          )));
                    }

                    for (int index = 0; index < AppConstants.joinDropdown.length; index++) {
                      if (index != 0) {
                        joinUsList.add(DropdownItem<int>(
                            value: index,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
                              child: Text(
                                AppConstants.joinDropdown[index].tr,
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: Get.find<ThemeController>().darkTheme ? Colors.white : Colors.black,
                                ),
                              ),
                            )));
                      }
                    }
                    return Row(children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Theme.of(context).disabledColor.withOpacity(0.2)),
                          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                        ),
                        child: SizedBox(
                          width: 140,
                          child: CustomDropdown<int>(
                            onChange: (int? value, int index) {
                              localizationController.setLanguage(Locale(
                                AppConstants.languages[index].languageCode!,
                                AppConstants.languages[index].countryCode,
                              ));
                              localizationController.setSelectLanguageIndex(index);
                            },
                            dropdownButtonStyle: DropdownButtonStyle(
                              height: 40,
                              padding: const EdgeInsets.symmetric(
                                vertical: Dimensions.paddingSizeExtraSmall,
                                horizontal: Dimensions.paddingSizeSmall,
                              ),
                              primaryColor: Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                            dropdownStyle: DropdownStyle(
                              elevation: 10,
                              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                            ),
                            items: languageList,
                            child: Row(
                              children: [
                                SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: Image.asset(AppConstants.languages[localizationController.selectedLanguageIndex].imageUrl!),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    AppConstants.languages[localizationController.selectedLanguageIndex].languageName!,
                                    style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Join Us Button
                      // Container(
                      //   decoration: BoxDecoration(
                      //     border: Border.all(color: Theme.of(context).disabledColor.withOpacity(0.2)),
                      //     borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                      //   ),
                      //   child: ConstrainedBox(
                      //     constraints: const BoxConstraints(minWidth: 120, maxWidth: 180),
                      //     child: CustomDropdown<int>(
                      //       onChange: (int? value, int index) {
                      //         if (index == 0) {
                      //           Get.toNamed(RouteHelper.getRestaurantRegistrationRoute());
                      //         } else if (index == 1) {
                      //           Get.toNamed(RouteHelper.getDeliverymanRegistrationRoute());
                      //         }
                      //       },
                      //       canAddValue: false,
                      //       dropdownButtonStyle: DropdownButtonStyle(
                      //         height: 40,
                      //         padding: const EdgeInsets.symmetric(
                      //           vertical: Dimensions.paddingSizeExtraSmall,
                      //           horizontal: Dimensions.paddingSizeSmall,
                      //         ),
                      //         primaryColor: Theme.of(context).textTheme.bodyLarge!.color,
                      //       ),
                      //       dropdownStyle: DropdownStyle(
                      //         elevation: 10,
                      //         borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      //         padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                      //       ),
                      //       items: joinUsList,
                      //       child: Row(
                      //         mainAxisAlignment: MainAxisAlignment.center,
                      //         children: [
                      //           Icon(
                      //             CupertinoIcons.person_crop_circle,
                      //             color: Get.find<ThemeController>().darkTheme ? Colors.white : Colors.black,
                      //             size: 18,
                      //           ),
                      //           const SizedBox(width: Dimensions.paddingSizeSmall),
                      //           Text(
                      //             AppConstants.joinDropdown[0].tr,
                      //             style: robotoMedium.copyWith(
                      //               fontSize: Dimensions.fontSizeSmall,
                      //               color: Get.find<ThemeController>().darkTheme ? Colors.white : Colors.black,
                      //             ),
                      //           ),
                      //         ],
                      //       ),
                      //     ),
                      //   ),
                      // ),

                      const SizedBox(width: 16),

                      // Theme Toggle
                      GetBuilder<ThemeController>(builder: (themeController) {
                        return InkWell(
                          onTap: () => themeController.toggleTheme(),
                          child: Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                              border: Border.all(color: Theme.of(context).disabledColor.withOpacity(0.2), width: 1),
                            ),
                            child: Icon(
                              themeController.darkTheme ? CupertinoIcons.moon_stars_fill : CupertinoIcons.sun_max_fill,
                              size: 20,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        );
                      }),
                    ]);
                  }),
                ],
              ),
            ),
          ),
        ),

        // Main Navigation Bar
        Container(
          width: double.infinity,
          height: 80,
          color: Theme.of(context).cardColor,
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
          child: Center(
            child: SizedBox(
              width: Dimensions.webMaxWidth,
              child: Row(
                children: [
                  // Logo
                  InkWell(
                    onTap: () => Get.toNamed(RouteHelper.getInitialRoute()),
                    child: Image.asset(Images.logo, width: 120, height: 60),
                  ),

                  const SizedBox(width: 40),

                  // Navigation Menu Items
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildNavMenuItem(context, 'home'.tr, () {
                          if (AddressHelper.getUserAddressFromSharedPref() != null) {
                            Get.toNamed(RouteHelper.getInitialRoute());
                          } else {
                            showCustomSnackBar('please_select_address_first'.tr);
                          }
                        }),
                        const SizedBox(width: 30),
                        _buildNavMenuItem(context, isRapidResponse ? "Cars" : 'categories'.tr, () {
                          if (AddressHelper.getUserAddressFromSharedPref() != null) {
                            Get.toNamed(RouteHelper.getCategoryRoute());
                          } else {
                            showCustomSnackBar('please_select_address_first'.tr);
                          }
                        }),
                        // const SizedBox(width: 30),
                        // _buildNavMenuItem(context, 'favourite'.tr, () {
                        //   if (AddressHelper.getUserAddressFromSharedPref() != null) {
                        //     Get.toNamed(RouteHelper.getFavouriteScreen());
                        //   } else {
                        //     showCustomSnackBar('please_select_address_first'.tr);
                        //   }
                        // }),
                        // const SizedBox(width: 30),
                        // _buildNavMenuItem(context, 'stores'.tr, () {
                        //   if (AddressHelper.getUserAddressFromSharedPref() != null) {
                        //     Get.toNamed(RouteHelper.getAllStoreRoute('popular'));
                        //   } else {
                        //     showCustomSnackBar('please_select_address_first'.tr);
                        //   }
                        // }),
                      ],
                    ),
                  ),

                  // Action Buttons (Search, Notification, Cart, Profile)
                  Row(
                    children: [
                      _buildIconButton(
                        context,
                        icon: CupertinoIcons.search,
                        onTap: () {
                          if (AddressHelper.getUserAddressFromSharedPref() != null) {
                            Get.toNamed(RouteHelper.getSearchRoute());
                          } else {
                            showCustomSnackBar('please_select_address_first'.tr);
                          }
                        },
                      ),
                      const SizedBox(width: 16),
                      _buildIconButton(
                        context,
                        icon: CupertinoIcons.bell_fill,
                        onTap: () {
                          if (AddressHelper.getUserAddressFromSharedPref() != null) {
                            Get.toNamed(RouteHelper.getNotificationRoute());
                          } else {
                            showCustomSnackBar('please_select_address_first'.tr);
                          }
                        },
                      ),
                      const SizedBox(width: 16),
                      _buildIconButton(
                        context,
                        icon: CupertinoIcons.cart_fill,
                        isCart: true,
                        onTap: () {
                          if (AddressHelper.getUserAddressFromSharedPref() != null) {
                            Get.toNamed(RouteHelper.getCartRoute());
                          } else {
                            showCustomSnackBar('please_select_address_first'.tr);
                          }
                        },
                      ),
                      const SizedBox(width: 20),

                      // Profile / Sign In Button
                      GetBuilder<AuthController>(builder: (authController) {
                        return InkWell(
                          onTap: () {
                            if (authController.isLoggedIn()) {
                              Get.toNamed(RouteHelper.getProfileRoute());
                            } else {
                              Get.dialog(
                                const Center(child: AuthDialogWidget(exitFromApp: false, backFromThis: false)),
                                barrierDismissible: false,
                              );
                            }
                          },
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                            decoration: BoxDecoration(
                              color: authController.isLoggedIn()
                                  ? Theme.of(context).primaryColor.withOpacity(0.1)
                                  : Theme.of(context).primaryColor,
                              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  authController.isLoggedIn() ? CupertinoIcons.person_fill : CupertinoIcons.lock,
                                  size: 18,
                                  color: authController.isLoggedIn()
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context).cardColor,
                                ),
                                const SizedBox(width: Dimensions.paddingSizeSmall),
                                Text(
                                  authController.isLoggedIn() ? 'profile'.tr : 'sign_in'.tr,
                                  style: robotoMedium.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: authController.isLoggedIn()
                                        ? Theme.of(context).primaryColor
                                        : Theme.of(context).cardColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      const SizedBox(width: 16),

                      // Mobile Menu Button (Hamburger)
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                        ),
                        child: IconButton(
                          onPressed: () {
                            Scaffold.of(context).openEndDrawer();
                          },
                          icon: Icon(
                            Icons.menu,
                            color: Theme.of(context).textTheme.bodyLarge!.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // Bottom Shadow
        Container(
          height: 1,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.transparent,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                offset: const Offset(0, 2),
                blurRadius: 6,
                spreadRadius: 0,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavMenuItem(BuildContext context, String title, Function onTap) {
    return TextHover(
      builder: (hovered) {
        return InkWell(
          onTap: onTap as void Function()?,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: hovered ? Theme.of(context).primaryColor : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              title,
              style: robotoMedium.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: hovered ? Theme.of(context).primaryColor : Theme.of(context).textTheme.bodyLarge!.color,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIconButton(BuildContext context, {required IconData icon, bool isCart = false, required Function onTap}) {
    return TextHover(
      builder: (hovered) {
        return Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: hovered ? Theme.of(context).primaryColor.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                onPressed: onTap as void Function()?,
                padding: EdgeInsets.zero,
                icon: Icon(
                  icon,
                  size: 22,
                  color: hovered ? Theme.of(context).primaryColor : Theme.of(context).textTheme.bodyLarge!.color,
                ),
              ),
              if (isCart)
                GetBuilder<CartController>(
                  builder: (cartController) {
                    return cartController.cartList.isNotEmpty
                        ? Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        height: 18,
                        width: 18,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).primaryColor,
                        ),
                        child: Text(
                          cartController.cartList.length.toString(),
                          style: robotoMedium.copyWith(
                            fontSize: 10,
                            color: Theme.of(context).cardColor,
                          ),
                        ),
                      ),
                    )
                        : const SizedBox();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Size get preferredSize => const Size(Dimensions.webMaxWidth, 131); // 50px top bar + 80px main nav + 1px shadow
}