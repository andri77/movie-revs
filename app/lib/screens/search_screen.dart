import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';
import '../services/database_helper.dart';
import 'movie_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  List<Movie> _movies = [];
  bool _isLoading = false;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  Set<int> _watchlistMovieIds = {};

  @override
  void initState() {
    super.initState();
    _loadWatchlist();
  }

  Future<void> _loadWatchlist() async {
    final watchlist = await _dbHelper.getWatchlistMovies();
    setState(() {
      _watchlistMovieIds = watchlist.map((m) => m.id).toSet();
    });
  }

  Future<void> _toggleWatchlist(Movie movie) async {
    if (_watchlistMovieIds.contains(movie.id)) {
      await _dbHelper.deleteMovie(movie.id);
    } else {
      await _dbHelper.insertMovie(movie);
    }
    _loadWatchlist();
  }

  Future<void> _searchMovies(String query) async {
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final movies = await MovieService().searchMovies(query);
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Handle error
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Search for a movie...',
            border: InputBorder.none,
          ),
          onSubmitted: _searchMovies,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _movies.length,
              itemBuilder: (context, index) {
                final movie = _movies[index];
                final isWatchlisted = _watchlistMovieIds.contains(movie.id);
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
                    icon: Icon(
                      isWatchlisted ? Icons.favorite : Icons.favorite_border,
                      color: isWatchlisted ? Colors.red : null,
                    ),
                    onPressed: () => _toggleWatchlist(movie),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MovieDetailScreen(movie: movie),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}