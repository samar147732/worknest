import 'package:flutter/material.dart';
import '../model/chat_model.dart';
import '../view/chat_view.dart';

class ChatController {

final ChatModel model;

ChatController(this.model);

Future<void> openChat(

BuildContext context,
String otherUserId

) async {

String conversationId =
await model.getConversation(
otherUserId
);

Navigator.push(

context,

MaterialPageRoute(

builder:(_)=>ChatView(

conversationId:
conversationId,

otherUserId:
otherUserId

)

)

);

}

}