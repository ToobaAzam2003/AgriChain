import 'package:flutter/material.dart';

class DashboardActionCard extends StatelessWidget {

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const DashboardActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return Card(

      child: InkWell(

        borderRadius: BorderRadius.circular(18),

        onTap: onTap,

        child: Padding(

          padding: const EdgeInsets.all(18),

          child: Row(

            children: [

              CircleAvatar(
                radius:26,
                child: Icon(icon),
              ),

              const SizedBox(width:18),

              Expanded(

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize:18,
                      ),
                    ),

                    const SizedBox(height:5),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_ios),

            ],
          ),
        ),
      ),
    );
  }
}