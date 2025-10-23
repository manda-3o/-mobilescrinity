// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:scrinite/presentation/widgets/messages/chat_bubble.dart';
import 'package:scrinite/presentation/widgets/messages/chat_input.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conversation')),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: ChatBubble(
                      message: 'Bonjour !',
                      isMe: false,
                    ),
                  ),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: ChatBubble(
                      message: 'Salut !',
                      isMe: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const ChatInput(),
        ],
      ),
    );
  }
}
