import 'package:flutter/material.dart';
import 'package:interest_app/route/routes.dart';
import 'package:interest_app/screens/allocated%20money/allocatemoney.dart';
import 'package:interest_app/screens/authentication/ui/loginpage.dart';
import 'package:interest_app/screens/dashboard/ui/dashboard.dart';
import 'package:interest_app/screens/master/Pending%20List/Monhth%20List.dart';
import 'package:interest_app/screens/master/Report/monthlyreportover.dart';
import 'package:interest_app/screens/master/add%20amounttype.dart';
import 'package:interest_app/screens/spalsh/ui/splashscreen.dart';
import 'package:interest_app/screens/user/ui/add%20user.dart';
import 'package:interest_app/screens/user/ui/list%20user.dart';
import 'package:interest_app/screens/user/ui/view%20user.dart';

import '../screens/master/Report/monthly report.dart';
import '../screens/master/masters.dart';

class InterestRouteManager {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case InterestRoutes.splash:
        return InstantPageRoute(page: SplashScreen());
      case InterestRoutes.login:
        return InstantPageRoute(page: LoginPage());
      case InterestRoutes.dashboard:
        return InstantPageRoute(page: Dashboard());
      case InterestRoutes.adduser:
        return InstantPageRoute(page: AddUser());
      case InterestRoutes.listuser:
        return InstantPageRoute(page: ListUsers());
      // case InterestRoutes.master:
      //   return InstantPageRoute(page: Reports());
      case InterestRoutes.report:
        return InstantPageRoute(page: MonthlyReport());
      case InterestRoutes.monthlyreport:
        return InstantPageRoute(page: OverAllMonthlyReport(selectedMonth: '', selectedYear: '',));
      case InterestRoutes.amounttype:
        return InstantPageRoute(page:AmountType());
      case InterestRoutes.viewuser:
        return InstantPageRoute(
            page: ViewUser(
          username: '',
          mobile: '',
          address: '',
          userid: '',
          amountType: '',
        ));
      case InterestRoutes.allocatemoney:
        return InstantPageRoute(page: AllocateMoney());
      case InterestRoutes.deleteUser:
        // return InstantPageRoute(page: Reports());
      case InterestRoutes.monthlist:
        return InstantPageRoute(page: MonthList());
      default:
        return MaterialPageRoute(
            builder: (context) => Scaffold(
                  appBar: AppBar(),
                ));
    }
  }
}

class InstantPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  InstantPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return child;
          },
        );
}
