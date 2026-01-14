import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:servicexprovider/main.dart';
import 'package:servicexprovider/models/caregory_response.dart';
import 'package:servicexprovider/networks/network_utils.dart';
import 'package:servicexprovider/networks/rest_apis.dart';
import 'package:servicexprovider/utils/common.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:servicexprovider/utils/configs.dart';
import 'package:http/http.dart' as http;

import '../../../models/static_data_model.dart';

class CategorySubCatDropDown extends StatefulWidget {
  final int? categoryId;
  final int? subCategoryId;
  final Function(int? val) onCategorySelect;
  final Function(int? val) onSubCategorySelect;
  final bool? isCategoryValidate;
  final bool? isSubCategoryValidate;
  final Color? fillColor;

  CategorySubCatDropDown({
    this.categoryId,
    this.subCategoryId,
    required this.onSubCategorySelect,
    required this.onCategorySelect,
    this.isSubCategoryValidate,
    this.isCategoryValidate,
    this.fillColor,
  });

  @override
  State<CategorySubCatDropDown> createState() => _CategorySubCatDropDownState();
}

class _CategorySubCatDropDownState extends State<CategorySubCatDropDown> {
  List<CategoryData> categoryList = [];
  List<CategoryData> subCategoryList = [];

  CategoryData? selectedCategory;
  CategoryData? selectedSubCategory;

  @override
  void initState() {
    super.initState();
    init();
  }

  void init() async {
    getCategory();
  }

  Future<void> getSubCategory({required int categoryId}) async {
    await getSubCategoryList(catId: categoryId.toInt()).then((value) {
      subCategoryList = value.data.validate();

      if (widget.subCategoryId != null) {
        selectedSubCategory = value.data!
            .firstWhere((element) => element.id == widget.subCategoryId);
        widget.onSubCategorySelect.call(selectedSubCategory?.id.validate());
      }

      setState(() {});
    }).catchError((e) {
      log(e.toString());
    });
  }

  Future<void> getCategory() async {
    appStore.setLoading(true);

    await getCategoryList(perPage: 'all').then((value) {
      categoryList = value.data!;

      if (widget.categoryId != null) {
        selectedCategory = value.data!
            .firstWhere((element) => element.id == widget.categoryId);
        widget.onCategorySelect.call(selectedCategory?.id.validate());

        if (widget.subCategoryId != null) {
          getSubCategory(categoryId: selectedCategory!.id.validate());
        }
      }
      setState(() {});
    }).catchError((e) {
      toast(e.toString(), print: true);
    });

    appStore.setLoading(false);
  }

