import 'package:get/get.dart';

import '../../../../common/state_enum.dart';
import '../../../../domain/entities/movie.dart';
import '../../../../domain/usecases/get_movie_recommendations.dart';

class MoviesRecommendationController extends GetxController {
  final GetMovieRecommendations getMovieRecommendations;

  MoviesRecommendationController({
    required this.getMovieRecommendations,
  });

  List<Movie> _movieRecommendations = [];

  List<Movie> get movieRecommendations => _movieRecommendations;

  Rx<RequestState> _recommendationState = RequestState.Empty.obs;

  RequestState get recommendationState => _recommendationState.value;

  RxString _message = RxString('');

  String get message => _message.value;

  Future<void> fetchMoviesRecommendation(int id) async {
    _recommendationState.value = RequestState.Loading;
    final detailResult = await getMovieRecommendations.execute(id);
    detailResult.fold(
          (failure) {
        _recommendationState.value = RequestState.Error;
        _message.value = failure.message;
      },
          (movies) {
        _movieRecommendations = movies;
        _recommendationState.value = RequestState.Loaded;
      },
    );
  }
}