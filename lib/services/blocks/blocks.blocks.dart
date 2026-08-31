// GENERATED CODE — DO NOT MODIFY BY HAND
// Generator: blocks-codegen
// Source: api v1.0.0
// ignore_for_file: constant_identifier_names

import 'package:blocks_runtime/blocks_runtime.dart';
export 'package:blocks_runtime/blocks_runtime.dart'
    show BlocksClient, BlocksRpcException, SessionStore, InMemorySessionStore;
export 'package:blocks_runtime/blocks_runtime.dart'
    show RealtimeChannel, FileDownloadHandle, FileUploadHandle;

// --- Models ---

enum AuthStateState {
  signedOut,
  signedIn,
  confirmingSignUp,
  confirmingSignIn,
  confirmingMfa,
  confirmingPasswordReset;

  String toJson() => name;
  static AuthStateState fromJson(String json) => values.byName(json);
}

class AuthUser {
  final String userId;
  final String username;

  const AuthUser({required this.userId, required this.username});

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      userId: json['userId'] as String,
      username: json['username'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'userId': userId, 'username': username};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthUser && userId == other.userId && username == other.username;

  @override
  int get hashCode => Object.hash(userId, username);

  @override
  String toString() => 'AuthUser(userId: $userId, username: $username)';
}

enum AuthActionMethod {
  GET,
  POST;

  String toJson() => name;
  static AuthActionMethod fromJson(String json) => values.byName(json);
}

enum AuthActionCapability {
  webauthnGet,
  webauthnCreate;

  static const _jsonMap = <String, AuthActionCapability>{
    'webauthn-get': webauthnGet,
    'webauthn-create': webauthnCreate,
  };
  static const _toJsonMap = <AuthActionCapability, String>{
    webauthnGet: 'webauthn-get',
    webauthnCreate: 'webauthn-create',
  };
  String toJson() => _toJsonMap[this]!;
  static AuthActionCapability fromJson(String json) => _jsonMap[json]!;
}

class AuthAction {
  final String name;
  final String label;
  final List<AuthField> fields;
  final String? url;
  final AuthActionMethod? method;
  final AuthActionCapability? capability;

  const AuthAction({
    required this.name,
    required this.label,
    required this.fields,
    this.url,
    this.method,
    this.capability,
  });

