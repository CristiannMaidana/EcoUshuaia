import 'package:flutter/material.dart';

class ContentSearchBarSaveAddress extends StatefulWidget {


  const ContentSearchBarSaveAddress({
    super.key, 

  });

  @override
  State<ContentSearchBarSaveAddress> createState() => ContentSearchBarSaveAddressState();
}

class ContentSearchBarSaveAddressState extends State<ContentSearchBarSaveAddress> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.symmetric(vertical: 10, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -- SECTION OF FAVORITES CONTAINERS--
          // Text and button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Direcciones guardadas', 
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10,),
          // Content of recent favorites containers
          Container(
            padding: EdgeInsets.all(10), 
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[400]!, width: 1),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Icon(Icons.add, size: 30, color: Colors.grey[600]),
          ),
          Text('Agregar', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
        ],
      ),
    );
  }
}