import 'dart:ffi';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton/common/constants.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/movie_detail.dart';
import 'package:ditonton/presentation/bloc/movie/detail/movie_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/movie/detail/movie_detail_event.dart';
import 'package:ditonton/presentation/bloc/movie/recommendations/movie_recommendations_list_event.dart';
import 'package:ditonton/presentation/bloc/movie/recommendations/movie_recommendations_list_state.dart';
import 'package:ditonton/presentation/bloc/movie/recommendations/movies_recommendations_list_bloc.dart';
import 'package:ditonton/presentation/bloc/movie/watchlist_status/watchlist_movie_status_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';

import '../../common/state_enum.dart';
import '../bloc/movie/detail/movie_detail_state.dart';
import '../getx/movie/detail/movie_detail_controller.dart';
import '../getx/movie/recommendation/movies_recommendation_controller.dart';
import '../getx/movie/watchlist_status/watchlist_movie_status_controller.dart';

class MovieDetailPage extends StatefulWidget {
  static const ROUTE_NAME = '/detail';
  final int id;

  const MovieDetailPage({Key? key, required this.id}) : super(key: key);

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  final MovieDetailController _movieDetailController = Get.find();
  final MoviesRecommendationController _moviesRecommendationController = Get.find();
  final WatchlistStatusMovieController _watchlistStatusMovieController = Get.find();
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _movieDetailController.fetchMovieDetail(widget.id);
      _moviesRecommendationController.fetchMoviesRecommendation(widget.id);
      _watchlistStatusMovieController.loadWatchlistStatus(widget.id);
      context.read<WatchlistStatusMovieCubit>().loadWatchlistStatus(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
            () {
          final movieState = _movieDetailController.movieState;

          if (movieState == RequestState.Loading) {
            return Center(
              child: CircularProgressIndicator(),
            );
          } else if (movieState == RequestState.Error) {
            return Center(
              child: Text('Error: ${_movieDetailController.message}'),
            );
          } else if (movieState == RequestState.Loaded) {
            final movie = _movieDetailController.movie;
            return SafeArea(
              child: DetailContent(movie: movie),
            );
          } else {
            return Center(
              child: Text('Empty State'),
            );
          }
        },
      ),
/*      body: BlocBuilder<MovieDetailBloc, MovieDetailState>(
        builder: (context, state) {
          if (state is MovieDetailLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is MovieDetailLoadedState) {
            return SafeArea(
              child: DetailContent(movie: state.movie),
            );
          } else if (state is MovieDetailErrorState) {
            return Center(
                child: Text(
              key: const Key('error_message'),
              state.message,
            ));
          } else {
            return const Center(child: Text('Error BLoC'));
          }
        },
      ),*/
    );
  }
}

class DetailContent extends StatefulWidget {
  final MovieDetail movie;

  const DetailContent({Key? key, required this.movie}) : super(key: key);

  @override
  _DetailContentState createState() => _DetailContentState();
}

class _DetailContentState extends State<DetailContent> {
  late MoviesRecommendationController _moviesRecommendationController;
  late WatchlistStatusMovieController _watchlistStatusMovieController;

