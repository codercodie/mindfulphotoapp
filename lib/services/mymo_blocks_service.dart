import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mymo/services/blocks/blocks.blocks.dart';

class MymoBlocksService {
  MymoBlocksService({String? baseUrl})
      : _blocks = Blocks(baseUrl: baseUrl ?? _defaultBaseUrl);

  final Blocks _blocks;

  static String get _defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:3001/aws-blocks/api';
    }

    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3001/aws-blocks/api';
    }

    return 'http://localhost:3001/aws-blocks/api';
  }

  Future<void> signUpForLocalTest({
    required String username,
    required String password,
  }) async {
    await _blocks.authApi.setAuthState(
      input: SignUpInput(
        username: username,
        password: password,
      ),
    );
  }

  Future<void> signInForLocalTest({
    required String username,
    required String password,
  }) async {
    await _blocks.authApi.setAuthState(
      input: SignInInput(
        username: username,
        password: password,
      ),
    );
  }

  Future<CreateMomentResult> createTestTextMoment({
    required String prompt,
    required String text,
  }) {
    return _blocks.api.createMoment(
      input: ApiCreateMomentInput(
        prompt: prompt,
        caption: '',
        momentType: ApiCreateMomentInputMomentType.text,
        textMomentText: text,
        textMomentBackgroundId: 'cozy_cream',
        textMomentFontId: 'quicksand',
        textMomentFontSize: 22,
        textMomentAlign: ApiCreateMomentInputTextMomentAlign.center,
        textMomentStickers: const [],
      ),
    );
  }

  Future<List<ListMomentsResult>> listMoments() {
    return _blocks.api.listMoments();
  }

  Future<void> deleteMoment(String momentId) async {
    await _blocks.api.deleteMoment(momentId: momentId);
  }
}