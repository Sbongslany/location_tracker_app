part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class LoginEvent extends AuthEvent {
  final AuthModel authModel;

  const LoginEvent(this.authModel);

  @override
  List<Object> get props => [authModel];
}

class RegisterEvent extends AuthEvent {
  final AuthModel authModel;

  const RegisterEvent(this.authModel);

  @override
  List<Object> get props => [authModel];
}

class LogoutEvent extends AuthEvent {}