import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:getwidget/getwidget.dart';
import 'package:mathspuzzlenew/subPuzz.dart';
import 'package:mathspuzzlenew/login_page.dart';
import 'package:mathspuzzlenew/premium_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'subCont.dart';

class firstpage extends StatefulWidget {
  static List statuslist = [];
  static SharedPreferences? prefs;

  @override
  State<firstpage> createState() => _firstpageState();
}

class _firstpageState extends State<firstpage> {
  int? level;

  Future<void> getSharepreference() async {
    firstpage.prefs = await SharedPreferences.getInstance();
    level = firstpage.prefs!.getInt("level") ?? 1;
    // Load premium status
    final premiumProvider = Provider.of<PremiumProvider>(context, listen: false);
    await premiumProvider.loadPremiumStatus();

    for (int i = 1; i <= 75; i++) {
      String levelstatus = firstpage.prefs!.getString("status${i}") ?? "lock";
      // [lock,clear,skip]
      firstpage.statuslist.add(levelstatus);
    }
    print("=====${firstpage.statuslist}");
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getSharepreference();
  }

  @override
  Widget build(BuildContext context) {
    double totalwidth = MediaQuery.of(context).size.width;
    double totalheight = MediaQuery.of(context).size.height;
    double appbarheight = kToolbarHeight;
    double bottomheight = MediaQuery.of(context).padding.bottom;
    double statusbarheight = MediaQuery.of(context).padding.top;
    double bodyheight = totalheight - bottomheight;
    final isPro = Provider.of<PremiumProvider>(context).isPremium;
    return Consumer<PremiumProvider>(
      builder: (context, premiumProvider, child) {
        return PopScope(
          canPop: false,
          onPopInvoked: (didPop) {
            if (didPop) return;
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Do you really want to exit?"),
                actions: [
                  TextButton(
                    onPressed: () => SystemNavigator.pop(),
                    child: const Text("Yes"),
                  ),
                ],
              ),
            );
          },
          child: Scaffold(
            body: Center(
              child: Container(
                height: totalheight,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/background.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Math Puzzles",
                      style: TextStyle(
                        shadows: const <Shadow>[
                          Shadow(
                            offset: Offset(7.0, 7.0),
                            blurRadius: 8.0,
                            color: Color.fromARGB(60, 0, 0, 0),
                          ),
                          Shadow(
                            offset: Offset(1.0, 6.0),
                            blurRadius: 9.0,
                            color: Color.fromARGB(125, 0, 0, 200),
                          ),
                        ],
                        fontSize: 45,
                        fontFamily: 'fofont',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isPro)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'PRO USER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          alignment: Alignment.center,
                          height: totalheight * 0.6,
                          margin: EdgeInsets.all(totalheight * 0.02),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Card(
                                shadowColor: Colors.white,
                                elevation: 10,
                                color: Colors.lightBlueAccent,
                                child: GFButton(
                                  onPressed: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => subCont(level!),
                                      ),
                                    );
                                  },
                                  text: "CONTINUE",
                                  color: Colors.lightBlueAccent,
                                  textStyle: TextStyle(
                                    fontFamily: 'ffont',
                                    fontSize: totalheight * 0.04,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              SizedBox(height: totalheight * 0.02),
                              Card(
                                shadowColor: Colors.white,
                                elevation: 10,
                                color: Colors.lightBlueAccent,
                                child: GFButton(
                                  onPressed: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => subPuzz(),
                                      ),
                                    );
                                  },
                                  text: "PUZZLES",
                                  color: Colors.lightBlueAccent,
                                  textStyle: TextStyle(
                                    fontFamily: 'ffont',
                                    fontSize: totalheight * 0.04,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              SizedBox(height: totalheight * 0.02),
                              Card(
                                shadowColor: Colors.white,
                                elevation: 10,
                                color: Colors.lightBlueAccent,
                                child: GFButton(
                                  onPressed: () {
                                    if (premiumProvider.isPremium) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("You are already Pro!")),
                                      );
                                    } else {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => LoginPage()),
                                      );
                                    }
                                  },
                                  text: premiumProvider.isPremium ? "PRO" : "BUY PRO",
                                  color: Colors.lightBlueAccent,
                                  textStyle: TextStyle(
                                    fontFamily: 'ffont',
                                    fontSize: totalheight * 0.04,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage('assets/images/blackboard_main_menu.png'),
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const SizedBox(width: 20),
                        Column(
                          children: [
                            if (!premiumProvider.isPremium)
                              Text(
                                'AD',
                                style: TextStyle(
                                  fontFamily: 'tfont',
                                  fontSize: MediaQuery.of(context).size.height * 0.03 ,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigoAccent,
                                ),
                              ),
                            Container(
                              height: MediaQuery.of(context).size.height * 0.09,
                              width: 100,
                              decoration: const BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage('assets/images/ltlicon.png'),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: totalwidth * 0.3),
                        GFIconButton(
                          onPressed: () {
                            Share.share(
                              'https://play.google.com/store/apps/details?id=math.puzzle.games.crossmath.number.puzzles.free&hl=en',
                              subject: 'Test your logical reasoning.Download and Enjoy!!!',
                            );
                          },
                          color: Colors.black38,
                          buttonBoxShadow: true,
                          icon: const Icon(
                            Icons.share,
                            color: Colors.lightBlueAccent,
                          ),
                        ),
                        SizedBox(width: totalwidth * 0.03),
                        GFIconButton(
                          onPressed: () {},
                          color: Colors.black38,
                          buttonBoxShadow: true,
                          icon: const Icon(
                            Icons.email_outlined,
                            color: Colors.lightBlueAccent,
                          ),
                        ),
                        SizedBox(width: totalwidth * 0.06),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
