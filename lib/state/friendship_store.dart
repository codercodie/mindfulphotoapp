import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/friend_request.dart';
import 'profile_store.dart';
import 'user_directory.dart';

final friendshipStoreProvider =
    NotifierProvider<FriendshipStore, FriendshipState>(FriendshipStore.new);

class FriendshipState {
  final Set<String> acceptedFriendPairs;
  final Set<String> removedFriendPairs;
  final List<FriendRequest> requests;

  const FriendshipState({
    required this.acceptedFriendPairs,
    required this.removedFriendPairs,
    required this.requests,
  });

  FriendshipState copyWith({
    Set<String>? acceptedFriendPairs,
    Set<String>? removedFriendPairs,
    List<FriendRequest>? requests,
  }) {
    return FriendshipState(
      acceptedFriendPairs: acceptedFriendPairs ?? this.acceptedFriendPairs,
      removedFriendPairs: removedFriendPairs ?? this.removedFriendPairs,
      requests: requests ?? this.requests,
    );
  }
}

class FriendshipStore extends Notifier<FriendshipState> {
  static const String _pairSeparator = '|';

  @override
  FriendshipState build() {
    final currentUser = ref.read(profileStoreProvider);
    final userDirectory = ref.read(userDirectoryProvider);

    final acceptedPairs = <String>{
      for (final user in userDirectory.values)
        for (final friendId in user.friendIds) _pairKey(user.id, friendId),
    };

    final demoRequester = userDirectory.values
        .where((user) => user.id != currentUser.id)
        .where(
          (user) => !_areFriendsFromPairsOnly(
            currentUser.id,
            user.id,
            acceptedPairs,
            const {},
          ),
        )
        .firstOrNull;

    return FriendshipState(
      acceptedFriendPairs: acceptedPairs,
      removedFriendPairs: const {},
      requests: [
        if (demoRequester != null)
          FriendRequest(
            id: 'demo_request_${demoRequester.id}_${currentUser.id}',
            fromUserId: demoRequester.id,
            toUserId: currentUser.id,
            createdAt: DateTime.now(),
          ),
      ],
    );
  }

  String _pairKey(String firstUserId, String secondUserId) {
    final ids = [firstUserId, secondUserId]..sort();
    return '${ids[0]}$_pairSeparator${ids[1]}';
  }

  bool _areFriendsFromPairsOnly(
    String firstUserId,
    String secondUserId,
    Set<String> acceptedPairs,
    Set<String> removedPairs,
  ) {
    final pairKey = _pairKey(firstUserId, secondUserId);

    if (removedPairs.contains(pairKey)) {
      return false;
    }

    return acceptedPairs.contains(pairKey);
  }

  bool areFriends(String firstUserId, String secondUserId) {
    return _areFriendsFromPairsOnly(
      firstUserId,
      secondUserId,
      state.acceptedFriendPairs,
      state.removedFriendPairs,
    );
  }

  Set<String> friendIdsFor(String userId) {
    final friendIds = <String>{};

    for (final pairKey in state.acceptedFriendPairs) {
      if (state.removedFriendPairs.contains(pairKey)) {
        continue;
      }

      final parts = pairKey.split(_pairSeparator);

      if (parts.length != 2) {
        continue;
      }

      final firstUserId = parts[0];
      final secondUserId = parts[1];

      if (firstUserId == userId) {
        friendIds.add(secondUserId);
      }

      if (secondUserId == userId) {
        friendIds.add(firstUserId);
      }
    }

    friendIds.remove(userId);
    return friendIds;
  }

  FriendRequest? requestBetween(String firstUserId, String secondUserId) {
    for (final request in state.requests) {
      final sameDirection =
          request.fromUserId == firstUserId && request.toUserId == secondUserId;

      final oppositeDirection =
          request.fromUserId == secondUserId && request.toUserId == firstUserId;

      if (sameDirection || oppositeDirection) {
        return request;
      }
    }

    return null;
  }

  List<FriendRequest> incomingRequestsFor(String userId) {
    return state.requests
        .where((request) => request.toUserId == userId)
        .where((request) => !areFriends(request.fromUserId, request.toUserId))
        .toList();
  }

  void sendRequest({required String fromUserId, required String toUserId}) {
    if (fromUserId == toUserId) return;
    if (areFriends(fromUserId, toUserId)) return;

    final existingRequest = requestBetween(fromUserId, toUserId);

    if (existingRequest != null) return;

    final request = FriendRequest(
      id: 'request_${fromUserId}_${toUserId}_${DateTime.now().microsecondsSinceEpoch}',
      fromUserId: fromUserId,
      toUserId: toUserId,
      createdAt: DateTime.now(),
    );

    state = state.copyWith(requests: [...state.requests, request]);
  }

  void acceptRequest(String requestId) {
    FriendRequest? requestToAccept;

    for (final request in state.requests) {
      if (request.id == requestId) {
        requestToAccept = request;
        break;
      }
    }

    if (requestToAccept == null) return;

    final pairKey = _pairKey(
      requestToAccept.fromUserId,
      requestToAccept.toUserId,
    );

    state = state.copyWith(
      acceptedFriendPairs: {...state.acceptedFriendPairs, pairKey},
      removedFriendPairs: state.removedFriendPairs
          .where((removedPair) => removedPair != pairKey)
          .toSet(),
      requests: state.requests
          .where((request) => request.id != requestId)
          .toList(),
    );
  }

  void declineRequest(String requestId) {
    state = state.copyWith(
      requests: state.requests
          .where((request) => request.id != requestId)
          .toList(),
    );
  }

  void removeFriend(String firstUserId, String secondUserId) {
    final pairKey = _pairKey(firstUserId, secondUserId);

    state = state.copyWith(
      acceptedFriendPairs: state.acceptedFriendPairs
          .where((key) => key != pairKey)
          .toSet(),
      removedFriendPairs: {...state.removedFriendPairs, pairKey},
      requests: state.requests.where((request) {
        final sameDirection =
            request.fromUserId == firstUserId &&
            request.toUserId == secondUserId;

        final oppositeDirection =
            request.fromUserId == secondUserId &&
            request.toUserId == firstUserId;

        return !sameDirection && !oppositeDirection;
      }).toList(),
    );
  }
}
