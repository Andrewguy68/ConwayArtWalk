import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/map_page.dart';
import 'package:flutter_application_1/Widgets/button_setup.dart';
import 'package:flutter_application_1/pages/about_page.dart';
import 'package:flutter_application_1/pages/Main_menu.dart';
import 'package:flutter_application_1/models/color_scheme.dart';
import 'package:flutter_application_1/Widgets/app_title.dart';

class EventPage extends StatefulWidget {
  const EventPage({super.key});

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  void _showMenu() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NavStart().buildNavButton(dialogContext, 'Map!', MapSetup(), Icons.map_outlined, closePopupFirst: true, colorScheme: Scheme.primary),
              NavStart().buildNavButton(dialogContext, 'Event List!', EventPage(), Icons.abc, closePopupFirst: true, colorScheme: Scheme.secondary),
              NavStart().buildNavButton(dialogContext, 'About Page!', AboutPage(), Icons.abc, closePopupFirst: true, colorScheme: Scheme.tertiary),
              NavStart().buildNavButton(dialogContext, 'Back to Menu!', MainMenu(), Icons.abc, closePopupFirst: true, colorScheme: Scheme.tertiary),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _section(String name, Color color, {Color textColor = Colors.white}) {
    return Container(
      margin: const EdgeInsets.only(top: 24, bottom: 4),
      padding: const EdgeInsets.fromLTRB(24, 10, 28, 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: Text(
        name.toUpperCase(),
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.normal,
          color: textColor,
        ), 
        ),
    );
  }

  Widget _venue(String name) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 2),
      child: Text(
        name,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize:22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _event(String title, {String? time}) {
    final parts = title.split('*');
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 4, 24, 4),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(color: Colors.white),
          children: [
            const TextSpan(text: '• '),
            if (time != null)
              TextSpan(
                text: '$time  ',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            for (var i = 0; i < parts.length; i++)
              TextSpan(
                text: parts[i],
                style: i.isOdd ? const TextStyle(fontStyle: FontStyle.italic) : null,
              )

          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppTitle(),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to menu',
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const MainMenu()),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: _showMenu,
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1d1abc),
              Color(0xFF63a6f2),
            ],
          ),
        ),
        child: DefaultTextStyle(
          style: Theme.of(context).textTheme.headlineMedium ?? const TextStyle(),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Image.asset('assets/ArtWalkLogo-Dark.png', height: 160)),

                  _section('Simon Park', const Color(0xFF627d4e)),
                  _venue('Kris Allen Stage'),
                  _event('The Stompin\' Crows', time: '5:00 - 6:15'),
                  _event('La\'Chaz Holloway', time: '6:30 - 8:00'),


                  _section('Conductor', const Color(0xFF63a6f2), textColor: Colors.black),
                  _venue('Arnold Innovations Center'),
                  _event('Exhibiting Artists\' Booths'),
                  _event('Cardboard Gingerbread Houses'),

                  _section('Market Events', const Color(0xFFee5033)),
                  _venue('Oak Street and Chestnut Stree'),
                  _event('Exhibiting Artists\' Booths'),
                  _event('Leah Cat Face Painting and *Free* Face Gems'),
                  _venue('Electric Alley'),
                  _event('Fiddlin\' Mike', time: '5:00 - 6:00'),
                  _event('Vinyl Vibe', time: '6:00 - 8:00'),
                  _venue('Creative Cove'),
                  _event('Dalton Linn Photo Booth'),
                  _event('Crystal Bridges Mobile Art Lab'),

                  _section('The Studio Downtown', const Color(0xFFffb809), textColor: Colors.black),
                  _venue('Inside the Studio'),
                  _event('Exhibiting Artists\' Booths'),
                  _event('Conway Symphony Orchestra Holiday Strings Performance'),
                  _event('Henna by Ren'),
                  _venue('Nabholz Room'),
                  _event('Gratitude Tree'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
