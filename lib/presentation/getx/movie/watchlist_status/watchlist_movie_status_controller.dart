import 'package:equatable/equatable.dart';
import 'package:get/get.dart';

import '../../../../domain/entities/movie_detail.dart';
import '../../../../domain/usecases/get_watchlist_status.dart';
import '../../../../domain/usecases/remove_watchlist.dart';
import '../../../../domain/usecases/save_watchlist.dart';

class WatchlistStatusMovieController extends GetxController {
  final GetWatchListStatus getWatchListStatus;
  final SaveWatchlist saveWatchlist;
  final RemoveWatchlist removeWatchlist;

  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final Rx<WatchlistStatusMovieStateX> _state = WatchlistStatusMovieStateX(
    isAddedWatchlist: false,
    message: '',
  ).obs;

  WatchlistStatusMovieController({
    required this.getWatchListStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  });

  Rx<WatchlistStatusMovieStateX> get state => _state;

  void loadWatchlistStatus(int id) async {
    final result = await getWatchListStatus.execute(id);
    _state.value = WatchlistStatusMovieStateX(
      isAddedWatchlist: result,
      message: '',
    );
  }

  Future<void> addWatchlistMovie(MovieDetail movie) async {
    final result = await saveWatchlist.execute(movie);
    final resultBool = await getWatchListStatus.execute(movie.id);

    result.fold(
          (failure) async {
        _state.value = WatchlistStatusMovieStateX(
          message: failure.message,
          isAddedWatchlist: resultBool,
        );
      },
          (successMessage) async {
        _state.value = WatchlistStatusMovieStateX(
          message: successMessage,
          isAddedWatchlist: resultBool,
        );
      },
    );
  }

  Future<void> removeFromWatchlistMovie(MovieDetail movie) async {
    final result = await removeWatchlist.execute(movie);
    final resultBool = await getWatchListStatus.execute(movie.id);

    result.fold(
          (failure) async {
        _state.value = WatchlistStatusMovieStateX(
          message: failure.message,
          isAddedWatchlist: resultBool,
        );
      },
          (successMessage) async {
        _state.value = WatchlistStatusMovieStateX(
          message: successMessage,
          isAddedWatchlist: resultBool,
        );
      },
    );
  }
}

class WatchlistStatusMovieStateX extends Equatable {
  final bool isAddedWatchlist;
  final String message;

  const WatchlistStatusMovieStateX({
    required this.isAddedWatchlist,
    required this.message,
  });

  @override
  List<Object> get props => [isAddedWatchlist];
}