import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'failures.dart';

class ErrorMapper {
  ErrorMapper._();

  static Failure map(Object error) {
    if (error is Failure) return error;
    if (error is FirebaseAuthException) return _auth(error);
    if (error is FirebaseException) return _firebase(error);
    if (error is DioException) return _dio(error);
    if (error is TimeoutException) return const TimeoutFailure();
    if (error is SocketException) return const NetworkFailure();
    if (error is FileSystemException) return const StorageFailure();
    return const UnknownFailure();
  }

  static Failure _auth(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return const AuthFailure('Enter a valid email');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthFailure('Email or password is wrong');
      case 'user-disabled':
        return const AuthFailure('This account has been disabled');
      case 'email-already-in-use':
        return const AuthFailure('This email is already used');
      case 'weak-password':
        return const AuthFailure('Use at least 8 characters');
      case 'too-many-requests':
        return const AuthFailure('Too many tries. Please wait and try again.');
      case 'requires-recent-login':
        return const AuthFailure('Please log in again to continue');
      case 'network-request-failed':
        return const NetworkFailure(
          'No internet connection. Please connect to log in.',
        );
      default:
        return const AuthFailure('Could not sign in. Try again.');
    }
  }

  static Failure _firebase(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
      case 'unauthenticated':
        return const PermissionFailure();
      case 'not-found':
      case 'object-not-found':
        return const NotFoundFailure();
      case 'unavailable':
      case 'network-request-failed':
        return const NetworkFailure();
      case 'deadline-exceeded':
        return const TimeoutFailure();
      default:
        return const ServerFailure();
    }
  }

  static Failure _dio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.cancel:
        return const UnknownFailure('Request cancelled');
      case DioExceptionType.badResponse:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return e.error is SocketException
            ? const NetworkFailure()
            : const ServerFailure();
      case DioExceptionType.transformTimeout:
        throw UnimplementedError();
    }
  }
}