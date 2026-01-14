import 'dart:io';

import 'package:flutter/material.dart';
import 'package:servicexprovider/components/cached_image_widget.dart';
import 'package:servicexprovider/main.dart';
import 'package:servicexprovider/utils/common.dart';
import 'package:servicexprovider/utils/constant.dart';
import 'package:servicexprovider/utils/extensions/string_extension.dart';
import 'package:servicexprovider/utils/images.dart';
import 'package:nb_utils/nb_utils.dart';

class CustomImagePicker extends StatefulWidget {
  final Function(List<File> files) onFileSelected;
  final Function(String value)? onRemoveClick;
  final List<String>? selectedImages;

  const CustomImagePicker({
    Key? key,
    required this.onFileSelected,
    this.selectedImages,
    this.onRemoveClick,
  }) : super(key: key);

  @override
  _CustomImagePickerState createState() => _CustomImagePickerState();
}

class _CustomImagePickerState extends State<CustomImagePicker> {
  List<File> imageFiles = [];

  @override
  void initState() {
    super.initState();
    afterBuildCreated(() {
      init();
    });
  }

  void init() async {
    if (widget.selectedImages.validate().isNotEmpty) {
      widget.selectedImages.validate().forEach((element) {
        if (element.validate().contains("http")) {
          imageFiles.add(File(element.validate()));
        } else {
          imageFiles.add(File(element.validate()));
          widget.onFileSelected.call(imageFiles);
        }
      });
      setState(() {});
    }
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = appStore.isDarkMode;

    return Column(
      key: widget.key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () async {
            await showInDialog(
              context,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              title: Text(
                languages.chooseAction,
                style:
                    boldTextStyle(color: isDark ? Colors.white : Colors.black),
              ),
              builder: (p0) {
                return FilePickerDialog(isSelected: false);
              },
              barrierColor:
                  Colors.black54, // ensures overlay looks good in dark
              backgroundColor: isDark ? Colors.grey[900] : Colors.white,
            ).then((file) async {
              if (file != null) {
                if (file == GalleryFileTypes.CAMERA) {
                  await getCameraImage().then((value) {
                    if (imageFiles.validate().isNotEmpty) {
                      imageFiles.insert(0, value);
                    } else {
                      imageFiles.add(value);
                    }
                    setState(() {});
                  });
                } else if (file == GalleryFileTypes.GALLERY) {
                  await getMultipleImageSource().then((value) {
                    if (imageFiles.validate().isNotEmpty) {
                      value.forEach((element) {
                        imageFiles.add(element);
                      });
                    } else {
                      imageFiles = value;
                    }
                    setState(() {});
                  });
                }
                widget.onFileSelected.call(imageFiles);
              }
            });
          },
          child: DottedBorderWidget(
            color: context.primaryColor,
            radius: defaultRadius,
            child: Container(
              padding: const EdgeInsets.all(26),
              alignment: Alignment.center,
              decoration: boxDecorationWithShadow(
                blurRadius: 0,
                backgroundColor: isDark ? Colors.grey[850]! : Colors.white,
                borderRadius: radius(),
              ),
              child: Column(
                children: [
                  ic_no_photo.iconImage(
                    size: 46,
                    color: isDark ? Colors.white70 : context.iconColor,
                  ),
                  8.height,
                  Text(
                    languages.chooseImage,
                    style: secondaryTextStyle(
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        16.height,
        Text(
          languages.selectImgNote,
          style: secondaryTextStyle(
            size: 10,
            color: isDark ? Colors.white54 : Colors.black54,
          ),
        ),
        16.height,
        HorizontalList(
          itemCount: imageFiles.length,
          spacing: 16,
          itemBuilder: (context, index) {
            bool isNetworkImage = imageFiles[index].path.contains("http");
            return Stack(
              clipBehavior: Clip.none,
              children: [
                if (isNetworkImage)
                  CachedImageWidget(
                    url: imageFiles[index].path,
                    height: 80,
                    width: 80,
                    fit: BoxFit.cover,
                    radius: defaultRadius,
                  )
                else
                  Image.file(
                    File(imageFiles[index].path),
                    height: 80,
                    width: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return PlaceHolderWidget(
                        height: 80,
                        alignment: Alignment.center,
                      );
                    },
                  ).cornerRadiusWithClipRRect(defaultRadius),
                Positioned(
                  top: -22,
                  right: -20,
                  child: IconButton(
                    onPressed: () {
                      widget.onRemoveClick?.call(imageFiles[index].path);
                    },
                    icon: const Icon(
                      Icons.dangerous_outlined,
                      color: Colors.red,
                    ),
                  ),
                )
              ],
            );
          },
        ),
      ],
    );
  }
}

class FilePickerDialog extends StatelessWidget {
  final bool isSelected;

  FilePickerDialog({this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    bool isDark = appStore.isDarkMode;

    return SizedBox(
      width: context.width(),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.white, // fix bg
          borderRadius: radius(defaultRadius),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SettingItemWidget(
              title: languages.removeImage,
              titleTextStyle: primaryTextStyle(
                color: isDark ? Colors.white : Colors.black, // fix text
              ),
              leading: Icon(Icons.close,
                  color: isDark ? Colors.white70 : context.iconColor),
              onTap: () {
                finish(context, GalleryFileTypes.CANCEL);
              },
            ).visible(isSelected),
            SettingItemWidget(
              title: languages.camera,
              titleTextStyle: primaryTextStyle(
                color: isDark ? Colors.white : Colors.black,
              ),
              leading: Icon(LineIcons.camera,
                  color: isDark ? Colors.white70 : context.iconColor),
              onTap: () {
                finish(context, GalleryFileTypes.CAMERA);
              },
            ).visible(!isWeb),
            SettingItemWidget(
              title: languages.lblGallery,
              titleTextStyle: primaryTextStyle(
                color: isDark ? Colors.white : Colors.black,
              ),
              leading: Icon(LineIcons.image_1,
                  color: isDark ? Colors.white70 : context.iconColor),
              onTap: () {
                finish(context, GalleryFileTypes.GALLERY);
              },
            ),
          ],
        ),
      ),
    );
  }
}
