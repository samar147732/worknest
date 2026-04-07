import 'package:flutter/material.dart';
import '../model/chat_model.dart';
import '../controller/chat_controller.dart';

class ConversationListView
extends StatelessWidget{

ConversationListView({super.key});

final ChatModel model =
ChatModel();

@override
Widget build(BuildContext context){

ChatController controller =
ChatController(model);

return Scaffold(

appBar:
AppBar(
title:Text("Messages")
),

body:StreamBuilder(

stream:model.myConversations(),

builder:(context,snapshot){

if(!snapshot.hasData){

return Center(
child:
CircularProgressIndicator()
);

}

return ListView(

children:

snapshot.data!.docs.map((doc){

List participants =
doc['participants'];

String other =
participants.firstWhere(

(e)=>e!=model.myId

);

return StreamBuilder(

stream:model.userData(
other
),

builder:(c,userSnap){

if(!userSnap.hasData){

return SizedBox();

}

var user =
userSnap.data!.data()
as Map<String,dynamic>;

return ListTile(

leading:

CircleAvatar(
child:
Text(user['name'][0])
),

title:
Text(user['name']),

subtitle:
Text(doc['lastMessage']),

onTap:(){

controller.openChat(

context,
other

);

}

);

}

);

}).toList()

);

}

)

);

}

}