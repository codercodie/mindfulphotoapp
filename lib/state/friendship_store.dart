import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/friend_request.dart';
import 'profile_store.dart';
import 'user_directory.dart';

final friendshipStoreProvider =
    NotifierProvider<FriendshipStore, FriendshipState>(FriendshipStore.new);

class FriendshipState {
  final Set<String> acceptedFriendPairs;
  final List<FriendRequest> requests;

  const FriendshipState({
    required this.acceptedFriendPairs,
    required this.requests,
  });

  FriendshipState copyWith({
    Set<String>? acceptedFriendPairs,
    List<FriendRequest>? requests,
  }) {
    return FriendshipState(
      acceptedFriendPairs: acceptedFriendPairs ?? this.acceptedFriendPairs,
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

    final acceptedPairs = {
      for (final friendId in currentUser.friendIds)
        _pairKey(currentUser.id, friendId),
    };

    final demoRequester = userDirectory.values
        .where((user) => user.id != currentUser.id)
        .where((user) => !currentUser.friendIds.contains(user.id))
        .where(
          (user) => !acceptedPairs.contains(_pairKey(currentUser.id, user.id)),
        )
        .firstOrNull;

    return FriendshipState(
      acceptedFriendPairs: acceptedPairs,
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

  bool areFriends(String firstUserId, String secondUserId) {
    return state.acceptedFriendPairs.contains(
      _pairKey(firstUserId, secondUserId),
    );
  }

  Set<String> friendIdsFor(String userId) {
    final friendIds = <String>{};

    for (final pairKey in state.acceptedFriendPairs) {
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

    if (areFriends(requestToAccept.fromUserId, requestToAccept.toUserId)) {
      declineRequest(requestId);
      return;
    }

    state = state.copyWith(
      acceptedFriendPairs: {
        ...state.acceptedFriendPairs,
        _pairKey(requestToAccept.fromUserId, requestToAccept.toUserId),
      },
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
    );
  }
}
