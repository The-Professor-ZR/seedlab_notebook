part of 'connectivity_bloc.dart';

class ConnectivityState {
  const ConnectivityState({this.isOnline = true});

  final bool isOnline;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ConnectivityState && other.isOnline == isOnline;

  @override
  int get hashCode => isOnline.hashCode;
}