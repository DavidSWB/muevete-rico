import 'package:flutter/material.dart';
import 'package:muevete_rico_mark_1/components/my_category_card.dart';
import 'package:muevete_rico_mark_1/components/my_medium_date_box.dart';
import 'package:muevete_rico_mark_1/components/my_today_activity_card.dart';

class HomePage extends StatefulWidget { 

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex =0;
  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          SizedBox(height: 50), 

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consistencia',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            
              ],
            ),
          ),

          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      'Ver más',
                      style: TextStyle(
                        color: Color(0xff12BEF6),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'done'),
                  MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'not-done'),
                  MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'done'),
                  MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'today'),
                  MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'not-done'),
                  MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'not-done'),
                  MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'not-done'),
                ],
              ),
            ],
          ),
          SizedBox(height: 35,),

          MyTodayActivityCard(workoutName: 'Full body 1'),
          SizedBox(height: 25,),

          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Categorias',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MyCategoryCard(type: 'workout'),
              MyCategoryCard(type: 'active-pause'),
            ],
          )
        ],
    );
  }
}