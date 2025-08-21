import 'package:carnet_du_prof/app/modules/login/View/login.dart';
import 'package:flutter/material.dart';

import '../../../../utils/colors.dart';
import '../../../components/button_components.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';

class ChangeState extends StatefulWidget {
  const ChangeState({super.key});

  @override
  State<ChangeState> createState() => _ChangeStateState();
}

class _ChangeStateState extends State<ChangeState> {
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      appBar: AppBar(
        backgroundColor: goldColor,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Container(
          color: goldColor,
          padding: EdgeInsets.all(20.0),
          height: MediaQuery.of(context).size.height/1.5,
          width: MediaQuery.of(context).size.width,
          child: Column(
            children: [
              Icon(Icons.check_circle, size: 200, color: Colors.green, ),
              TextComponents(txt: "Félicitations", txtSize: 30, fw: FontWeight.bold,  textAlign: TextAlign.center,),
              h(15),
              TextComponents(txt: "Mot de passe changer avec succès", txtSize: 15,  textAlign: TextAlign.center,),
              h(25),
              InkWell(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => Login()));
                  },
                  child: ButtonComponent(txtButton: "Continuer", loginColor: mainColor,)
              ),
            ],
          ),
        ),
      ),
    );;
  }
}
