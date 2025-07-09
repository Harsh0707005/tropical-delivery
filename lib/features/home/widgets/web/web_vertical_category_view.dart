import 'package:sixam_mart/features/category/controllers/category_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/home/widgets/web/widgets/arrow_icon_button.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/common/widgets/hover/text_hover.dart';

class WebVerticalCategoryView extends StatefulWidget {
  final CategoryController categoryController;
  const WebVerticalCategoryView({super.key, required this.categoryController});

  @override
  State<WebVerticalCategoryView> createState() => _WebVerticalCategoryViewState();
}

class _WebVerticalCategoryViewState extends State<WebVerticalCategoryView> {
  ScrollController scrollController = ScrollController();
  bool showBackButton = false;
  bool showForwardButton = false;
  bool isFirstTime = true;

  @override
  void initState() {
    scrollController.addListener(_checkScrollPosition);
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _checkScrollPosition() {
    setState(() {
      if (scrollController.position.pixels <= 0) {
        showBackButton = false;
      } else {
        showBackButton = true;
      }

      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent) {
        showForwardButton = false;
      } else {
        showForwardButton = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isPharmacy = Get.find<SplashController>().module != null && Get.find<SplashController>().module!.moduleType.toString() == AppConstants.pharmacy;
    bool isFood = Get.find<SplashController>().module != null && Get.find<SplashController>().module!.moduleType.toString() == AppConstants.food;

    if(widget.categoryController.categoryList != null && widget.categoryController.categoryList!.length > 9 && isFirstTime){
      showForwardButton = true;
      isFirstTime = false;
    }

    return isPharmacy ? PharmacyCategoryView(categoryController: widget.categoryController) : isFood ? FoodCategoryView(categoryController: widget.categoryController) : Stack(children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        SizedBox(
          height: Get.height * 0.8, width: Get.width,
          child: widget.categoryController.categoryList != null ? GridView.builder(
            controller: scrollController,
            physics: const BouncingScrollPhysics(),
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeDefault),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: (Get.width / 300).floor(),
              childAspectRatio: 2.5,
              crossAxisSpacing: Dimensions.paddingSizeSmall,
              mainAxisSpacing: Dimensions.paddingSizeSmall,
            ),
            itemCount: widget.categoryController.categoryList!.length,
            itemBuilder: (context, index) {
              return InkWell(
                hoverColor: Colors.transparent,
                onTap: () => Get.toNamed(RouteHelper.getCategoryItemRoute(
                  widget.categoryController.categoryList![index].id, widget.categoryController.categoryList![index].name!,
                )),
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                child: TextHover(
                    builder: (hovered) {
                      return Container(
                        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                          boxShadow: hovered ? [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 1,
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            )
                          ] : null,
                          border: Border.all(color: hovered ? Theme.of(context).primaryColor : Colors.transparent, width: 1.5),
                        ),
                        child: Row(children: [
                          Container(
                            width: 95,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                              color: Theme.of(context).primaryColor.withOpacity(0.1),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                              child: CustomImage(
                                isHovered: hovered,
                                image: '${widget.categoryController.categoryList![index].imageFullUrl}',
                                height: 95, width: 95, fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: Dimensions.paddingSizeDefault),

                          Expanded(child: Text(
                            widget.categoryController.categoryList![index].name!,
                            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyMedium!.color),
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                          )),
                        ]),
                      );
                    }
                ),
              );
            },
          ) : WebCategoryShimmer(categoryController: widget.categoryController),
        ),
      ]),

    //   if(showForwardButton)
    //     Positioned(
    //       bottom: 0, right: 0,
    //       child: ArrowIconButton(
    //         onTap: () => scrollController.animateTo(scrollController.offset + Dimensions.webMaxWidth,
    //             duration: const Duration(milliseconds: 500), curve: Curves.easeInOut),
    //       ),
    //     ),

    //   if(showBackButton)
    //     Positioned(
    //       bottom: 0, left: 0,
    //       child: ArrowIconButton(
    //         onTap: () => scrollController.animateTo(scrollController.offset - Dimensions.webMaxWidth,
    //             duration: const Duration(milliseconds: 500), curve: Curves.easeInOut),
    //         isRight: false,
    //       ),
    //     ),
    ]);
  }
}

class PharmacyCategoryView extends StatefulWidget {
  final CategoryController categoryController;
  const PharmacyCategoryView({super.key, required this.categoryController});

  @override
  State<PharmacyCategoryView> createState() => _PharmacyCategoryViewState();
}

class _PharmacyCategoryViewState extends State<PharmacyCategoryView> {

  ScrollController scrollController = ScrollController();
  bool showBackButton = false;
  bool showForwardButton = false;
  bool isFirstTime = true;

