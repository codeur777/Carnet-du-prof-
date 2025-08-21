import 'package:flutter/material.dart';

class TextComponents extends StatelessWidget {

  Color color;
  double txtSize;
  FontWeight fw;
  TextAlign textAlign;
  String txt;
  String Family ;

  TextComponents({
    required this.txt,
    this.color = Colors.black,
    this.txtSize = 16.0,
    this.fw = FontWeight.normal,
    this.textAlign = TextAlign.left,
    this.Family = "Regular"
  });

  @override
  Widget build(BuildContext context) {
    return Text(txt, style: TextStyle(
      fontFamily: Family,
      color: color,
      fontSize:  txtSize,
      fontWeight: fw,
    ), textAlign:  textAlign,
    );
  }
}