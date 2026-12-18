import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/firebase/services/firestore_services.dart';
import 'package:emart_app/view/chat_screen/chat_screen.dart';
import 'package:get/get.dart';

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: whiteColor,
      appBar: AppBar(
        title:
            "My Messages".text.color(darkFontGrey).fontFamily(semibold).make(),
      ),
      body: StreamBuilder(
        stream: FireStoreServices.getAllMessage(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(redColor),
              ),
            );
          } else if (snapshot.data!.docs.isEmpty) {
            return "No Messages yet!"
                .text
                .color(darkFontGrey)
                .fontFamily(semibold)
                .makeCentered();
          } else {
            final data = List<QueryDocumentSnapshot>.from(snapshot.data!.docs);
            data.sort((a, b) {
              final aTs = (a.data() as Map)['created_on'];
              final bTs = (b.data() as Map)['created_on'];
              if (aTs is Timestamp && bTs is Timestamp) {
                return bTs.compareTo(aTs);
              }
              return 0;
            });

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (BuildContext context, int index) {
                  final doc = data[index];
                  final map = doc.data() as Map<String, dynamic>;
                  final usersMap = map['users'] as Map? ?? {};
                  final otherId = usersMap.keys
                      .firstWhere((k) => k != uid, orElse: () => '');
                  final friendName =
                      (map['freind_name'] ?? 'Seller').toString();

                  return Card(
                    child: ListTile(
                      onTap: () {
                        Get.to(
                          () => const ChatScreen(),
                          arguments: [friendName, otherId, doc.id],
                        );
                      },
                      leading: const CircleAvatar(
                        backgroundColor: redColor,
                        child: Icon(
                          Icons.person,
                          color: whiteColor,
                        ),
                      ),
                      title: friendName.text
                          .fontFamily(semibold)
                          .color(darkFontGrey)
                          .make(),
                      subtitle: "${map['last_msg'] ?? ''}".text.make(),
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }
}