  @override
  void initState() {
    scrollController.addListener(_checkScrollPosition);
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _checkScrollPosition() {
    setState(() {
      if (scrollController.position.pixels <= 0) {
        showBackButton = false;
      } else {
        showBackButton = true;
      }

      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent) {
        showForwardButton = false;
      } else {
        showForwardButton = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    if(widget.categoryController.categoryList != null && widget.categoryController.categoryList!.length > 9 && isFirstTime){
      showForwardButton = true;
      isFirstTime = false;
    }

    return Stack(children: [

      Padding(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          SizedBox(
            height: Get.height * 0.8, width: Get.width,
            child: widget.categoryController.categoryList != null ? GridView.builder(
              controller: scrollController,
              physics: const BouncingScrollPhysics(),
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: (Get.width / 300).floor(),
                childAspectRatio: 2.5,
                crossAxisSpacing: Dimensions.paddingSizeSmall,
                mainAxisSpacing: Dimensions.paddingSizeSmall,
              ),
              itemCount: widget.categoryController.categoryList!.length,
              itemBuilder: (context, index) {
                return TextHover(
                    builder: (hovered) {
                      return InkWell(
                        hoverColor: Colors.transparent,
                        onTap: () => Get.toNamed(RouteHelper.getCategoryItemRoute(
                          widget.categoryController.categoryList![index].id, widget.categoryController.categoryList![index].name!,
                        )),
                        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                            boxShadow: hovered ? [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                spreadRadius: 1,
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              )
                            ] : null,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Theme.of(context).primaryColor.withOpacity(0.2),
                                Theme.of(context).cardColor.withOpacity(0.2),
                              ],
                            ),
                            border: Border.all(color: hovered ? Theme.of(context).primaryColor : Colors.transparent, width: 1.5),
                          ),
                          child: Row(children: [
                            ClipRRect(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(Dimensions.radiusLarge),
                                bottomLeft: Radius.circular(Dimensions.radiusLarge),
                              ),
                              child: CustomImage(
                                isHovered: hovered,
                                image: '${widget.categoryController.categoryList![index].imageFullUrl}',
                                height: 120, width: 120, fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeDefault),

                            Expanded(child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                              child: Text(
                                widget.categoryController.categoryList![index].name!,
                                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyMedium!.color),
                                maxLines: 2, overflow: TextOverflow.ellipsis,
                              ),
                            )),
                          ]),
                        ),
                      );
                    }
                );
              },
            ) : WebPharmacyShimmerView(categoryController: widget.categoryController),
          ),
        ]),
      ),

    //   if(showForwardButton)
    //     Positioned(
    //       bottom: 0, right: 0,
    //       child: ArrowIconButton(
    //         onTap: () => scrollController.animateTo(scrollController.offset + Dimensions.webMaxWidth,
    //             duration: const Duration(milliseconds: 500), curve: Curves.easeInOut),
    //       ),
    //     ),

    //   if(showBackButton)
    //     Positioned(
    //       bottom: 0, left: 0,
    //       child: ArrowIconButton(
    //         onTap: () => scrollController.animateTo(scrollController.offset - Dimensions.webMaxWidth,
    //             duration: const Duration(milliseconds: 500), curve: Curves.easeInOut),
    //         isRight: false,
    //       ),
    //     ),

    ]);
  }
}

class FoodCategoryView extends StatefulWidget {
  final CategoryController categoryController;
  const FoodCategoryView({super.key, required this.categoryController});

  @override
  State<FoodCategoryView> createState() => _FoodCategoryViewState();
}

class _FoodCategoryViewState extends State<FoodCategoryView> {

  ScrollController scrollController = ScrollController();
  bool showBackButton = false;
  bool showForwardButton = false;
  bool isFirstTime = true;

