import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../blocs/location/location_bloc.dart';
import '../../../blocs/place/place_bloc.dart';
import '../../../blocs/spin/spin_cubit.dart';

/// 현재 반경·카테고리로 주변 가게를 불러와 뽑기를 시작하는 버튼.
class SpinButton extends StatelessWidget {
  const SpinButton({super.key});

  void _onPressed(BuildContext context) {
    final location = context.read<LocationBloc>().state;
    if (location is! LocationWithData) return;

    final spin = context.read<SpinCubit>().state;
    context.read<PlaceBloc>().add(
          FetchPlaces(
            categoryCode: spin.categoryCode,
            x: location.longitude,
            y: location.latitude,
            radius: spin.radius,
            keyword: spin.suggestedKeyword,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.select((PlaceBloc bloc) => bloc.state is PlaceLoading);
    final hasCategory =
        context.select((SpinCubit cubit) => cubit.state.hasCategory);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed:
            (!hasCategory || isLoading) ? null : () => _onPressed(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE0E0E0),
          disabledForegroundColor: Colors.white54,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shuffle_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('랜덤 가게 선택'),
                ],
              ),
      ),
    );
  }
}
