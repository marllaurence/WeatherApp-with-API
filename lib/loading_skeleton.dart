import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart'; // Make sure you ran: flutter pub add shimmer

class LoadingSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: EdgeInsets.all(20),
        itemCount: 6, // Show 6 fake loading items
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Fake City Name (Gray Box)
                      Container(
                        width: 100,
                        height: 20,
                        color: Colors.white,
                      ),
                      SizedBox(height: 10),
                      // Fake Condition (Smaller Gray Box)
                      Container(
                        width: 60,
                        height: 14,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  // Fake Temp (Big Gray Box)
                  Container(
                    width: 60,
                    height: 40,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}