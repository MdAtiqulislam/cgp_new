import 'package:cgp/models/customer_model.dart';
import 'package:cgp/services/api_endpoints.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../services/local_services.dart';
import '../../../../services/remote_services.dart';
import '../models/chat_history_model.dart';

class ChatHistoryController extends GetxController {
  var isLoading = false.obs;
  var user = CustomerModel().obs;
  var chatHistoryModel=ChatHistoryModel().obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    await getUser();
    getChatHistory();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {}

  Future<void> getChatHistory() async {
    isLoading.value=true;
    var link =
        "${APIEndPoints.baseUrlMessaging}/api/v1/messaging/ajax/get-user-list?&sender_id=${user.value.userId}";
    try {
      var response= await RemoteServices.chatGetRequest(link: link);

      if(response!=null){
        if (kDebugMode) {
          chatHistoryModel.value=ChatHistoryModel.fromJson(response);
        }
      }
    } finally {
      isLoading.value=false;
    }
  }

  Future<void> getUser() async {
    user.value = await LocalServices.getUser() ?? CustomerModel();
  }

  String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (date == today) {
      // Return time if the date is today
      return DateFormat.jm().format(dateTime); // Format: 8:05 PM
    } else {
      // Return date if the date is not today
      return DateFormat.MMMd().format(dateTime); // Format: Jul 16
    }
  }

  Future<void>changeStatus({required String orderId,required String receiverId})async{
    var url="${APIEndPoints.baseUrlMessaging}/api/v1/messaging/ajax/update-message-status";
    var body={
      "order_id":orderId,
      "receiver_id":receiverId
    };
    var response=await RemoteServices.chatPostRequest(url: url,body: body);
    if(response!=null){
      getChatHistory();
    }
  }

}