  void _showAddCategoryDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: AddCategoryBottomSheet(), // 👈 your widget
          ),
        );
      },
    );
  }

  Future<dynamic> postApi(
    String endpoint, {
    required Map<String, String> headers,
    required Map<String, dynamic> body,
  }) async {
    try {
      print(BASE_URL + endpoint);
      final Uri url = Uri.parse(BASE_URL + endpoint);

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Successful request
        return jsonDecode(response.body);
      } else {
        print(
            "Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}");
        throw Exception(
            "Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}");
      }
    } catch (e) {
      throw Exception("Failed to POST to $endpoint: $e");
    }
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  String getStringValue() {
    if (selectedCategory == null) {
      return languages.hintSelectCategory;
    } else {
      return languages.lblSelectSubCategory;
    }
  }

  final CategoryData addNewCategoryItem =
      CategoryData(id: -1, name: "➕ Add New Category");
  final CategoryData addNewSubCategoryItem =
      CategoryData(id: -1, name: "➕ Add New Subcategory");

  bool isNewCategoryChosen = false;
  bool isNewSubCategoryChosen = false;

  @override
  Widget build(BuildContext context) {
    print("isNewCategoryChosen: $isNewCategoryChosen");
    print("isNewSubCategoryChosen: $isNewSubCategoryChosen");
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Category dropdown
          DropdownButtonFormField<CategoryData>(
            decoration: inputDecoration(
              context,
              fillColor: widget.fillColor ?? context.scaffoldBackgroundColor,
              hint: languages.hintSelectCategory,
            ),
            value: categoryList.contains(selectedCategory) ||
                    selectedCategory == addNewCategoryItem
                ? selectedCategory
                : null,
            dropdownColor: context.scaffoldBackgroundColor,
            items: [
              ...categoryList.map((data) {
                return DropdownMenuItem<CategoryData>(
                  value: data,
                  child: Text(data.name.validate(), style: primaryTextStyle()),
                );
              }).toList(),
              DropdownMenuItem<CategoryData>(
                value: addNewCategoryItem,
                child: Text(
                  "➕ Add New Category",
                  style: primaryTextStyle(color: Colors.blue),
                ),
              ),
            ],
            onChanged: (CategoryData? value) async {
              if (value == null) return;

              setState(() => isNewCategoryChosen = false);

              if (value == addNewCategoryItem) {
                _showAddCategoryDialog();
                setState(() {
                  isNewCategoryChosen = true;
                  selectedCategory = addNewCategoryItem; // keep consistent
                });
                subCategoryList.clear();
                widget.onSubCategorySelect.call(null);
                return;
              }

              setState(() {
                selectedCategory = value;
              });

              widget.onCategorySelect.call(selectedCategory!.id.validate());
              if (selectedSubCategory != null) {
                setState(() {
                  selectedSubCategory = null;
                  subCategoryList.clear();
                });
                widget.onSubCategorySelect.call(null);
              }

              getSubCategory(categoryId: value.id.validate());
            },
          ),

          16.height,

          /// Show subcategory dropdown only if NOT new category
          if (!isNewCategoryChosen)
            DropdownButtonFormField<CategoryData>(
              decoration: inputDecoration(
                context,
                fillColor: context.scaffoldBackgroundColor,
                hint: getStringValue(),
              ),
              value: subCategoryList.contains(selectedSubCategory) ||
                      selectedSubCategory == addNewSubCategoryItem
                  ? selectedSubCategory
                  : null,
              dropdownColor: context.scaffoldBackgroundColor,
              items: [
                ...subCategoryList.map((data) {
                  return DropdownMenuItem<CategoryData>(
                    value: data,
                    child:
                        Text(data.name.validate(), style: primaryTextStyle()),
                  );
                }).toList(),
                DropdownMenuItem<CategoryData>(
                  value: addNewSubCategoryItem,
                  child: Text(
                    "➕ Add New Subcategory",
                    style: primaryTextStyle(color: Colors.blue),
                  ),
                ),
              ],
              onChanged: (CategoryData? value) async {
                if (value == null) return;

                if (value == addNewSubCategoryItem) {
                  _showAddCategoryDialog();
                  setState(() {
                    isNewSubCategoryChosen = true;
                    selectedSubCategory = addNewSubCategoryItem;
                  });
                  return;
                }

                setState(() {
                  isNewSubCategoryChosen = false;
                  selectedSubCategory = value;
                });

                widget.onSubCategorySelect
                    .call(selectedSubCategory!.id.validate());
              },
            ),

          /// Show note if new category OR new subcategory chosen
          if (isNewCategoryChosen || isNewSubCategoryChosen) ...[
            16.height,
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "⚠️ Important: New categories or subcategories will be sent to the admin for approval. "
                "You can either wait for approval before using them, or select an existing valid category to proceed immediately.",
                style: primaryTextStyle(color: Colors.black87, size: 14),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AddCategoryBottomSheet extends StatefulWidget {
  @override
  _AddCategoryBottomSheetState createState() => _AddCategoryBottomSheetState();
}

class _AddCategoryBottomSheetState extends State<AddCategoryBottomSheet> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController subNameController = TextEditingController();
  final TextEditingController subDescriptionController =
      TextEditingController();

  StaticDataModel? selectedOption; // For "Category / Subcategory / Both"
  CategoryData? selectedCategory; // For subcategory dropdown

  List<StaticDataModel> optionList = [
    StaticDataModel(key: "category", value: "Category"),
    StaticDataModel(key: "subcategory", value: "Subcategory"),
    StaticDataModel(key: "both", value: "Both"),
  ];

  List<CategoryData> categoryList = [];

  final CategoryData addNewCategoryItem =
      CategoryData(id: -1, name: "➕ Add New Category");

  Color categoryColor = const Color(0xFF1976D2);
  Color subcategoryColor = const Color(0xFFEF6C00);

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  /// Fetch categories from API
  Future<void> _loadCategories() async {
    try {
      appStore.setLoading(true);
      var res = await getCategoryList(perPage: 'all');
      categoryList = res.data ?? [];
      setState(() {});
    } catch (e) {
      toast("Failed to load categories: $e");
    } finally {
      appStore.setLoading(false);
    }
  }

  Future<void> _submit() async {
    if (selectedOption == null) {
      toast("Please choose an option");
      return;
    }

    final requestType = selectedOption!.key!.toLowerCase();

    Map<String, dynamic> body = {
      "request_type": requestType,
      "_token": "${appStore.token}",
    };

    // Category part
    if (requestType == "category" || requestType == "both") {
      if (nameController.text.trim().isEmpty) {
        toast("Category name is required");
        return;
      }
      body["name"] = nameController.text.trim();
      body["description"] = descriptionController.text.trim().isNotEmpty
          ? descriptionController.text.trim()
          : null;
      body["color"] = "#${categoryColor.value.toRadixString(16).substring(2)}";
    }

    // Subcategory part
    if (requestType == "subcategory" || requestType == "both") {
      if (subNameController.text.trim().isEmpty) {
        toast("Subcategory name is required");
        return;
      }
      body["subcategory_name"] = subNameController.text.trim();
      body["subcategory_description"] =
          subDescriptionController.text.trim().isNotEmpty
              ? subDescriptionController.text.trim()
              : null;
      body["color"] =
          "#${subcategoryColor.value.toRadixString(16).substring(2)}";

      // parent_category_id is required only for Subcategory
      if (requestType == "subcategory") {
        if (selectedCategory == null || selectedCategory!.id == -1) {
          toast("Please select a parent category");
          return;
        }
        body["parent_category_id"] = selectedCategory!.id;
      }
    }

    log("Submitting body: $body");

    try {
      appStore.setLoading(true);
      await postApi(
        "category-request",
        headers: buildHeaderTokens(),
        body: body,
      );
      toast("Submitted successfully!");
      Navigator.pop(context);
    } catch (e) {
      toast("Error: $e");
    } finally {
      appStore.setLoading(false);
    }
  }

  Future<dynamic> postApi(
    String endpoint, {
    required Map<String, String> headers,
    required Map<String, dynamic> body,
  }) async {
    try {
      print(BASE_URL + endpoint);
      final Uri url = Uri.parse(BASE_URL + endpoint);

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        print(
            "Sucess ${response.statusCode}: ${response.reasonPhrase}\n${response.body}");
        return jsonDecode(response.body);
      } else {
        print(
            "Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}");
        throw Exception(
            "Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}");
      }
    } catch (e) {
      throw Exception("Failed to POST to $endpoint: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Text(
              "➕ Add Category / Subcategory",
              style: boldTextStyle(size: 18, color: context.primaryColor),
              textAlign: TextAlign.center,
            ),
            20.height,

            /// Choose option
            DropdownButtonFormField<StaticDataModel>(
              isExpanded: true,
              value: selectedOption,
              items: optionList.map((StaticDataModel data) {
                return DropdownMenuItem<StaticDataModel>(
                  value: data,
                  child: Text(
                    data.value.validate(),
                    style: primaryTextStyle(),
                  ),
                );
              }).toList(),
              dropdownColor: appStore.isDarkMode ? Colors.black : Colors.white,
              decoration: inputDecoration(
                context,
                hint: "Choose what to add",
              ),
              onChanged: (value) => setState(() => selectedOption = value),
            ),
            20.height,

            /// Category Fields
            if (selectedOption?.key == "category" ||
                selectedOption?.key == "both") ...[
              Text("🗂️ Category", style: boldTextStyle()),
              12.height,
              AppTextField(
                controller: nameController,
                textFieldType: TextFieldType.NAME,
                decoration: inputDecoration(
                  context,
                  hint: "Category Title",
                  prefixIcon: Icon(Icons.category, color: categoryColor),
                ),
              ),
              12.height,
              AppTextField(
                controller: descriptionController,
                textFieldType: TextFieldType.MULTILINE,
                decoration: inputDecoration(
                  context,
                  hint: "Category Description",
                  prefixIcon:
                      Icon(Icons.description_outlined, color: categoryColor),
                ),
              ),
              20.height,
            ],

            /// Subcategory Fields
            if (selectedOption?.key == "subcategory" ||
                selectedOption?.key == "both") ...[
              Text("📂 Subcategory", style: boldTextStyle()),
              12.height,
              if (selectedOption?.key == "subcategory")
                DropdownButtonFormField<CategoryData>(
                  decoration: inputDecoration(
                    context,
                    fillColor: context.scaffoldBackgroundColor,
                    hint: languages.hintSelectCategory,
                  ),
                  value: categoryList.contains(selectedCategory)
                      ? selectedCategory
                      : null,
                  dropdownColor:
                      appStore.isDarkMode ? Colors.black : Colors.white,
                  items: categoryList.map((data) {
                    return DropdownMenuItem<CategoryData>(
                      value: data,
                      child:
                          Text(data.name.validate(), style: primaryTextStyle()),
                    );
                  }).toList(),
                  onChanged: (value) =>
                      setState(() => selectedCategory = value),
                ),
              12.height,
              AppTextField(
                controller: subNameController,
                textFieldType: TextFieldType.NAME,
                decoration: inputDecoration(
                  context,
                  hint: "Subcategory Title",
                  prefixIcon: Icon(Icons.label, color: subcategoryColor),
                ),
              ),
              12.height,
              AppTextField(
                controller: subDescriptionController,
                textFieldType: TextFieldType.MULTILINE,
                decoration: inputDecoration(
                  context,
                  hint: "Subcategory Description",
                  prefixIcon: Icon(Icons.text_snippet, color: subcategoryColor),
                ),
              ),
              20.height,
            ],

            /// Submit button
            AppButton(
              color: context.primaryColor,
              text: "✅ Submit",
              textStyle: boldTextStyle(color: Colors.white),
              width: context.width(),
              onTap: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