  @override
  void initState() {
    super.initState();
    _moviesRecommendationController =
        Get.find<MoviesRecommendationController>();
    _watchlistStatusMovieController =
        Get.find<WatchlistStatusMovieController>();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        CachedNetworkImage(
          imageUrl: 'https://image.tmdb.org/t/p/w500${widget.movie.posterPath}',
          width: screenWidth,
          placeholder: (context, url) => const Center(
            child: CircularProgressIndicator(),
          ),
          errorWidget: (context, url, error) => const Icon(Icons.error),
        ),
        Container(
          margin: const EdgeInsets.only(top: 48 + 8),
          child: DraggableScrollableSheet(
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: kRichBlack,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                padding: const EdgeInsets.only(
                  left: 16,
                  top: 16,
                  right: 16,
                ),
                child: Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.movie.title,
                              style: kHeading5,
                            ),
                            Obx(() {
                              final watchListStatusState = _watchlistStatusMovieController.state.value;
                              bool isAddedWatchlist = watchListStatusState.isAddedWatchlist;

                              return ElevatedButton(
                                onPressed: () async {
                                  if (!isAddedWatchlist) {
                                    await _watchlistStatusMovieController.addWatchlistMovie(widget.movie);
                                  } else {
                                    await _watchlistStatusMovieController.removeFromWatchlistMovie(widget.movie);
                                  }

                                  final message = _watchlistStatusMovieController.state.value.message;

                                  if (message == WatchlistStatusMovieController.watchlistAddSuccessMessage ||
                                      message == WatchlistStatusMovieController.watchlistRemoveSuccessMessage) {
                                    Get.snackbar(
                                        'Watchlist',
                                        message,
                                      snackPosition: SnackPosition.BOTTOM
                                    );
                                  } else {
                                    Get.dialog(
                                      AlertDialog(
                                        content: Text(message),
                                      ),
                                    );
                                  }
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    isAddedWatchlist
                                        ? const Icon(Icons.check)
                                        : const Icon(Icons.add),
                                    const Text('Watchlist'),
                                  ],
                                ),
                              );
                            }),
                            Text(
                              _showGenres(widget.movie.genres),
                            ),
                            Text(
                              _showDuration(widget.movie.runtime),
                            ),
                            Row(
                              children: [
                                RatingBarIndicator(
                                  rating: widget.movie.voteAverage / 2,
                                  itemCount: 5,
                                  itemBuilder: (context, index) => const Icon(
                                    Icons.star,
                                    color: kMikadoYellow,
                                  ),
                                  itemSize: 24,
                                ),
                                Text('${widget.movie.voteAverage}')
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Overview',
                              style: kHeading6,
                            ),
                            Text(
                              widget.movie.overview,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Recommendations',
                              style: kHeading6,
                            ),
                            const SizedBox(height: 8),
                            Obx(() {
                              final recommendationState = _moviesRecommendationController.recommendationState;

                              if (recommendationState == RequestState.Loading) {
                                return Center(
                                  child: CircularProgressIndicator(),
                                );
                              } else if (recommendationState == RequestState.Error) {
                                return Center(
                                  child: Text(
                                      'Error: ${_moviesRecommendationController.message}'),
                                );
                              } else if (recommendationState == RequestState.Loaded) {
                                final movieRecommendations = _moviesRecommendationController.movieRecommendations;
                                return SizedBox(
                                  height: 150,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemBuilder: (context, index) {
                                      final movie = movieRecommendations[index];
                                      return Padding(
                                        padding: const EdgeInsets.all(4.0),
                                        child: InkWell(
                                          onTap: () {
                                            Navigator.pushReplacementNamed(
                                              context,
                                              MovieDetailPage.ROUTE_NAME,
                                              arguments: movie.id,
                                            );
                                          },
                                          child: ClipRRect(
                                            borderRadius:
                                            const BorderRadius.all(
                                              Radius.circular(8),
                                            ),
                                            child: CachedNetworkImage(
                                              imageUrl:
                                              'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                                              placeholder: (context, url) =>
                                              const Center(
                                                child:
                                                CircularProgressIndicator(),
                                              ),
                                              errorWidget:
                                                  (context, url, error) =>
                                              const Icon(Icons.error),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    itemCount: movieRecommendations.length,
                                  ),
                                );
                              } else {
                                return Center(
                                  child: Text('Empty Recommendations'),
                                );
                              }
                            }),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        color: Colors.white,
                        height: 4,
                        width: 48,
                      ),
                    ),
                  ],
                ),
              );
            },
            // initialChildSize: 0.5,
            minChildSize: 0.25,
            // maxChildSize: 1.0,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: kRichBlack,
            foregroundColor: Colors.white,
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        )
      ],
    );
  }

  String _showGenres(List<Genre> genres) {
    String result = '';
    for (var genre in genres) {
      result += '${genre.name}, ';
    }

    if (result.isEmpty) {
      return result;
    }

    return result.substring(0, result.length - 2);
  }

  String _showDuration(int runtime) {
    final int hours = runtime ~/ 60;
    final int minutes = runtime % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
}
