// ignore_for_file: must_be_immutable
import 'package:animate_do/animate_do.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:lottie/lottie.dart';

import '../../main.dart';
import '../../models/task.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';
import '../../utils/strings.dart';
import '../tasks/task_view.dart';
import 'widget/task_widget.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin {
  late AnimationController drawerController;
  late Animation<double> drawerAnimation;
  bool isDrawerOpen = false;

  @override
  void initState() {
    super.initState();
    drawerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    drawerAnimation =
        Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
          parent: drawerController,
          curve: Curves.easeInOut,
        ));
  }

  void toggleDrawer() {
    setState(() {
      isDrawerOpen = !isDrawerOpen;
      if (isDrawerOpen) {
        drawerController.forward();
      } else {
        drawerController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final base = BaseWidget.of(context);
    var textTheme = Theme.of(context).textTheme;

    return ValueListenableBuilder(
      valueListenable: base.dataStore.listenToTask(),
      builder: (ctx, Box<Task> box, Widget? child) {
        var tasks = box.values.toList();
        tasks.sort(((a, b) => a.createdAtDate.compareTo(b.createdAtDate)));

        return Scaffold(
          backgroundColor: Colors.white,
          floatingActionButton: const FAB(),
          body: Stack(
            children: [
              /// Drawer
              FadeInLeft(
                child: const MyDrawer(),
              ),

              /// Main content
              AnimatedBuilder(
                animation: drawerAnimation,
                builder: (context, child) {
                  double slide = 250 * drawerAnimation.value;
                  double scale = 1 - (drawerAnimation.value * 0.2);
                  return Transform(
                    transform: Matrix4.identity()
                      ..translate(slide)
                      ..scale(scale),
                    alignment: Alignment.centerLeft,
                    child: AbsorbPointer(
                      absorbing: isDrawerOpen,
                      child: GestureDetector(
                        onTap: isDrawerOpen ? toggleDrawer : null,
                        child: _buildMainBody(tasks, textTheme, base),
                      ),
                    ),
                  );
                },
              ),

              /// AppBar (Always on top)
              MyAppBar(
                controller: drawerController,
                isDrawerOpen: isDrawerOpen,
                onToggle: toggleDrawer,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMainBody(
      List<Task> tasks, TextTheme textTheme, BaseWidget base) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        isDrawerOpen ? BorderRadius.circular(20) : BorderRadius.zero,
      ),
      child: Column(
        children: [
          const SizedBox(height: 200),
          Container(
            margin: const EdgeInsets.only(left: 55),
            height: 100,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 25,
                  height: 25,
                  child: CircularProgressIndicator(
                    valueColor:
                    const AlwaysStoppedAnimation(MyColors.primaryColor),
                    backgroundColor: Colors.grey,
                    value: tasks.isNotEmpty
                        ? checkDoneTask(tasks) / tasks.length
                        : 0,
                  ),
                ),
                const SizedBox(width: 25),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(MyString.mainTitle, style: textTheme.displayLarge),
                    const SizedBox(height: 3),
                    Text("${checkDoneTask(tasks)} of ${tasks.length} task",
                        style: textTheme.titleMedium),
                  ],
                )
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Divider(thickness: 2, indent: 100),
          ),
          Expanded(
            child: tasks.isNotEmpty
                ? ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                var task = tasks[index];
                return Dismissible(
                  direction: DismissDirection.horizontal,
                  background: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.delete_outline, color: Colors.grey),
                      SizedBox(width: 8),
                      Text(MyString.deletedTask,
                          style: TextStyle(color: Colors.grey))
                    ],
                  ),
                  onDismissed: (direction) {
                    base.dataStore.dalateTask(task: task);
                  },
                  key: Key(task.id),
                  child: TaskWidget(task: task),
                );
              },
            )
                : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeIn(
                  child: SizedBox(
                    width: 200,
                    height: 200,
                    child: Lottie.asset(
                      lottieURL,
                      animate: tasks.isEmpty,
                    ),
                  ),
                ),
                FadeInUp(
                  from: 30,
                  child: const Text(MyString.doneAllTask),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int checkDoneTask(List<Task> task) =>
      task.where((t) => t.isCompleted).length;
}

/// Custom AppBar
class MyAppBar extends StatelessWidget {
  final AnimationController controller;
  final bool isDrawerOpen;
  final VoidCallback onToggle;

  const MyAppBar({
    super.key,
    required this.controller,
    required this.isDrawerOpen,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: EdgeInsets.only(
              left: 16, right: 16, top: topInset > 0 ? 10 : 0),
          height: topInset + 60,
          color: Colors.transparent,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                icon: AnimatedIcon(
                  icon: AnimatedIcons.menu_close,
                  progress: controller,
                  size: 32,
                ),
                onPressed: onToggle,
              ),
              const Icon(CupertinoIcons.trash, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom Drawer
class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    var textTheme = Theme.of(context).textTheme;

    List<IconData> icons = [
      CupertinoIcons.home,
      CupertinoIcons.person_fill,
      CupertinoIcons.settings,
      CupertinoIcons.info_circle_fill,
    ];
    List<String> texts = [
      "Home",
      "Profile",
      "Settings",
      "Details",
    ];

    return Container(
      width: 250,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: MyColors.primaryGradientColor,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.only(top: 100, left: 16, right: 16),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundImage: AssetImage('assets/images/1.png'),
          ),
          const SizedBox(height: 8),
          Text("Jahongir", style: textTheme.displayMedium),
          Text("junior flutter dev", style: textTheme.displaySmall),
          const SizedBox(height: 30),
          Column(
            children: List.generate(icons.length, (i) {
              return ListTile(
                leading: Icon(icons[i], color: Colors.white, size: 26),
                title: Text(
                  texts[i],
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                onTap: () {},
              );
            }),
          )
        ],
      ),
    );
  }
}

/// Floating Action Button
class FAB extends StatelessWidget {
  const FAB({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (context) => TaskView(
              taskControllerForSubtitle: null,
              taskControllerForTitle: null,
              task: null,
            ),
          ),
        );
      },
      child: Material(
        borderRadius: BorderRadius.circular(15),
        elevation: 10,
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: MyColors.primaryColor,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Center(
            child: Icon(Icons.add, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
