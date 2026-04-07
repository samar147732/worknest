import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatModel {

  final FirebaseFirestore db =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;

  String get myId =>
      auth.currentUser!.uid;


/// CREER OU RECUPERER CONVERSATION

Future<String> getConversation(
String otherUserId
) async {

var query = await db
.collection("conversations")
.where(
"participants",
arrayContains: myId
)
.get();

for(var doc in query.docs){

List list =
doc['participants'];

if(list.contains(otherUserId)){

return doc.id;

}

}

/// CREATION

var doc =
await db.collection("conversations").add({

"participants":[
myId,
otherUserId
],

"lastMessage":"",
"lastTime":
Timestamp.now()

});

return doc.id;

}



/// STREAM MESSAGES

Stream<QuerySnapshot> messages(
String conversationId
){

return db
.collection("conversations")
.doc(conversationId)
.collection("messages")
.orderBy("time")
.snapshots();

}



/// SEND MESSAGE

Future<void> sendMessage(

String conversationId,
String text

) async {

await db
.collection("conversations")
.doc(conversationId)
.collection("messages")
.add({

"senderId":myId,

"text":text,

"time":
Timestamp.now()

});

await db
.collection("conversations")
.doc(conversationId)
.update({

"lastMessage":text,

"lastTime":
Timestamp.now()

});

}



/// MES CONVERSATIONS

Stream<QuerySnapshot>
myConversations(){

return db
.collection("conversations")

.where(
"participants",
arrayContains: myId
)

.orderBy(
"lastTime",
descending:true
)

.snapshots();

}



/// USER INFO

Stream<DocumentSnapshot>
userData(String uid){

return db
.collection("users")
.doc(uid)
.snapshots();

}

}