import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/chat_model.dart';

class ChatView
extends StatefulWidget{

final String conversationId;
final String otherUserId;

const ChatView({

super.key,

required this.conversationId,
required this.otherUserId

});

@override
State<ChatView>
createState()=>_ChatViewState();

}

class _ChatViewState
extends State<ChatView>{

final ChatModel model =
ChatModel();

TextEditingController
messageController =
TextEditingController();

@override
Widget build(BuildContext context){

return Scaffold(

appBar:AppBar(

title:StreamBuilder(

stream:model.userData(
widget.otherUserId
),

builder:(c,s){

if(!s.hasData){

return Text("Conversation");

}

var data =
s.data!.data()
as Map<String,dynamic>;

return Text(data['name']);

}

)

),

body:Column(

children:[

Expanded(

child:StreamBuilder(

stream:model.messages(
widget.conversationId
),

builder:(context,snapshot){

if(!snapshot.hasData){

return Center(
child:
CircularProgressIndicator()
);

}

return ListView(

padding:
EdgeInsets.all(10),

children:

snapshot.data!.docs.map((doc){

var data =
doc.data()
as Map<String,dynamic>;

bool isMe =
data['senderId']
==
model.myId;

return Align(

alignment:

isMe
?Alignment.centerRight
:Alignment.centerLeft,

child:Container(

margin:
EdgeInsets.symmetric(
vertical:5
),

padding:
EdgeInsets.all(12),

decoration:
BoxDecoration(

color:

isMe
?Colors.blue
:Colors.grey.shade300,

borderRadius:
BorderRadius.circular(12)

),

child:Column(

crossAxisAlignment:

isMe
?CrossAxisAlignment.end
:CrossAxisAlignment.start,

children:[

Text(

data['text'],

style:TextStyle(

color:

isMe
?Colors.white
:Colors.black

),

),

SizedBox(height:4),

Text(

(data['time']
as Timestamp)

.toDate()
.toString(),

style:TextStyle(

fontSize:10,

color:

isMe
?Colors.white70
:Colors.black54

)

)

]

)

)

);

}).toList()

);

}

)

),

Container(

padding:EdgeInsets.all(8),

child:Row(

children:[

Expanded(

child:TextField(

controller:
messageController,

decoration:
InputDecoration(

hintText:"Message",

border:
OutlineInputBorder(

borderRadius:
BorderRadius.circular(10)

)

)

)

),

IconButton(

icon:Icon(Icons.send),

onPressed:() async {

if(messageController
.text
.isEmpty){

return;

}

await model.sendMessage(

widget.conversationId,

messageController.text

);

messageController.clear();

}

)

]

)

)

]

)

);

}

}