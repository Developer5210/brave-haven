import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes/route_names.dart';
import '../../app/themes/colors.dart';
import '../../core/constants/assets.dart';

class ExitBn extends StatelessWidget {
  
  const ExitBn({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
        elevation: 1,
       shape: RoundedRectangleBorder(
      borderRadius: BorderRadiusGeometry.circular(55)
       ),
       backgroundColor: MyAppColors.lightRed,
       onPressed: (){
     
           context.goNamed(MyRouteNames.notes);
       },child: Image.asset(MyAssets.logOut),);
  }
}