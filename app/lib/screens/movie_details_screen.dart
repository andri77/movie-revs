
import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  String _summary = 'Loading summary...';

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    try {
      final response = await http.get(Uri.parse('http://localhost:8000/summary/${widget.movie.id}'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _summary = data['summary'];
        });
      } else {
        setState(() {
          _summary = 'Failed to load summary.';
        });
      }
    } catch (e) {
      setState(() {
        _summary = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.movie.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            widget.movie.posterPath != null
                ? Image.network(
                    'https://image.tmdb.org/t/p/w500/${widget.movie.posterPath!}',
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: double.infinity,
                    height: 500,
                    color: Colors.grey,
                    child: const Icon(Icons.movie, size: 100),
                  ),
            const SizedBox(height: 16.0),
            Text(
              widget.movie.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8.0),
            Text(
              widget.movie.overview ?? 'No overview available.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16.0),
            const Text(
              'AI Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8.0),
            Text(_summary),
          ],
        ),
      ),
    );
  }
}
