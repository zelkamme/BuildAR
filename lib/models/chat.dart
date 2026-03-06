class Message {
  final String text;
  final bool isMine;
  final String time;

  Message({required this.text, required this.isMine, required this.time});
}

class Chat {
  final String id;
  final String storeName;
  final List<Message> messages;

  Chat({required this.id, required this.storeName, required this.messages});
}