import 'package:currency/Model/Currency.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http; //پکیج دریافت Apiاز سرور
import 'package:intl/intl.dart';
import 'dart:convert'
    as convert; // برای خواندن و مطالعه مقدار گرفته شده از سرور و نمایش body ای پی ای از سرور
import 'package:persian_number_utility/persian_number_utility.dart';
void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [
        Locale('fa'), // Farsi
      ],
      debugShowCheckedModeBanner: false,
      home: Home(),
    );
  }
}

class Home extends StatefulWidget {
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Currency> currency = [];

  Future _getApi() async {
    var url =
        "https://sasansafari.com/flutter/api.php?access_key=flutter123456";

    //دریافت url و سپس مقدار داخل url را در متغیر apivalue بریز
    var apiValue = await http.get(Uri.parse(url));
    //اگر json که بک اند به ما داده خالی بود عملیاتی را انجام بده

    if (currency.isEmpty) {
      // اگر وضعیت 200 (موفق) بود در بدنه شرط عملیاتی را انجام بده
      if (apiValue.statusCode == 200) {
        _showAlert(context, "بروزرسانی ئموفق");
        // یک لیست می سازیم و به وسیله کانورت که در بالا ایمپورت کردیم بدنه Json خود را در لیست می ریزم (بدنه ان همان مقادیر ارز هست)
        List apiList = convert.jsonDecode(apiValue.body);
        if (apiList.isNotEmpty) {
          // یک لیست خالی جدید درست می کنیم و بعد از پر شدن مقدار ان را در ست استیت برابر با مقدار لیست اصلی کارنسی قرار می دهیم
          List<Currency> newList = [];
          // شمارنده‌ی حلقه که شماره‌ی هر ارز در لیست را مشخص می‌کند

          for (int item = 0; item < apiList.length; item++) {
            // وقتی ویجت ما statfull باشد باید از مقدار setState برای اجرا استفاده کنیم

            //این مقادیر را از کلاس Currency در نمونه ای که در بالا به صورت لیست ساختیم اد می کنیم
            newList.add(
              Currency(
                id: apiList[item]["id"],
                title: apiList[item]["title"],
                price: apiList[item]["price"],
                changes: apiList[item]["changes"],
                status: apiList[item]["status"],
              ),
            );
          }

          setState(() {
            currency = newList;
          });
        }
      }
    }
    // و این مقدار همون داده‌ایه که توی snapshot.data در FutureBuilder ظاهر می‌شه.
    return apiValue;
  }

  @override
  void initState() {
    super.initState();
    _getApi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 243, 243, 243),
      appBar: AppBar(
        backgroundColor: Colors.white,
        actions: [
          SizedBox(width: 8),
          Image.asset("assets/images/icon.png"),
          SizedBox(width: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text("قیمت به‌روز ارز"),
          ),

          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset("assets/images/menu.png"),
            ),
          ),
          SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  SizedBox(width: 8),
                  Image.asset("assets/images/question.png"),
                  SizedBox(width: 8),
                  Text("نرخ ارز آزاد چیست؟ "),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                " نرخ ارزها در معاملات نقدی و رایج روزانه است معاملات نقدی معاملاتی هستند که خریدار و فروشنده به محض انجام معامله، ارز و ریال را با هم تبادل می نمایند.",
              ),
            ),
            SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(1000)),
                color: Color.fromARGB(255, 130, 130, 130),
              ),
              width: 350,
              height: 35,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text("نام آزاد ارز", style: TextStyle(color: Colors.white)),
                  Text("قیمت ", style: TextStyle(color: Colors.white)),
                  Text("تغییر", style: TextStyle(color: Colors.white)),
                ],
              ),
            ),

            SizedBox(height: 5),

            Container(
              width: double.infinity,
              height: 350,
              child: buildFutureBuilder(context),
            ),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                width: 365,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(1000)),
                  color: Color.fromARGB(150, 230, 230, 230),
                ),

                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      onPressed: () {
                        currency.clear();
                        buildFutureBuilder(context);
                        _showAlert(context, "با موفیت آپدیت شد");
                      },
                      label: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          "بروزرسانی",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      icon: Icon(CupertinoIcons.refresh, color: Colors.white),
                    ),

                    Text("   آخرین بروزرسانی : ${_getTime()} "),
                    SizedBox(width: 1),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
 //از Future Builder اکسترکت متد گرفته شده
  FutureBuilder<dynamic> buildFutureBuilder(context) {
    // «ببین این تابع _getApi() قراره یه Future بده. تا وقتی داده برنگشته یه لودینگ نشون بده. وقتی برگشت، یه لیست از ارزها بساز.»
    return FutureBuilder(
      builder: (context, snapshot) {
        return snapshot.hasData
            ? ListView.separated(
                physics: BouncingScrollPhysics(),
                itemCount: currency.length,
                itemBuilder: (context, position) {
                  return Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: PriceBoxChildList(position, currency),
                  );
                },
                separatorBuilder: (context, index) {
                  if (index % 5 == 0) {
                    return AdsBoxChildList();
                  } else {
                    return SizedBox.shrink();
                  }
                },
              )
            : Center(child: CircularProgressIndicator());
      },
      future: _getApi(),
    );
  }

  String _getTime() {
    DateTime time = DateTime.now();
    return DateFormat('kk:mm:ss').format(time).toPersianDigit();
  }
}

class PriceBoxChildList extends StatelessWidget {
  List<Currency> currency = [];

  var position;

  PriceBoxChildList(this.position, this.currency);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(1000)),
        color: Color.fromARGB(255, 255, 255, 255),
      ),
      width: 350,
      height: 50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            currency[position].title!,
            style: TextStyle(color: Colors.black),
          ),
          Text(
            currency[position].price!.toPersianDigit().seRagham(),
            style: TextStyle(color: Colors.black),
          ),
          Text(
            currency[position].changes!.toPersianDigit(),
            style: currency[position].status == "p"
                ? TextStyle(color: Colors.green)
                : TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }
}

class AdsBoxChildList extends StatelessWidget {
  const AdsBoxChildList({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(1000)),
        color: Colors.green,
      ),
      width: 350,
      height: 50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [Text("Ads", style: TextStyle(color: Colors.white))],
      ),
    );
  }
}

void _showAlert(BuildContext context, String msg) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
}

