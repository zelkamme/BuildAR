import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Сообщения", style: TextStyle(color: Colors.black)), backgroundColor: Colors.white, elevation: 0),
      body: ListView.builder(
        itemCount: MockData.chats.length,
        itemBuilder: (context, i) {
          final chat = MockData.chats[i];
          final lastMsg = chat.messages.last;

          return InkWell(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chat: chat)));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const CircleAvatar(radius: 25, backgroundColor: Colors.blue, child: Icon(Icons.store, color: Colors.white)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(chat.storeName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(lastMsg.time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          lastMsg.text, 
                          maxLines: 1, 
                          overflow: TextOverflow.ellipsis, 
                          style: const TextStyle(color: Colors.grey)
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}