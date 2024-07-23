// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import 'constants/color_constants.dart';
// import 'constants/text_style_constants.dart';
// import 'routers/app_routes.dart';
//
// void main() => runApp(const ProviderScope(child: MyApp()));
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return ScreenUtilInit(
//       minTextAdapt: true,
//       splitScreenMode: true,
//       builder: (context, child) {
//         return MaterialApp(
//           debugShowCheckedModeBanner: false,
//           theme: ThemeData(
//             primaryColor: epicBlue,
//             useMaterial3: true,
//             scaffoldBackgroundColor: whiteText,
//             appBarTheme: AppBarTheme(
//               centerTitle: true,
//               titleTextStyle: Work4MeTextStyle.caption1Regular.copyWith(
//                 color: blackText,
//                 fontSize: 18.sp,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             navigationBarTheme: NavigationBarThemeData(
//               indicatorColor: Colors.blue,
//               labelTextStyle:
//                   MaterialStateProperty.resolveWith<TextStyle?>((states) {
//                 if (states.contains(MaterialState.selected)) {
//                   return Work4MeTextStyle.caption1Regular
//                       .copyWith(color: epicBlue);
//                 }
//                 return const TextStyle();
//               }),
//             ),
//             textTheme: TextTheme(
//               bodyMedium: TextStyle(
//                 color: body2Regular,
//                 fontSize: 16.sp,
//               ),
//             ),
//           ),
//           routes: appRoutes,
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:qoreidsdk/qoreidsdk.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  void initState() {
    super.initState();
    _qoreidsdkResult();
  }

  void _qoreidsdkResult() async {
    Qoreidsdk.onResult((result) async {
      print(
          result); //{code: E_USER_CANCELED, data: ResultData(customerReference=cus-ref, flowId="543", verification=null, productCode=face_verification), message: User canceled}

      //handle in success case e.g use verification ID
      // if (data["data"] != null) {
      //   print(data["data"]["verification"]["id"]);
      // }
    });
  }

  void _launchQoreid() async {
    // Launch Qoreid app
    QoreidData data = QoreidData(
        clientId: "", //required
        flowId: 0,
        customerReference: "cus-ref", //required
        productCode: "", //required required for collection
        addressData: {},
        applicantData: {},
        ocrAcceptedDocuments: "",
        identityData: {});
    await Qoreidsdk.launchQoreid(data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'QoreId-sdk Example',
            ),
            Container(
              padding: const EdgeInsets.all(20.0),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _launchQoreid,
                child: const Text('Launch QoreId'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
