
import 'package:get/get.dart';

import '../../../../common/state_enum.dart';
import '../../../../domain/entities/movie_detail.dart';
import '../../../../domain/usecases/get_movie_detail.dart';

class MovieDetailController extends GetxController {
  final GetMovieDetail getMovieDetail;

  MovieDetailController({
    required this.getMovieDetail,
  });

  late MovieDetail _movie;

  MovieDetail get movie => _movie;

  Rx<RequestState> _movieState = RequestState.Empty.obs;

  RequestState get movieState => _movieState.value;

  RxString _message = RxString('');

  String get message => _message.value;

  Future<void> fetchMovieDetail(int id) async {
    _movieState.value = RequestState.Loading;
    final detailResult = await getMovieDetail.execute(id);
    detailResult.fold(
          (failure) {
        _movieState.value = RequestState.Error;
        _message.value = failure.message;
      },
          (movie) {
        _movie = movie;
        _movieState.value = RequestState.Loaded;
      },
    );
  }
}