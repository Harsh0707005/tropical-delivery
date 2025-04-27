import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';

class ModuleWidget extends StatelessWidget {
  const ModuleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(builder: (splashController) {
      if (!ResponsiveHelper.isDesktop(context) ||
          splashController.configModel!.module != null ||
          splashController.moduleList == null ||
          splashController.moduleList!.length <= 1) {
        return const SizedBox();
      }

      return Container(
        width: 85,
        padding: const EdgeInsets.symmetric(
          vertical: Dimensions.paddingSizeDefault,
          horizontal: Dimensions.paddingSizeSmall,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.horizontal(
            right: Radius.circular(Dimensions.radiusExtraLarge),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(3, 0),
              spreadRadius: 2,
            )
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
              margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).disabledColor.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                'Stores',
                style: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Module List
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                controller: ScrollController(),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: splashController.moduleList!.length,
                  padding: EdgeInsets.zero,
                  separatorBuilder: (context, index) => const SizedBox(height: Dimensions.paddingSizeDefault),
                  itemBuilder: (context, index) {
                    bool isSelected = splashController.module != null &&
                        splashController.moduleList![index].id == splashController.module!.id;

                    return Tooltip(
                      message: splashController.moduleList![index].moduleName,
                      padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: const BorderRadius.all(Radius.circular(Dimensions.radiusSmall)),
                      ),
                      textStyle: robotoRegular.copyWith(
                        color: Colors.white,
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                      preferBelow: false,
                      verticalOffset: 20,
                      child: InkWell(
                        onTap: () => splashController.switchModule(index, false),
                        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                            color: isSelected
                                ? Theme.of(context).primaryColor.withOpacity(0.15)
                                : Theme.of(context).cardColor,
                            boxShadow: isSelected
                                ? [
                              BoxShadow(
                                color: Theme.of(context).primaryColor.withOpacity(0.2),
                                blurRadius: 5,
                                spreadRadius: 1,
                              )
                            ]
                                : null,
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Theme.of(context).disabledColor.withOpacity(0.2),
                              width: 1.5,
                            ),
                          ),
                          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    height: 50,
                                    width: 50,
                                    padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Theme.of(context).primaryColor.withOpacity(0.1)
                                          : Theme.of(context).disabledColor.withOpacity(0.05),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  isSelected
                                      ? Positioned(
                                    left: 0,
                                    child: Container(
                                      height: 16,
                                      width: 4,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).primaryColor,
                                        borderRadius: const BorderRadius.horizontal(
                                          right: Radius.circular(Dimensions.radiusSmall),
                                        ),
                                      ),
                                    ),
                                  )
                                      : const SizedBox(),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                    child: CustomImage(
                                      image: '${splashController.moduleList![index].iconFullUrl}',
                                      height: 32,
                                      width: 32,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                              Text(
                                splashController.moduleList![index].moduleName ?? '',
                                style: robotoMedium.copyWith(
                                  fontSize: 10,
                                  color: isSelected
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context).textTheme.bodyLarge!.color,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Mini Help Button
          ],
        ),
      );
    });
  }
}