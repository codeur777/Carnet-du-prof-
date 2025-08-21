import 'package:flutter/material.dart';
import '../../home/View/home.dart';

time(BuildContext context) {
  return Future.delayed(Duration(seconds:7), () {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Home(),));
    //print("Coucou");
  });
}