  @override
  void initState() {
    scrollController.addListener(_checkScrollPosition);
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _checkScrollPosition() {
    setState(() {
      if (scrollController.position.pixels <= 0) {
        showBackButton = false;
      } else {
        showBackButton = true;
      }

      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent) {
        showForwardButton = false;
      } else {
        showForwardButton = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    if(widget.categoryController.categoryList != null && widget.categoryController.categoryList!.length > 8 && isFirstTime){
      showForwardButton = true;
      isFirstTime = false;
    }
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool hideTitle = screenWidth > 1500; // adjust threshold as needed

    return Stack(children: [

      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        SizedBox(
          height: Get.height * 0.8, width: Get.width,
          child: widget.categoryController.categoryList != null ? GridView.builder(
            controller: scrollController,
            physics: const BouncingScrollPhysics(),
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeDefault),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: (Get.width / 300).floor(),
              childAspectRatio: 2.5,
              crossAxisSpacing: Dimensions.paddingSizeSmall,
              mainAxisSpacing: Dimensions.paddingSizeSmall,
            ),
            itemCount: widget.categoryController.categoryList!.length,
            itemBuilder: (context, index) {
              return TextHover(
                  builder: (hovered) {
                    return InkWell(
                      hoverColor: Colors.transparent,
                      onTap: () => Get.toNamed(RouteHelper.getCategoryItemRoute(
                        widget.categoryController.categoryList![index].id, widget.categoryController.categoryList![index].name!,
                      )),
                      borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                          color: Theme.of(context).cardColor,
                          boxShadow: hovered ? [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 1,
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            )
                          ] : null,
                          border: Border.all(color: hovered ? Theme.of(context).primaryColor : Colors.transparent, width: 1.5),
                        ),
                        child: hideTitle
                        ? Center(
                            child: Container(
                            width: 130,
                            height: 130,
                            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                                color: Colors.white,
                            ),
                            child: ClipRRect(
                                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                                child: CustomImage(
                                isHovered: hovered,
                                image: '${widget.categoryController.categoryList![index].imageFullUrl}',
                                fit: BoxFit.contain,
                                ),
                            ),
                            ),
                        )
                        : Row(
                            children: [
                            Padding(
                                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                child: Container(
                                width: 130,
                                height: 130,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                                    color: Colors.white,
                                ),
                                child: ClipRRect(
                                    borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                                    child: CustomImage(
                                    isHovered: hovered,
                                    image: '${widget.categoryController.categoryList![index].imageFullUrl}',
                                    fit: BoxFit.contain,
                                    ),
                                ),
                                ),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeSmall),
                            Expanded(
                                child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                                child: Text(
                                    widget.categoryController.categoryList![index].name!,
                                    style: robotoMedium.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: Theme.of(context).textTheme.bodyMedium!.color,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                ),
                                ),
                            ),
                            ],
                        ),

                      ),
                    );
                  }
              );
            },
          ) : WebFoodCategoryShimmer(categoryController: widget.categoryController),
        ),
      ]),

    //   if(showForwardButton)
    //     Positioned(
    //       bottom: 0, right: 0,
    //       child: ArrowIconButton(
    //         onTap: () => scrollController.animateTo(scrollController.offset + Dimensions.webMaxWidth,
    //             duration: const Duration(milliseconds: 500), curve: Curves.easeInOut),
    //       ),
    //     ),

    //   if(showBackButton)
    //     Positioned(
    //       bottom: 0, left: 0,
    //       child: ArrowIconButton(
    //         onTap: () => scrollController.animateTo(scrollController.offset - Dimensions.webMaxWidth,
    //             duration: const Duration(milliseconds: 500), curve: Curves.easeInOut),
    //         isRight: false,
    //       ),
    //     ),
    ]);
  }
}

class WebFoodCategoryShimmer extends StatelessWidget {
  final CategoryController categoryController;
  const WebFoodCategoryShimmer({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: (Get.width / 300).floor(),
        childAspectRatio: 2.5,
        crossAxisSpacing: Dimensions.paddingSizeSmall,
        mainAxisSpacing: Dimensions.paddingSizeSmall,
      ),
      itemCount: 10,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeDefault),
      itemBuilder: (context, index) {
        return Shimmer(
          duration: const Duration(seconds: 2),
          enabled: true,
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            ),
            child: Row(children: [
              Container(
                width: 130,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.radiusLarge), color: Colors.grey[300]),
                height: 130,
              ),
              const SizedBox(width: Dimensions.paddingSizeDefault),

              Expanded(
                child: Container(
                  height: 15, color: Colors.grey[300],
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class WebCategoryShimmer extends StatelessWidget {
  final CategoryController categoryController;
  const WebCategoryShimmer({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Get.height * 0.8,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: (Get.width / 300).floor(),
          childAspectRatio: 2.5,
          crossAxisSpacing: Dimensions.paddingSizeSmall,
          mainAxisSpacing: Dimensions.paddingSizeSmall,
        ),
        itemCount: 10,
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeDefault),
        itemBuilder: (context, index) {
          return Shimmer(
            duration: const Duration(seconds: 2),
            enabled: categoryController.categoryList == null,
            child: Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
              ),
              child: Row(children: [
                Container(
                  width: 95,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.radiusLarge), color: Colors.grey[300]),
                  height: 95,
                ),
                const SizedBox(width: Dimensions.paddingSizeDefault),

                Expanded(
                  child: Container(height: 15, color: Colors.grey[300]),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class WebPharmacyShimmerView extends StatelessWidget {
  final CategoryController categoryController;
  const WebPharmacyShimmerView({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: (Get.width / 300).floor(),
        childAspectRatio: 2.5,
        crossAxisSpacing: Dimensions.paddingSizeSmall,
        mainAxisSpacing: Dimensions.paddingSizeSmall,
      ),
      itemCount: 12,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      itemBuilder: (context, index) {
        return Shimmer(
          duration: const Duration(seconds: 2),
          enabled: true,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            ),
            child: Row(children: [
              Container(
                width: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(Dimensions.radiusLarge),
                      bottomLeft: Radius.circular(Dimensions.radiusLarge)
                  ),
                  color: Colors.grey[300],
                ),
                height: 120,
              ),
              const SizedBox(width: Dimensions.paddingSizeDefault),

              Expanded(
                child: Container(
                  height: 15, color: Colors.grey[300],
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}