import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/result.dart';
import '../../discovery/domain/discovery.dart';
import '../../pets/domain/pet.dart';

part 'pet_match.freezed.dart';

enum SwipeAction { like, pass }

@freezed
abstract class PetMatch with _$PetMatch {
  const factory PetMatch({
    required String id,
    required PetMode mode,
    required DateTime matchedAt,
    required String petId,
    required String petName,
    required Candidate candidate,
  }) = _PetMatch;
}

typedef MatchPage = ({List<PetMatch> matches, bool hasMore});

abstract interface class MatchRepository {
  /// Returns the match when the other owner already liked this pet.
  Future<Result<PetMatch?>> swipe(
    String petId,
    String targetId,
    PetMode mode,
    SwipeAction action,
  );
  Future<Result<MatchPage>> list(PetMode? mode, int page);
  Future<Result<PetMatch>> get(String id);
  Future<Result<void>> unmatch(String id);
}
