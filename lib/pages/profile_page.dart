import 'package:flutter/material.dart';
import 'package:muevete_rico_mark_1/components/my_button.dart';
import 'package:muevete_rico_mark_1/pages/question_page.dart';



class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    void goToPage(BuildContext context, Widget page) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => page));
    }
    
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MyButton(
            text: 'Test',
            onTap: () => goToPage(context, QuestionPage()),
          ),
        ],

      )

    );
  }
}