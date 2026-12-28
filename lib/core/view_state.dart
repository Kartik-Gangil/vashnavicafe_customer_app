sealed class ViewState<T> {
  const ViewState();
}

final class Loading<T> extends ViewState<T> {
  const Loading();
}

final class Data<T> extends ViewState<T> {
  const Data(this.value);
  final T value;
}

final class Empty<T> extends ViewState<T> {
  const Empty();
}

final class Failure<T> extends ViewState<T> {
  const Failure(this.message, {this.onRetry});
  final String message;
  final void Function()? onRetry;
}
