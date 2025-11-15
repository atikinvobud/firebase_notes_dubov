import 'package:cloud_firestore/cloud_firestore.dart';

class Note 
{
  String title;
  String content;
  Timestamp createdAt;
  Timestamp updatedAt;

  Note({required this.title, required this.content, required this.createdAt, required this.updatedAt});
}