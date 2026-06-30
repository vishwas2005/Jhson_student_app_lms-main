import 'package:academy_app/providers/my_bundles.dart';
import 'package:academy_app/providers/my_courses.dart';
import 'package:academy_app/widgets/my_bundle_grid.dart';
import 'package:academy_app/widgets/my_course_grid.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key});

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  late Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadContent();
  }

  Future<void> _loadContent() {
    return Future.wait([
      Provider.of<MyCourses>(context, listen: false).fetchMyCourses(),
      Provider.of<MyBundles>(context, listen: false).fetchMybundles(),
    ]);
  }

  Future<void> _refresh() async {
    await _loadContent();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              color: kPrimaryColor.withOpacity(0.7),
            ),
          );
        }

        if (snapshot.hasError) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.sizeOf(context).height * 0.25),
                const Center(child: Text('Unable to load your courses')),
              ],
            ),
          );
        }

        return Consumer2<MyCourses, MyBundles>(
          builder: (context, courses, bundles, child) {
            if (courses.items.isEmpty && bundles.bundleItems.isEmpty) {
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.sizeOf(context).height * 0.25),
                    const Center(child: Text('No enrolled courses yet')),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (courses.items.isNotEmpty) ...[
                      const _SectionTitle('My Courses'),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 1,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.55,
                        ),
                        itemCount: courses.items.length,
                        itemBuilder: (context, index) =>
                            MyCourseGrid(myCourse: courses.items[index]),
                      ),
                    ],
                    if (bundles.bundleItems.isNotEmpty) ...[
                      const _SectionTitle('My Bundles'),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 1,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.55,
                        ),
                        itemCount: bundles.bundleItems.length,
                        itemBuilder: (context, index) =>
                            MyBundleGrid(myBundle: bundles.bundleItems[index]),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
      ),
    );
  }
}
