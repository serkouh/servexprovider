import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:servicexprovider/components/app_widgets.dart';
import 'package:servicexprovider/components/empty_error_state_widget.dart';
import 'package:servicexprovider/main.dart';
import 'package:servicexprovider/networks/network_utils.dart';
import 'package:servicexprovider/utils/configs.dart'; // for height, width, toast, boldTextStyle, etc.
import 'package:http/http.dart' as http;

class MyCategoryRequestsPage extends StatefulWidget {
  const MyCategoryRequestsPage({Key? key}) : super(key: key);

  @override
  _MyCategoryRequestsPageState createState() => _MyCategoryRequestsPageState();
}

class _MyCategoryRequestsPageState extends State<MyCategoryRequestsPage> {
  List<CategoryRequest> requests = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchCategoryRequests();
  }

  Future<void> fetchCategoryRequests() async {
    try {
      appStore.setLoading(true);

      final res = await getApi(
        'my-category-requests',
        headers: buildHeaderTokens(),
      );
      print(res);
      if (res['data'] != null) {
        final List<dynamic> list = res['data'];
        requests = list.map((e) => CategoryRequest.fromJson(e)).toList();
      } else {
        toast('Failed to load requests');
      }
    } catch (e) {
      toast("Error: $e");
    } finally {
      appStore.setLoading(false);
      setState(() {});
    }
  }

  Future<dynamic> getApi(
    String endpoint, {
    required Map<String, String> headers,
  }) async {
    try {
      print(BASE_URL + endpoint);
      final Uri url = Uri.parse(BASE_URL + endpoint);

      final response = await http.get(
        url,
        headers: headers,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        print("----------------------------------");
        print(response.body);
        return jsonDecode(response.body);
      } else {
        print(
            "Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}");
        throw Exception(
            "Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}");
      }
    } catch (e) {
      throw Exception("Failed to GET from $endpoint: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget(
        'My Category Requests',
        textColor: white,
        color: context.primaryColor,
      ),
      body: Stack(
        children: [
          AnimatedScrollView(
            padding: EdgeInsets.all(12),
            children: [
              8.height,
              AnimatedListView(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(vertical: 8),
                itemCount: requests.length,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final req = requests[index];
                  return Container(
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.symmetric(vertical: 6),
                    decoration: boxDecorationWithRoundedCorners(
                      backgroundColor: context.cardColor,
                      border: Border.all(
                        color: req.status == 'approved'
                            ? Colors.green
                            : req.status == 'pending'
                                ? Colors.orange
                                : Colors.red,
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 12,
                              width: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(
                                  int.parse(
                                      req.color.replaceFirst('#', '0xff')),
                                ),
                              ),
                            ),
                            8.width,
                            Text(req.name, style: boldTextStyle(size: 16)),
                          ],
                        ),
                        6.height,
                        if (req.description != null)
                          Text(req.description!, style: secondaryTextStyle()),
                        8.height,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Status: ${req.status.capitalizeFirstLetter()}',
                              style: primaryTextStyle(
                                color: req.status == 'approved'
                                    ? Colors.green
                                    : req.status == 'pending'
                                        ? Colors.orange
                                        : Colors.red,
                              ),
                            ),
                            Text(
                              formatDates(req.createdAt),
                              style: secondaryTextStyle(size: 12),
                            ),
                          ],
                        ),
                        if (req.adminNotes != null) ...[
                          8.height,
                          Text('Admin Notes: ${req.adminNotes}',
                              style: secondaryTextStyle(color: Colors.blue)),
                        ]
                      ],
                    ),
                  );
                },
                emptyWidget: !isLoading
                    ? NoDataWidget(
                        title: 'No Requests Found',
                        subTitle: 'You haven’t made any category requests yet.',
                        imageWidget: EmptyStateWidget(),
                      )
                    : null,
              ),
            ],
          ),
          LoaderWidget().center().visible(isLoading),
        ],
      ),
    );
  }
}

class CategoryRequest {
  final int id;
  final String name;
  final String? description;
  final String color;
  final String status;
  final String? adminNotes;
  final DateTime createdAt;

  CategoryRequest({
    required this.id,
    required this.name,
    this.description,
    required this.color,
    required this.status,
    this.adminNotes,
    required this.createdAt,
  });

  factory CategoryRequest.fromJson(Map<String, dynamic> json) {
    return CategoryRequest(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      color: json['color'],
      status: json['status'],
      adminNotes: json['admin_notes'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

String formatDates(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
