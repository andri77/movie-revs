import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/database_helper.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  List<Movie> _movies = [];
  bool _isLoading = true;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadWatchlist();
  }

  Future<void> _loadWatchlist() async {
    final watchlist = await _dbHelper.getWatchlistMovies();
    setState(() {
      _movies = watchlist;
      _isLoading = false;
    });
  }

  Future<void> _removeFromWatchlist(int movieId) async {
    await _dbHelper.deleteMovie(movieId);
    _loadWatchlist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _movies.isEmpty
              ? const Center(child: Text('Your watchlist is empty.'))
              : ListView.builder(
                  itemCount: _movies.length,
                  itemBuilder: (context, index) {
                    final movie = _movies[index];
                    return ListTile(
                      leading: movie.posterPath != null
                          ? Image.network(
                              'https://image.tmdb.org/t/p/w500/${movie.posterPath!}',
                              width: 50,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 50,
                              height: 75,
                              color: Colors.grey,
                              child: const Icon(Icons.movie),
                            ),
                      title: Text(movie.title),
                      subtitle: Text(
                        movie.overview ?? 'No overview available.',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _removeFromWatchlist(movie.id),
                      ),
                    );
                  },
                ),
    );
  }
}