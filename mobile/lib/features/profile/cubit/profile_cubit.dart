import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../auth/models/user_model.dart';
import '../../../core/constants/api_endpoints.dart';

class ProfileState extends Equatable {
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;

  const ProfileState({this.user, this.isLoading = false, this.errorMessage});

  ProfileState copyWith({UserModel? user, bool? isLoading, String? errorMessage, bool clearError = false}) {
    return ProfileState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [user, isLoading, errorMessage];
}

class ProfileCubit extends Cubit<ProfileState> {
  final Dio _dio;
  ProfileCubit({required Dio dio}) : _dio = dio, super(const ProfileState());

  Future<void> loadProfile() async {
    emit(state.copyWith(isLoading: true));
    try {
      final response = await _dio.get(ApiEndpoints.me);
      if (response.statusCode == 200 && response.data['success'] == true) {
        emit(state.copyWith(user: UserModel.fromJson(response.data['data']), isLoading: false));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: 'Failed to load profile'));
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch(ApiEndpoints.me, data: data);
      if (response.statusCode == 200 && response.data['success'] == true) {
        emit(state.copyWith(user: UserModel.fromJson(response.data['data'])));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update profile'));
    }
  }
}