  factory AuthAction.fromJson(Map<String, dynamic> json) {
    return AuthAction(
      name: json['name'] as String,
      label: json['label'] as String,
      fields: (json['fields'] as List<dynamic>)
          .map((e) => AuthField.fromJson(e as Map<String, dynamic>))
          .toList(),
      url: json['url'] as String?,
      method: json['method'] != null
          ? AuthActionMethod.fromJson(json['method'] as String)
          : null,
      capability: json['capability'] != null
          ? AuthActionCapability.fromJson(json['capability'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'label': label,
      'fields': fields.map((e) => e.toJson()).toList(),
      if (url != null) 'url': url,
      if (method != null) 'method': method?.toJson(),
      if (capability != null) 'capability': capability?.toJson(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthAction &&
          name == other.name &&
          label == other.label &&
          fields == other.fields &&
          url == other.url &&
          method == other.method &&
          capability == other.capability;

  @override
  int get hashCode => Object.hash(name, label, fields, url, method, capability);

  @override
  String toString() =>
      'AuthAction(name: $name, label: $label, fields: $fields, url: $url, method: $method, capability: $capability)';
}

enum AuthFieldType {
  number,
  text,
  password,
  email,
  tel,
  hidden;

  String toJson() => name;
  static AuthFieldType fromJson(String json) => values.byName(json);
}

class AuthField {
  final String name;
  final String label;
  final AuthFieldType type;
  final bool required$;
  final String? defaultValue;

  const AuthField({
    required this.name,
    required this.label,
    required this.type,
    required this.required$,
    this.defaultValue,
  });

  factory AuthField.fromJson(Map<String, dynamic> json) {
    return AuthField(
      name: json['name'] as String,
      label: json['label'] as String,
      type: AuthFieldType.fromJson(json['type'] as String),
      required$: json['required'] as bool,
      defaultValue: json['defaultValue'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'label': label,
      'type': type.toJson(),
      'required': required$,
      if (defaultValue != null) 'defaultValue': defaultValue,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthField &&
          name == other.name &&
          label == other.label &&
          type == other.type &&
          required$ == other.required$ &&
          defaultValue == other.defaultValue;

  @override
  int get hashCode => Object.hash(name, label, type, required$, defaultValue);

  @override
  String toString() =>
      'AuthField(name: $name, label: $label, type: $type, required\$: ${required$}, defaultValue: $defaultValue)';
}

enum ApiCreateMomentInputMomentType {
  photo,
  text;

  String toJson() => name;
  static ApiCreateMomentInputMomentType fromJson(String json) =>
      values.byName(json);
}

enum ApiCreateMomentInputTextMomentAlign {
  left,
  center,
  right;

  String toJson() => name;
  static ApiCreateMomentInputTextMomentAlign fromJson(String json) =>
      values.byName(json);
}

enum CreateMomentResultMomentType {
  photo,
  text;

  String toJson() => name;
  static CreateMomentResultMomentType fromJson(String json) =>
      values.byName(json);
}

enum CreateMomentResultTextMomentAlign {
  left,
  center,
  right;

  String toJson() => name;
  static CreateMomentResultTextMomentAlign fromJson(String json) =>
      values.byName(json);
}

enum ListMomentsResultMomentType {
  photo,
  text;

  String toJson() => name;
  static ListMomentsResultMomentType fromJson(String json) =>
      values.byName(json);
}

enum ListMomentsResultTextMomentAlign {
  left,
  center,
  right;

  String toJson() => name;
  static ListMomentsResultTextMomentAlign fromJson(String json) =>
      values.byName(json);
}

enum UpdateCaptionResultMomentType {
  photo,
  text;

  String toJson() => name;
  static UpdateCaptionResultMomentType fromJson(String json) =>
      values.byName(json);
}

enum UpdateCaptionResultTextMomentAlign {
  left,
  center,
  right;

  String toJson() => name;
  static UpdateCaptionResultTextMomentAlign fromJson(String json) =>
      values.byName(json);
}

enum ApiUpdateTextMomentInputTextMomentAlign {
  left,
  center,
  right;

  String toJson() => name;
  static ApiUpdateTextMomentInputTextMomentAlign fromJson(String json) =>
      values.byName(json);
}

enum UpdateTextMomentResultMomentType {
  photo,
  text;

  String toJson() => name;
  static UpdateTextMomentResultMomentType fromJson(String json) =>
      values.byName(json);
}

enum UpdateTextMomentResultTextMomentAlign {
  left,
  center,
  right;

  String toJson() => name;
  static UpdateTextMomentResultTextMomentAlign fromJson(String json) =>
      values.byName(json);
}

sealed class ConfirmSignInInputChallenge {
  const ConfirmSignInInputChallenge();
  Map<String, dynamic> toJson();
  static ConfirmSignInInputChallenge fromJson(Map<String, dynamic> json) {
    switch (json['challenge'] as String) {
      case 'code':
        return CodeConfirmSignInInputChallenge.fromJson(json);
      case 'mfaType':
        return MfaTypeConfirmSignInInputChallenge.fromJson(json);
      case 'newPassword':
        return NewPasswordConfirmSignInInputChallenge.fromJson(json);
      case 'totpSetup':
        return TotpSetupConfirmSignInInputChallenge.fromJson(json);
      case 'email':
        return EmailConfirmSignInInputChallenge.fromJson(json);
      case 'password':
        return PasswordConfirmSignInInputChallenge.fromJson(json);
      case 'firstFactor':
        return FirstFactorConfirmSignInInputChallenge.fromJson(json);
      case 'webauthn':
        return WebauthnConfirmSignInInputChallenge.fromJson(json);
      default:
        throw ArgumentError('Unknown challenge: ${json['challenge']}');
    }
  }
}

class CodeConfirmSignInInputChallenge extends ConfirmSignInInputChallenge {
  final String code;

  const CodeConfirmSignInInputChallenge({required this.code});

  factory CodeConfirmSignInInputChallenge.fromJson(Map<String, dynamic> json) {
    return CodeConfirmSignInInputChallenge(code: json['code'] as String);
  }

  @override
  Map<String, dynamic> toJson() {
    return {'challenge': 'code', 'code': code};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CodeConfirmSignInInputChallenge && code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'CodeConfirmSignInInputChallenge(code: $code)';
}

class MfaTypeConfirmSignInInputChallenge extends ConfirmSignInInputChallenge {
  final String mfaType;

  const MfaTypeConfirmSignInInputChallenge({required this.mfaType});

  factory MfaTypeConfirmSignInInputChallenge.fromJson(
    Map<String, dynamic> json,
  ) {
    return MfaTypeConfirmSignInInputChallenge(
      mfaType: json['mfaType'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'challenge': 'mfaType', 'mfaType': mfaType};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MfaTypeConfirmSignInInputChallenge && mfaType == other.mfaType;

  @override
  int get hashCode => mfaType.hashCode;

  @override
  String toString() => 'MfaTypeConfirmSignInInputChallenge(mfaType: $mfaType)';
}

class NewPasswordConfirmSignInInputChallenge
    extends ConfirmSignInInputChallenge {
  final String newPassword;

  const NewPasswordConfirmSignInInputChallenge({required this.newPassword});

  factory NewPasswordConfirmSignInInputChallenge.fromJson(
    Map<String, dynamic> json,
  ) {
    return NewPasswordConfirmSignInInputChallenge(
      newPassword: json['newPassword'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'challenge': 'newPassword', 'newPassword': newPassword};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NewPasswordConfirmSignInInputChallenge &&
          newPassword == other.newPassword;

  @override
  int get hashCode => newPassword.hashCode;

  @override
  String toString() =>
      'NewPasswordConfirmSignInInputChallenge(newPassword: $newPassword)';
}

class TotpSetupConfirmSignInInputChallenge extends ConfirmSignInInputChallenge {
  final String sharedSecret;
  final String code;

  const TotpSetupConfirmSignInInputChallenge({
    required this.sharedSecret,
    required this.code,
  });

  factory TotpSetupConfirmSignInInputChallenge.fromJson(
    Map<String, dynamic> json,
  ) {
    return TotpSetupConfirmSignInInputChallenge(
      sharedSecret: json['sharedSecret'] as String,
      code: json['code'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'challenge': 'totpSetup',
      'sharedSecret': sharedSecret,
      'code': code,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TotpSetupConfirmSignInInputChallenge &&
          sharedSecret == other.sharedSecret &&
          code == other.code;

  @override
  int get hashCode => Object.hash(sharedSecret, code);

  @override
  String toString() =>
      'TotpSetupConfirmSignInInputChallenge(sharedSecret: $sharedSecret, code: $code)';
}

class EmailConfirmSignInInputChallenge extends ConfirmSignInInputChallenge {
  final String email;

  const EmailConfirmSignInInputChallenge({required this.email});

  factory EmailConfirmSignInInputChallenge.fromJson(Map<String, dynamic> json) {
    return EmailConfirmSignInInputChallenge(email: json['email'] as String);
  }

  @override
  Map<String, dynamic> toJson() {
    return {'challenge': 'email', 'email': email};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EmailConfirmSignInInputChallenge && email == other.email;

  @override
  int get hashCode => email.hashCode;

  @override
  String toString() => 'EmailConfirmSignInInputChallenge(email: $email)';
}

class PasswordConfirmSignInInputChallenge extends ConfirmSignInInputChallenge {
  final String password;

  const PasswordConfirmSignInInputChallenge({required this.password});

  factory PasswordConfirmSignInInputChallenge.fromJson(
    Map<String, dynamic> json,
  ) {
    return PasswordConfirmSignInInputChallenge(
      password: json['password'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'challenge': 'password', 'password': password};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PasswordConfirmSignInInputChallenge &&
          password == other.password;

  @override
  int get hashCode => password.hashCode;

  @override
  String toString() =>
      'PasswordConfirmSignInInputChallenge(password: $password)';
}

class FirstFactorConfirmSignInInputChallenge
    extends ConfirmSignInInputChallenge {
  final String firstFactor;

  const FirstFactorConfirmSignInInputChallenge({required this.firstFactor});

  factory FirstFactorConfirmSignInInputChallenge.fromJson(
    Map<String, dynamic> json,
  ) {
    return FirstFactorConfirmSignInInputChallenge(
      firstFactor: json['firstFactor'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'challenge': 'firstFactor', 'firstFactor': firstFactor};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FirstFactorConfirmSignInInputChallenge &&
          firstFactor == other.firstFactor;

  @override
  int get hashCode => firstFactor.hashCode;

  @override
  String toString() =>
      'FirstFactorConfirmSignInInputChallenge(firstFactor: $firstFactor)';
}

class WebauthnConfirmSignInInputChallenge extends ConfirmSignInInputChallenge {
  final String credential;

  const WebauthnConfirmSignInInputChallenge({required this.credential});

  factory WebauthnConfirmSignInInputChallenge.fromJson(
    Map<String, dynamic> json,
  ) {
    return WebauthnConfirmSignInInputChallenge(
      credential: json['credential'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'challenge': 'webauthn', 'credential': credential};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WebauthnConfirmSignInInputChallenge &&
          credential == other.credential;

  @override
  int get hashCode => credential.hashCode;

  @override
  String toString() =>
      'WebauthnConfirmSignInInputChallenge(credential: $credential)';
}

// --- API Namespaces ---

class ApiCreateMomentInput {
  final String prompt;
  final String? caption;
  final ApiCreateMomentInputMomentType? momentType;
  final String? textMomentText;
  final String? textMomentBackgroundId;
  final String? textMomentFontId;
  final num? textMomentFontSize;
  final ApiCreateMomentInputTextMomentAlign? textMomentAlign;
  final List<String>? textMomentStickers;

  const ApiCreateMomentInput({
    required this.prompt,
    this.caption,
    this.momentType,
    this.textMomentText,
    this.textMomentBackgroundId,
    this.textMomentFontId,
    this.textMomentFontSize,
    this.textMomentAlign,
    this.textMomentStickers,
  });

  factory ApiCreateMomentInput.fromJson(Map<String, dynamic> json) {
    return ApiCreateMomentInput(
      prompt: json['prompt'] as String,
      caption: json['caption'] as String?,
      momentType: json['momentType'] != null
          ? ApiCreateMomentInputMomentType.fromJson(
              json['momentType'] as String,
            )
          : null,
      textMomentText: json['textMomentText'] as String?,
      textMomentBackgroundId: json['textMomentBackgroundId'] as String?,
      textMomentFontId: json['textMomentFontId'] as String?,
      textMomentFontSize: json['textMomentFontSize'] as num?,
      textMomentAlign: json['textMomentAlign'] != null
          ? ApiCreateMomentInputTextMomentAlign.fromJson(
              json['textMomentAlign'] as String,
            )
          : null,
      textMomentStickers: (json['textMomentStickers'] as List<dynamic>?)
          ?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prompt': prompt,
      if (caption != null) 'caption': caption,
      if (momentType != null) 'momentType': momentType?.toJson(),
      if (textMomentText != null) 'textMomentText': textMomentText,
      if (textMomentBackgroundId != null)
        'textMomentBackgroundId': textMomentBackgroundId,
      if (textMomentFontId != null) 'textMomentFontId': textMomentFontId,
      if (textMomentFontSize != null) 'textMomentFontSize': textMomentFontSize,
      if (textMomentAlign != null) 'textMomentAlign': textMomentAlign?.toJson(),
      if (textMomentStickers != null) 'textMomentStickers': textMomentStickers,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApiCreateMomentInput &&
          prompt == other.prompt &&
          caption == other.caption &&
          momentType == other.momentType &&
          textMomentText == other.textMomentText &&
          textMomentBackgroundId == other.textMomentBackgroundId &&
          textMomentFontId == other.textMomentFontId &&
          textMomentFontSize == other.textMomentFontSize &&
          textMomentAlign == other.textMomentAlign &&
          textMomentStickers == other.textMomentStickers;

  @override
  int get hashCode => Object.hash(
    prompt,
    caption,
    momentType,
    textMomentText,
    textMomentBackgroundId,
    textMomentFontId,
    textMomentFontSize,
    textMomentAlign,
    textMomentStickers,
  );

  @override
  String toString() =>
      'ApiCreateMomentInput(prompt: $prompt, caption: $caption, momentType: $momentType, textMomentText: $textMomentText, textMomentBackgroundId: $textMomentBackgroundId, textMomentFontId: $textMomentFontId, textMomentFontSize: $textMomentFontSize, textMomentAlign: $textMomentAlign, textMomentStickers: $textMomentStickers)';
}

class CreateMomentResult {
  final String userId;
  final String momentId;
  final String prompt;
  final String caption;
  final CreateMomentResultMomentType momentType;
  final num version;
  final num createdAt;
  final num updatedAt;
  final String? textMomentText;
  final String? textMomentBackgroundId;
  final String? textMomentFontId;
  final num? textMomentFontSize;
  final CreateMomentResultTextMomentAlign? textMomentAlign;
  final List<String>? textMomentStickers;

  const CreateMomentResult({
    required this.userId,
    required this.momentId,
    required this.prompt,
    required this.caption,
    required this.momentType,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.textMomentText,
    this.textMomentBackgroundId,
    this.textMomentFontId,
    this.textMomentFontSize,
    this.textMomentAlign,
    this.textMomentStickers,
  });

  factory CreateMomentResult.fromJson(Map<String, dynamic> json) {
    return CreateMomentResult(
      userId: json['userId'] as String,
      momentId: json['momentId'] as String,
      prompt: json['prompt'] as String,
      caption: json['caption'] as String,
      momentType: CreateMomentResultMomentType.fromJson(
        json['momentType'] as String,
      ),
      version: json['version'] as num,
      createdAt: json['createdAt'] as num,
      updatedAt: json['updatedAt'] as num,
      textMomentText: json['textMomentText'] as String?,
      textMomentBackgroundId: json['textMomentBackgroundId'] as String?,
      textMomentFontId: json['textMomentFontId'] as String?,
      textMomentFontSize: json['textMomentFontSize'] as num?,
      textMomentAlign: json['textMomentAlign'] != null
          ? CreateMomentResultTextMomentAlign.fromJson(
              json['textMomentAlign'] as String,
            )
          : null,
      textMomentStickers: (json['textMomentStickers'] as List<dynamic>?)
          ?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'momentId': momentId,
      'prompt': prompt,
      'caption': caption,
      'momentType': momentType.toJson(),
      'version': version,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      if (textMomentText != null) 'textMomentText': textMomentText,
      if (textMomentBackgroundId != null)
        'textMomentBackgroundId': textMomentBackgroundId,
      if (textMomentFontId != null) 'textMomentFontId': textMomentFontId,
      if (textMomentFontSize != null) 'textMomentFontSize': textMomentFontSize,
      if (textMomentAlign != null) 'textMomentAlign': textMomentAlign?.toJson(),
      if (textMomentStickers != null) 'textMomentStickers': textMomentStickers,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateMomentResult &&
          userId == other.userId &&
          momentId == other.momentId &&
          prompt == other.prompt &&
          caption == other.caption &&
          momentType == other.momentType &&
          version == other.version &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          textMomentText == other.textMomentText &&
          textMomentBackgroundId == other.textMomentBackgroundId &&
          textMomentFontId == other.textMomentFontId &&
          textMomentFontSize == other.textMomentFontSize &&
          textMomentAlign == other.textMomentAlign &&
          textMomentStickers == other.textMomentStickers;

  @override
  int get hashCode => Object.hash(
    userId,
    momentId,
    prompt,
    caption,
    momentType,
    version,
    createdAt,
    updatedAt,
    textMomentText,
    textMomentBackgroundId,
    textMomentFontId,
    textMomentFontSize,
    textMomentAlign,
    textMomentStickers,
  );

  @override
  String toString() =>
      'CreateMomentResult(userId: $userId, momentId: $momentId, prompt: $prompt, caption: $caption, momentType: $momentType, version: $version, createdAt: $createdAt, updatedAt: $updatedAt, textMomentText: $textMomentText, textMomentBackgroundId: $textMomentBackgroundId, textMomentFontId: $textMomentFontId, textMomentFontSize: $textMomentFontSize, textMomentAlign: $textMomentAlign, textMomentStickers: $textMomentStickers)';
}

class DeleteMomentResult {
  final bool success;

  const DeleteMomentResult({required this.success});

  factory DeleteMomentResult.fromJson(Map<String, dynamic> json) {
    return DeleteMomentResult(success: json['success'] as bool);
  }

  Map<String, dynamic> toJson() {
    return {'success': success};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeleteMomentResult && success == other.success;

  @override
  int get hashCode => success.hashCode;

  @override
  String toString() => 'DeleteMomentResult(success: $success)';
}

class ListMomentsResult {
  final String userId;
  final String momentId;
  final String prompt;
  final String caption;
  final ListMomentsResultMomentType momentType;
  final num version;
  final num createdAt;
  final num updatedAt;
  final String? textMomentText;
  final String? textMomentBackgroundId;
  final String? textMomentFontId;
  final num? textMomentFontSize;
  final ListMomentsResultTextMomentAlign? textMomentAlign;
  final List<String>? textMomentStickers;

  const ListMomentsResult({
    required this.userId,
    required this.momentId,
    required this.prompt,
    required this.caption,
    required this.momentType,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.textMomentText,
    this.textMomentBackgroundId,
    this.textMomentFontId,
    this.textMomentFontSize,
    this.textMomentAlign,
    this.textMomentStickers,
  });

  factory ListMomentsResult.fromJson(Map<String, dynamic> json) {
    return ListMomentsResult(
      userId: json['userId'] as String,
      momentId: json['momentId'] as String,
      prompt: json['prompt'] as String,
      caption: json['caption'] as String,
      momentType: ListMomentsResultMomentType.fromJson(
        json['momentType'] as String,
      ),
      version: json['version'] as num,
      createdAt: json['createdAt'] as num,
      updatedAt: json['updatedAt'] as num,
      textMomentText: json['textMomentText'] as String?,
      textMomentBackgroundId: json['textMomentBackgroundId'] as String?,
      textMomentFontId: json['textMomentFontId'] as String?,
      textMomentFontSize: json['textMomentFontSize'] as num?,
      textMomentAlign: json['textMomentAlign'] != null
          ? ListMomentsResultTextMomentAlign.fromJson(
              json['textMomentAlign'] as String,
            )
          : null,
      textMomentStickers: (json['textMomentStickers'] as List<dynamic>?)
          ?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'momentId': momentId,
      'prompt': prompt,
      'caption': caption,
      'momentType': momentType.toJson(),
      'version': version,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      if (textMomentText != null) 'textMomentText': textMomentText,
      if (textMomentBackgroundId != null)
        'textMomentBackgroundId': textMomentBackgroundId,
      if (textMomentFontId != null) 'textMomentFontId': textMomentFontId,
      if (textMomentFontSize != null) 'textMomentFontSize': textMomentFontSize,
      if (textMomentAlign != null) 'textMomentAlign': textMomentAlign?.toJson(),
      if (textMomentStickers != null) 'textMomentStickers': textMomentStickers,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListMomentsResult &&
          userId == other.userId &&
          momentId == other.momentId &&
          prompt == other.prompt &&
          caption == other.caption &&
          momentType == other.momentType &&
          version == other.version &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          textMomentText == other.textMomentText &&
          textMomentBackgroundId == other.textMomentBackgroundId &&
          textMomentFontId == other.textMomentFontId &&
          textMomentFontSize == other.textMomentFontSize &&
          textMomentAlign == other.textMomentAlign &&
          textMomentStickers == other.textMomentStickers;

  @override
  int get hashCode => Object.hash(
    userId,
    momentId,
    prompt,
    caption,
    momentType,
    version,
    createdAt,
    updatedAt,
    textMomentText,
    textMomentBackgroundId,
    textMomentFontId,
    textMomentFontSize,
    textMomentAlign,
    textMomentStickers,
  );

  @override
  String toString() =>
      'ListMomentsResult(userId: $userId, momentId: $momentId, prompt: $prompt, caption: $caption, momentType: $momentType, version: $version, createdAt: $createdAt, updatedAt: $updatedAt, textMomentText: $textMomentText, textMomentBackgroundId: $textMomentBackgroundId, textMomentFontId: $textMomentFontId, textMomentFontSize: $textMomentFontSize, textMomentAlign: $textMomentAlign, textMomentStickers: $textMomentStickers)';
}

class UpdateCaptionResult {
  final String userId;
  final String momentId;
  final String prompt;
  final String caption;
  final UpdateCaptionResultMomentType momentType;
  final num version;
  final num createdAt;
  final num updatedAt;
  final String? textMomentText;
  final String? textMomentBackgroundId;
  final String? textMomentFontId;
  final num? textMomentFontSize;
  final UpdateCaptionResultTextMomentAlign? textMomentAlign;
  final List<String>? textMomentStickers;

  const UpdateCaptionResult({
    required this.userId,
    required this.momentId,
    required this.prompt,
    required this.caption,
    required this.momentType,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.textMomentText,
    this.textMomentBackgroundId,
    this.textMomentFontId,
    this.textMomentFontSize,
    this.textMomentAlign,
    this.textMomentStickers,
  });

  factory UpdateCaptionResult.fromJson(Map<String, dynamic> json) {
    return UpdateCaptionResult(
      userId: json['userId'] as String,
      momentId: json['momentId'] as String,
      prompt: json['prompt'] as String,
      caption: json['caption'] as String,
      momentType: UpdateCaptionResultMomentType.fromJson(
        json['momentType'] as String,
      ),
      version: json['version'] as num,
      createdAt: json['createdAt'] as num,
      updatedAt: json['updatedAt'] as num,
      textMomentText: json['textMomentText'] as String?,
      textMomentBackgroundId: json['textMomentBackgroundId'] as String?,
      textMomentFontId: json['textMomentFontId'] as String?,
      textMomentFontSize: json['textMomentFontSize'] as num?,
      textMomentAlign: json['textMomentAlign'] != null
          ? UpdateCaptionResultTextMomentAlign.fromJson(
              json['textMomentAlign'] as String,
            )
          : null,
      textMomentStickers: (json['textMomentStickers'] as List<dynamic>?)
          ?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'momentId': momentId,
      'prompt': prompt,
      'caption': caption,
      'momentType': momentType.toJson(),
      'version': version,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      if (textMomentText != null) 'textMomentText': textMomentText,
      if (textMomentBackgroundId != null)
        'textMomentBackgroundId': textMomentBackgroundId,
      if (textMomentFontId != null) 'textMomentFontId': textMomentFontId,
      if (textMomentFontSize != null) 'textMomentFontSize': textMomentFontSize,
      if (textMomentAlign != null) 'textMomentAlign': textMomentAlign?.toJson(),
      if (textMomentStickers != null) 'textMomentStickers': textMomentStickers,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateCaptionResult &&
          userId == other.userId &&
          momentId == other.momentId &&
          prompt == other.prompt &&
          caption == other.caption &&
          momentType == other.momentType &&
          version == other.version &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          textMomentText == other.textMomentText &&
          textMomentBackgroundId == other.textMomentBackgroundId &&
          textMomentFontId == other.textMomentFontId &&
          textMomentFontSize == other.textMomentFontSize &&
          textMomentAlign == other.textMomentAlign &&
          textMomentStickers == other.textMomentStickers;

  @override
  int get hashCode => Object.hash(
    userId,
    momentId,
    prompt,
    caption,
    momentType,
    version,
    createdAt,
    updatedAt,
    textMomentText,
    textMomentBackgroundId,
    textMomentFontId,
    textMomentFontSize,
    textMomentAlign,
    textMomentStickers,
  );

  @override
  String toString() =>
      'UpdateCaptionResult(userId: $userId, momentId: $momentId, prompt: $prompt, caption: $caption, momentType: $momentType, version: $version, createdAt: $createdAt, updatedAt: $updatedAt, textMomentText: $textMomentText, textMomentBackgroundId: $textMomentBackgroundId, textMomentFontId: $textMomentFontId, textMomentFontSize: $textMomentFontSize, textMomentAlign: $textMomentAlign, textMomentStickers: $textMomentStickers)';
}

class ApiUpdateTextMomentInput {
  final String textMomentText;
  final String textMomentBackgroundId;
  final String textMomentFontId;
  final num textMomentFontSize;
  final ApiUpdateTextMomentInputTextMomentAlign textMomentAlign;
  final List<String>? textMomentStickers;

  const ApiUpdateTextMomentInput({
    required this.textMomentText,
    required this.textMomentBackgroundId,
    required this.textMomentFontId,
    required this.textMomentFontSize,
    required this.textMomentAlign,
    this.textMomentStickers,
  });

  factory ApiUpdateTextMomentInput.fromJson(Map<String, dynamic> json) {
    return ApiUpdateTextMomentInput(
      textMomentText: json['textMomentText'] as String,
      textMomentBackgroundId: json['textMomentBackgroundId'] as String,
      textMomentFontId: json['textMomentFontId'] as String,
      textMomentFontSize: json['textMomentFontSize'] as num,
      textMomentAlign: ApiUpdateTextMomentInputTextMomentAlign.fromJson(
        json['textMomentAlign'] as String,
      ),
      textMomentStickers: (json['textMomentStickers'] as List<dynamic>?)
          ?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'textMomentText': textMomentText,
      'textMomentBackgroundId': textMomentBackgroundId,
      'textMomentFontId': textMomentFontId,
      'textMomentFontSize': textMomentFontSize,
      'textMomentAlign': textMomentAlign.toJson(),
      if (textMomentStickers != null) 'textMomentStickers': textMomentStickers,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApiUpdateTextMomentInput &&
          textMomentText == other.textMomentText &&
          textMomentBackgroundId == other.textMomentBackgroundId &&
          textMomentFontId == other.textMomentFontId &&
          textMomentFontSize == other.textMomentFontSize &&
          textMomentAlign == other.textMomentAlign &&
          textMomentStickers == other.textMomentStickers;

  @override
  int get hashCode => Object.hash(
    textMomentText,
    textMomentBackgroundId,
    textMomentFontId,
    textMomentFontSize,
    textMomentAlign,
    textMomentStickers,
  );

  @override
  String toString() =>
      'ApiUpdateTextMomentInput(textMomentText: $textMomentText, textMomentBackgroundId: $textMomentBackgroundId, textMomentFontId: $textMomentFontId, textMomentFontSize: $textMomentFontSize, textMomentAlign: $textMomentAlign, textMomentStickers: $textMomentStickers)';
}

class UpdateTextMomentResult {
  final String userId;
  final String momentId;
  final String prompt;
  final String caption;
  final UpdateTextMomentResultMomentType momentType;
  final num version;
  final num createdAt;
  final num updatedAt;
  final String? textMomentText;
  final String? textMomentBackgroundId;
  final String? textMomentFontId;
  final num? textMomentFontSize;
  final UpdateTextMomentResultTextMomentAlign? textMomentAlign;
  final List<String>? textMomentStickers;

  const UpdateTextMomentResult({
    required this.userId,
    required this.momentId,
    required this.prompt,
    required this.caption,
    required this.momentType,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.textMomentText,
    this.textMomentBackgroundId,
    this.textMomentFontId,
    this.textMomentFontSize,
    this.textMomentAlign,
    this.textMomentStickers,
  });

  factory UpdateTextMomentResult.fromJson(Map<String, dynamic> json) {
    return UpdateTextMomentResult(
      userId: json['userId'] as String,
      momentId: json['momentId'] as String,
      prompt: json['prompt'] as String,
      caption: json['caption'] as String,
      momentType: UpdateTextMomentResultMomentType.fromJson(
        json['momentType'] as String,
      ),
      version: json['version'] as num,
      createdAt: json['createdAt'] as num,
      updatedAt: json['updatedAt'] as num,
      textMomentText: json['textMomentText'] as String?,
      textMomentBackgroundId: json['textMomentBackgroundId'] as String?,
      textMomentFontId: json['textMomentFontId'] as String?,
      textMomentFontSize: json['textMomentFontSize'] as num?,
      textMomentAlign: json['textMomentAlign'] != null
          ? UpdateTextMomentResultTextMomentAlign.fromJson(
              json['textMomentAlign'] as String,
            )
          : null,
      textMomentStickers: (json['textMomentStickers'] as List<dynamic>?)
          ?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'momentId': momentId,
      'prompt': prompt,
      'caption': caption,
      'momentType': momentType.toJson(),
      'version': version,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      if (textMomentText != null) 'textMomentText': textMomentText,
      if (textMomentBackgroundId != null)
        'textMomentBackgroundId': textMomentBackgroundId,
      if (textMomentFontId != null) 'textMomentFontId': textMomentFontId,
      if (textMomentFontSize != null) 'textMomentFontSize': textMomentFontSize,
      if (textMomentAlign != null) 'textMomentAlign': textMomentAlign?.toJson(),
      if (textMomentStickers != null) 'textMomentStickers': textMomentStickers,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateTextMomentResult &&
          userId == other.userId &&
          momentId == other.momentId &&
          prompt == other.prompt &&
          caption == other.caption &&
          momentType == other.momentType &&
          version == other.version &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          textMomentText == other.textMomentText &&
          textMomentBackgroundId == other.textMomentBackgroundId &&
          textMomentFontId == other.textMomentFontId &&
          textMomentFontSize == other.textMomentFontSize &&
          textMomentAlign == other.textMomentAlign &&
          textMomentStickers == other.textMomentStickers;

  @override
  int get hashCode => Object.hash(
    userId,
    momentId,
    prompt,
    caption,
    momentType,
    version,
    createdAt,
    updatedAt,
    textMomentText,
    textMomentBackgroundId,
    textMomentFontId,
    textMomentFontSize,
    textMomentAlign,
    textMomentStickers,
  );

  @override
  String toString() =>
      'UpdateTextMomentResult(userId: $userId, momentId: $momentId, prompt: $prompt, caption: $caption, momentType: $momentType, version: $version, createdAt: $createdAt, updatedAt: $updatedAt, textMomentText: $textMomentText, textMomentBackgroundId: $textMomentBackgroundId, textMomentFontId: $textMomentFontId, textMomentFontSize: $textMomentFontSize, textMomentAlign: $textMomentAlign, textMomentStickers: $textMomentStickers)';
}

class ApiApi {
  final BlocksClient _client;
  ApiApi(this._client);

  Future<CreateMomentResult> createMoment({
    required ApiCreateMomentInput input,
  }) async {
    final params = <String, dynamic>{'input': input.toJson()};
    final result = await _client.call('api.createMoment', params);
    return CreateMomentResult.fromJson(result as Map<String, dynamic>);
  }

  Future<DeleteMomentResult> deleteMoment({required String momentId}) async {
    final params = <String, dynamic>{'momentId': momentId};
    final result = await _client.call('api.deleteMoment', params);
    return DeleteMomentResult.fromJson(result as Map<String, dynamic>);
  }

  Future<List<ListMomentsResult>> listMoments() async {
    final result = await _client.call('api.listMoments', <String, dynamic>{});
    return (result as List<dynamic>)
        .map((e) => ListMomentsResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<RealtimeChannel<dynamic>> subscribeMoments() async {
    final result = await _client.call(
      'api.subscribeMoments',
      <String, dynamic>{},
    );
    return RealtimeChannel.fromJson(
      result as Map<String, dynamic>,
      (json) => json,
    );
  }

  Future<UpdateCaptionResult> updateCaption({
    required String momentId,
    required String caption,
    num? expectedVersion,
  }) async {
    final params = <String, dynamic>{
      'momentId': momentId,
      'caption': caption,
      'expectedVersion': ?expectedVersion,
    };
    final result = await _client.call('api.updateCaption', params);
    return UpdateCaptionResult.fromJson(result as Map<String, dynamic>);
  }

  Future<UpdateTextMomentResult> updateTextMoment({
    required String momentId,
    required ApiUpdateTextMomentInput input,
    num? expectedVersion,
  }) async {
    final params = <String, dynamic>{
      'momentId': momentId,
      'input': input.toJson(),
      'expectedVersion': ?expectedVersion,
    };
    final result = await _client.call('api.updateTextMoment', params);
    return UpdateTextMomentResult.fromJson(result as Map<String, dynamic>);
  }
}

class AuthState {
  final AuthStateState state;
  final AuthUser? user;
  final List<AuthAction> actions;
  final String? error;
  final String? errorName;
  final bool? retriable;

  const AuthState({
    required this.state,
    this.user,
    required this.actions,
    this.error,
    this.errorName,
    this.retriable,
  });

  factory AuthState.fromJson(Map<String, dynamic> json) {
    return AuthState(
      state: AuthStateState.fromJson(json['state'] as String),
      user: json['user'] != null
          ? AuthUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      actions: (json['actions'] as List<dynamic>)
          .map((e) => AuthAction.fromJson(e as Map<String, dynamic>))
          .toList(),
      error: json['error'] as String?,
      errorName: json['errorName'] as String?,
      retriable: json['retriable'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'state': state.toJson(),
      if (user != null) 'user': user?.toJson(),
      'actions': actions.map((e) => e.toJson()).toList(),
      if (error != null) 'error': error,
      if (errorName != null) 'errorName': errorName,
      if (retriable != null) 'retriable': retriable,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          state == other.state &&
          user == other.user &&
          actions == other.actions &&
          error == other.error &&
          errorName == other.errorName &&
          retriable == other.retriable;

  @override
  int get hashCode =>
      Object.hash(state, user, actions, error, errorName, retriable);

  @override
  String toString() =>
      'AuthState(state: $state, user: $user, actions: $actions, error: $error, errorName: $errorName, retriable: $retriable)';
}

sealed class AuthApiSetAuthStateInput {
  const AuthApiSetAuthStateInput();
  Map<String, dynamic> toJson();
  static AuthApiSetAuthStateInput fromJson(Map<String, dynamic> json) {
    switch (json['action'] as String) {
      case 'signIn':
        return SignInInput.fromJson(json);
      case 'signInWithPasskey':
        return SignInWithPasskeyInput.fromJson(json);
      case 'signUp':
        return SignUpInput.fromJson(json);
      case 'confirmSignUp':
        return ConfirmSignUpInput.fromJson(json);
      case 'resendSignUpCode':
        return ResendSignUpCodeInput.fromJson(json);
      case 'signOut':
        return SignOutInput.fromJson(json);
      case 'resetPassword':
        return ResetPasswordInput.fromJson(json);
      case 'confirmResetPassword':
        return ConfirmResetPasswordInput.fromJson(json);
      case 'autoSignIn':
        return AutoSignInInput.fromJson(json);
      case 'confirmSignIn':
        return ConfirmSignInInput.fromJson(json);
      case 'startPasskeyRegistration':
        return StartPasskeyRegistrationInput.fromJson(json);
      case 'completePasskeyRegistration':
        return CompletePasskeyRegistrationInput.fromJson(json);
      case 'listPasskeys':
        return ListPasskeysInput.fromJson(json);
      case 'deletePasskey':
        return DeletePasskeyInput.fromJson(json);
      default:
        throw ArgumentError('Unknown action: ${json['action']}');
    }
  }
}

class SignInInput extends AuthApiSetAuthStateInput {
  final String username;
  final String password;

  const SignInInput({required this.username, required this.password});

  factory SignInInput.fromJson(Map<String, dynamic> json) {
    return SignInInput(
      username: json['username'] as String,
      password: json['password'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'signIn', 'username': username, 'password': password};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SignInInput &&
          username == other.username &&
          password == other.password;

  @override
  int get hashCode => Object.hash(username, password);

  @override
  String toString() => 'SignInInput(username: $username, password: $password)';
}

class SignInWithPasskeyInput extends AuthApiSetAuthStateInput {
  final String username;

  const SignInWithPasskeyInput({required this.username});

  factory SignInWithPasskeyInput.fromJson(Map<String, dynamic> json) {
    return SignInWithPasskeyInput(username: json['username'] as String);
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'signInWithPasskey', 'username': username};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SignInWithPasskeyInput && username == other.username;

  @override
  int get hashCode => username.hashCode;

  @override
  String toString() => 'SignInWithPasskeyInput(username: $username)';
}

class SignUpInput extends AuthApiSetAuthStateInput {
  final String username;
  final String password;

  const SignUpInput({required this.username, required this.password});

  factory SignUpInput.fromJson(Map<String, dynamic> json) {
    return SignUpInput(
      username: json['username'] as String,
      password: json['password'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'signUp', 'username': username, 'password': password};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SignUpInput &&
          username == other.username &&
          password == other.password;

  @override
  int get hashCode => Object.hash(username, password);

  @override
  String toString() => 'SignUpInput(username: $username, password: $password)';
}

class ConfirmSignUpInput extends AuthApiSetAuthStateInput {
  final String username;
  final String code;
  final String? password;

  const ConfirmSignUpInput({
    required this.username,
    required this.code,
    this.password,
  });

  factory ConfirmSignUpInput.fromJson(Map<String, dynamic> json) {
    return ConfirmSignUpInput(
      username: json['username'] as String,
      code: json['code'] as String,
      password: json['password'] as String?,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'action': 'confirmSignUp',
      'username': username,
      'code': code,
      if (password != null) 'password': password,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfirmSignUpInput &&
          username == other.username &&
          code == other.code &&
          password == other.password;

  @override
  int get hashCode => Object.hash(username, code, password);

  @override
  String toString() =>
      'ConfirmSignUpInput(username: $username, code: $code, password: $password)';
}

class ResendSignUpCodeInput extends AuthApiSetAuthStateInput {
  final String username;

  const ResendSignUpCodeInput({required this.username});

  factory ResendSignUpCodeInput.fromJson(Map<String, dynamic> json) {
    return ResendSignUpCodeInput(username: json['username'] as String);
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'resendSignUpCode', 'username': username};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResendSignUpCodeInput && username == other.username;

  @override
  int get hashCode => username.hashCode;

  @override
  String toString() => 'ResendSignUpCodeInput(username: $username)';
}

class SignOutInput extends AuthApiSetAuthStateInput {
  const SignOutInput();

  factory SignOutInput.fromJson(Map<String, dynamic> json) {
    return SignOutInput();
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'signOut'};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SignOutInput;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'SignOutInput()';
}

class ResetPasswordInput extends AuthApiSetAuthStateInput {
  final String username;

  const ResetPasswordInput({required this.username});

  factory ResetPasswordInput.fromJson(Map<String, dynamic> json) {
    return ResetPasswordInput(username: json['username'] as String);
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'resetPassword', 'username': username};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResetPasswordInput && username == other.username;

  @override
  int get hashCode => username.hashCode;

  @override
  String toString() => 'ResetPasswordInput(username: $username)';
}

class ConfirmResetPasswordInput extends AuthApiSetAuthStateInput {
  final String username;
  final String code;
  final String newPassword;

  const ConfirmResetPasswordInput({
    required this.username,
    required this.code,
    required this.newPassword,
  });

  factory ConfirmResetPasswordInput.fromJson(Map<String, dynamic> json) {
    return ConfirmResetPasswordInput(
      username: json['username'] as String,
      code: json['code'] as String,
      newPassword: json['newPassword'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'action': 'confirmResetPassword',
      'username': username,
      'code': code,
      'newPassword': newPassword,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfirmResetPasswordInput &&
          username == other.username &&
          code == other.code &&
          newPassword == other.newPassword;

  @override
  int get hashCode => Object.hash(username, code, newPassword);

  @override
  String toString() =>
      'ConfirmResetPasswordInput(username: $username, code: $code, newPassword: $newPassword)';
}

class AutoSignInInput extends AuthApiSetAuthStateInput {
  final String username;

  const AutoSignInInput({required this.username});

  factory AutoSignInInput.fromJson(Map<String, dynamic> json) {
    return AutoSignInInput(username: json['username'] as String);
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'autoSignIn', 'username': username};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AutoSignInInput && username == other.username;

  @override
  int get hashCode => username.hashCode;

  @override
  String toString() => 'AutoSignInInput(username: $username)';
}

class ConfirmSignInInput extends AuthApiSetAuthStateInput {
  final String session;
  final ConfirmSignInInputChallenge challenge;

  const ConfirmSignInInput({required this.session, required this.challenge});

  factory ConfirmSignInInput.fromJson(Map<String, dynamic> json) {
    return ConfirmSignInInput(
      session: json['session'] as String,
      challenge: ConfirmSignInInputChallenge.fromJson(json),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'action': 'confirmSignIn',
      'session': session,
      ...challenge.toJson(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfirmSignInInput &&
          session == other.session &&
          challenge == other.challenge;

  @override
  int get hashCode => Object.hash(session, challenge);

  @override
  String toString() =>
      'ConfirmSignInInput(session: $session, challenge: $challenge)';
}

class StartPasskeyRegistrationInput extends AuthApiSetAuthStateInput {
  const StartPasskeyRegistrationInput();

  factory StartPasskeyRegistrationInput.fromJson(Map<String, dynamic> json) {
    return StartPasskeyRegistrationInput();
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'startPasskeyRegistration'};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is StartPasskeyRegistrationInput;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'StartPasskeyRegistrationInput()';
}

class CompletePasskeyRegistrationInput extends AuthApiSetAuthStateInput {
  final String credential;

  const CompletePasskeyRegistrationInput({required this.credential});

  factory CompletePasskeyRegistrationInput.fromJson(Map<String, dynamic> json) {
    return CompletePasskeyRegistrationInput(
      credential: json['credential'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'completePasskeyRegistration', 'credential': credential};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompletePasskeyRegistrationInput &&
          credential == other.credential;

  @override
  int get hashCode => credential.hashCode;

  @override
  String toString() =>
      'CompletePasskeyRegistrationInput(credential: $credential)';
}

class ListPasskeysInput extends AuthApiSetAuthStateInput {
  const ListPasskeysInput();

  factory ListPasskeysInput.fromJson(Map<String, dynamic> json) {
    return ListPasskeysInput();
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'listPasskeys'};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ListPasskeysInput;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'ListPasskeysInput()';
}

class DeletePasskeyInput extends AuthApiSetAuthStateInput {
  final String credentialId;

  const DeletePasskeyInput({required this.credentialId});

  factory DeletePasskeyInput.fromJson(Map<String, dynamic> json) {
    return DeletePasskeyInput(credentialId: json['credentialId'] as String);
  }

  @override
  Map<String, dynamic> toJson() {
    return {'action': 'deletePasskey', 'credentialId': credentialId};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeletePasskeyInput && credentialId == other.credentialId;

  @override
  int get hashCode => credentialId.hashCode;

  @override
  String toString() => 'DeletePasskeyInput(credentialId: $credentialId)';
}

class AuthApiApi {
  final BlocksClient _client;
  AuthApiApi(this._client);

  Future<AuthState> getAuthState() async {
    final result = await _client.call(
      'authApi.getAuthState',
      <String, dynamic>{},
    );
    return AuthState.fromJson(result as Map<String, dynamic>);
  }

  Future<AuthState> setAuthState({
    required AuthApiSetAuthStateInput input,
  }) async {
    final params = <String, dynamic>{'input': input.toJson()};
    final result = await _client.call('authApi.setAuthState', params);
    return AuthState.fromJson(result as Map<String, dynamic>);
  }
}

// --- Servers ---

class Servers {
  static const String local = 'http://localhost:3000/aws-blocks/api';
}

// --- Blocks Client ---

class Blocks {
  late final ApiApi api;
  late final AuthApiApi authApi;

  Blocks({String? baseUrl, SessionStore? sessionStore}) {
    final client = BlocksClient(
      baseUrl: baseUrl ?? Servers.local,
      sessionStore: sessionStore,
    );
    api = ApiApi(client);
    authApi = AuthApiApi(client);
  }
}
